#!/bin/bash

set -euo pipefail
umask 077

export AWS_PAGER=""

REGION="${1:?AWS region required}"
ENVIRONMENT="${2:?Environment required}"
PROJECT="${3:?Project name required}"
REPOSITORY="${4:?ECR repository required}"
IMAGE_TAG="${5:?Image tag required}"
MODE="${6:-validate}"

CONTAINER="conduit-api"
BACKUP="conduit-api-rollback"
PARAM_PATH="/${PROJECT}/${ENVIRONMENT}"
REGISTRY="${REPOSITORY%%/*}"
IMAGE="${REPOSITORY}:${IMAGE_TAG}"
LOG_GROUP="/aws/ec2/${PROJECT}-${ENVIRONMENT}/application/output"

case "$ENVIRONMENT" in
  dev|prod) ;;
  *) echo "Invalid environment"; exit 1 ;;
esac

if [[ ! "$IMAGE_TAG" =~ ^(phase8-v2|[0-9a-f]{40})$ ]]; then
  echo "Invalid image tag"
  exit 1
fi

case "$MODE" in
  validate|deploy) ;;
  *) echo "Invalid deployment mode"; exit 1 ;;
esac

if [ "$EUID" -ne 0 ]; then
  echo "Deployment must run as root."
  exit 1
fi

echo "===== CONDUIT CONTAINER DEPLOYMENT ====="
echo "Environment: $ENVIRONMENT"
echo "Image tag: $IMAGE_TAG"
echo "Mode: $MODE"

for executable in aws docker jq curl flock timeout; do
  command -v "$executable" >/dev/null
done

systemctl is-active --quiet docker

if [ "$MODE" = "validate" ]; then
  echo "Deployment prerequisites validated."
  docker --version
  exit 0
fi

# Prevent concurrent deployments.
exec 9>/run/lock/conduit-deploy.lock
flock -n 9 || {
  echo "Another deployment is running."
  exit 1
}

# Protect the application from legacy CI/CD deployments.
if systemctl is-active --quiet codedeploy-agent; then
  echo "ERROR: Legacy CodeDeploy agent is still active."
  exit 1
fi

WORK_DIR=$(mktemp -d)
ENV_FILE="$WORK_DIR/app.env"
CID_FILE="$WORK_DIR/backend.cid"
MIGRATION_CID="$WORK_DIR/migration.cid"

export DOCKER_CONFIG="$WORK_DIR/docker-auth"
mkdir -m 700 "$DOCKER_CONFIG"

OLD_STOPPED=false
OLD_RENAMED=false
PM2_TOUCHED=false
PM2_WAS_ENABLED=false

health_check() {
  curl -fsS --max-time 5 \
    http://127.0.0.1:3001/api/tags |
    jq -e '.tags | type == "array"' >/dev/null
}

wait_for_health() {
  for attempt in $(seq 1 45); do
    if health_check 2>/dev/null; then
      return 0
    fi
    sleep 2
  done

  return 1
}

finish() {
  local rc=$?
  trap - EXIT
  set +e

  if [ -s "$MIGRATION_CID" ]; then
    docker rm -f "$(cat "$MIGRATION_CID")" \
      >/dev/null 2>&1
  fi

  if [ "$rc" -ne 0 ]; then
    echo "===== DEPLOYMENT FAILED ====="

    if [ -s "$CID_FILE" ]; then
      docker rm -f "$(cat "$CID_FILE")" \
        >/dev/null 2>&1
    fi

    if [ "$OLD_RENAMED" = true ]; then
      echo "Restoring previous backend container."

      docker rename "$BACKUP" "$CONTAINER" &&
        docker start "$CONTAINER"
    elif [ "$OLD_STOPPED" = true ]; then
      docker start "$CONTAINER"
    fi

    if [ "$PM2_TOUCHED" = true ]; then
      echo "Restoring previous PM2 application."

      if [ "$PM2_WAS_ENABLED" = true ]; then
        systemctl enable pm2-ubuntu
      fi

      sudo -iu ubuntu pm2 restart conduit-api
    fi

    if wait_for_health; then
      echo "Application recovery confirmed."
    else
      echo "ERROR: Application recovery not confirmed."
    fi
  fi

  docker logout "$REGISTRY" >/dev/null 2>&1
  rm -rf -- "$WORK_DIR"

  exit "$rc"
}

trap finish EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

echo "===== FETCH APPLICATION CONFIGURATION ====="

get_parameter() {
  aws ssm get-parameter \
    --name "$PARAM_PATH/$1" \
    --region "$REGION" \
    --query Parameter.Value \
    --output text
}

PORT=$(get_parameter PORT)
LOG_LEVEL=$(get_parameter LOG_LEVEL)
APP_ENV=$(get_parameter ENVIRONMENT)

test "$PORT" = "3001"
test "$APP_ENV" = "$ENVIRONMENT"

case "$LOG_LEVEL" in
  debug|info|warn|error) ;;
  *) echo "Invalid log level"; exit 1 ;;
esac

echo "Parameter Store configuration retrieved."

echo "===== FETCH APPLICATION CREDENTIALS ====="

DB_JSON=$(aws secretsmanager get-secret-value \
  --secret-id "conduit/${ENVIRONMENT}/db" \
  --region "$REGION" \
  --query SecretString \
  --output text)

APP_JSON=$(aws secretsmanager get-secret-value \
  --secret-id "conduit/${ENVIRONMENT}/app" \
  --region "$REGION" \
  --query SecretString \
  --output text)

get_value() {
  jq -er "$1 | strings | select(length > 0 and (test(\"[\\r\\n]\") | not))"
}

DB_USERNAME=$(get_value '.username' <<< "$DB_JSON")
DB_PASSWORD=$(get_value '.password' <<< "$DB_JSON")
DB_NAME=$(get_value '.dbname' <<< "$DB_JSON")
DB_HOSTNAME=$(get_value '.host' <<< "$DB_JSON")
JWT_KEY=$(get_value '.JWT_KEY' <<< "$APP_JSON")

cat > "$ENV_FILE" <<EOF
NODE_ENV=production
PORT=$PORT
LOG_LEVEL=$LOG_LEVEL
ENVIRONMENT=$APP_ENV
JWT_KEY=$JWT_KEY
PROD_DB_USERNAME=$DB_USERNAME
PROD_DB_PASSWORD=$DB_PASSWORD
PROD_DB_NAME=$DB_NAME
PROD_DB_HOSTNAME=$DB_HOSTNAME
PROD_DB_DIALECT=postgres
EOF

chmod 600 "$ENV_FILE"

unset DB_JSON APP_JSON DB_PASSWORD JWT_KEY

echo "Credentials retrieved successfully."

echo "===== AUTHENTICATE AND PULL IMAGE ====="

aws ecr get-login-password --region "$REGION" |
  docker login --username AWS \
    --password-stdin "$REGISTRY"

docker pull --platform linux/amd64 "$IMAGE"

IMAGE_ID=$(docker image inspect "$IMAGE" \
  --format '{{.Id}}')

echo "Image ID: $IMAGE_ID"

# Do not interrupt the application until the image is available.

echo "===== RUN DATABASE MIGRATIONS ====="

if ! timeout 300 docker run --rm \
  --cidfile "$MIGRATION_CID" \
  --env-file "$ENV_FILE" \
  --memory=256m \
  --memory-swap=512m \
  --cap-drop ALL \
  --security-opt no-new-privileges \
  --log-driver local \
  --entrypoint node \
  "$IMAGE_ID" \
  /app/node_modules/sequelize-cli/lib/sequelize \
  db:migrate --env production \
  >"$WORK_DIR/migration.log" 2>&1; then

  echo "ERROR: Database migration failed."
  exit 1
fi

echo "Database migrations completed successfully."

echo "===== PREPARE APPLICATION SWITCHOVER ====="

if docker container inspect "$CONTAINER" \
  >/dev/null 2>&1; then

  health_check

  if docker container inspect "$BACKUP" \
    >/dev/null 2>&1; then
    docker rm "$BACKUP"
  fi

  OLD_STOPPED=true
  docker stop -t 20 "$CONTAINER"

  docker rename "$CONTAINER" "$BACKUP"
  OLD_RENAMED=true

elif ss -ltn | grep -q ':3001 '; then

  echo "Stopping legacy PM2 backend."

  if systemctl is-enabled --quiet pm2-ubuntu; then
    PM2_WAS_ENABLED=true
  fi

  PM2_TOUCHED=true
  sudo -iu ubuntu pm2 stop conduit-api

fi

echo "===== START NEW BACKEND CONTAINER ====="

docker run -d \
  --name "$CONTAINER" \
  --cidfile "$CID_FILE" \
  --restart unless-stopped \
  --env-file "$ENV_FILE" \
  --memory=256m \
  --memory-swap=512m \
  --cap-drop ALL \
  --security-opt no-new-privileges \
  --log-driver awslogs \
  --log-opt "awslogs-region=$REGION" \
  --log-opt "awslogs-group=$LOG_GROUP" \
  --log-opt awslogs-create-group=false \
  --label "conduit.environment=$ENVIRONMENT" \
  --label "conduit.release=$IMAGE_TAG" \
  -p 127.0.0.1:3001:3001 \
  "$IMAGE_ID"

echo "===== WAIT FOR APPLICATION HEALTH ====="

if ! wait_for_health; then
  echo "ERROR: Container failed API health check."
  exit 1
fi

echo "===== DISABLE LEGACY PM2 AUTOSTART ====="

if [ "$PM2_TOUCHED" = true ] &&
   [ "$PM2_WAS_ENABLED" = true ]; then
  systemctl disable pm2-ubuntu
fi

echo "===== FINAL APPLICATION STATUS ====="

docker ps --filter "name=$CONTAINER"

curl -fsS http://127.0.0.1:3001/api/tags
echo

echo "===== DEPLOYMENT SUCCESSFUL ====="
