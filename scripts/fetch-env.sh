#!/bin/bash
# Build backend/.env using Parameter Store and Secrets Manager.
# Never print sensitive configuration.

set -euo pipefail

source /etc/conduit/conduit.env

APP_DIR=/opt/conduit/app
PARAM_PATH="/${PROJECT_NAME}/${ENVIRONMENT}/"

DB_SECRET_ID="conduit/${ENVIRONMENT}/db"
APP_SECRET_ID="conduit/${ENVIRONMENT}/app"

get_secret() {
  aws secretsmanager get-secret-value \
    --secret-id "$1" \
    --region "$AWS_REGION" \
    --query SecretString \
    --output text
}

# Retrieve non-secret application settings.
PARAM_JSON=$(aws ssm get-parameters-by-path \
  --path "$PARAM_PATH" \
  --region "$AWS_REGION" \
  --output json)

get_parameter() {
  jq -er --arg name "${PARAM_PATH}$1" \
    '.Parameters[] | select(.Name == $name) | .Value' \
    <<< "$PARAM_JSON"
}

PORT=$(get_parameter PORT)
LOG_LEVEL=$(get_parameter LOG_LEVEL)
APP_ENVIRONMENT=$(get_parameter ENVIRONMENT)

# Validate retrieved configuration.
if [ "$PORT" != "3001" ]; then
  echo "ERROR: PORT does not match Nginx configuration."
  exit 1
fi

if [ "$APP_ENVIRONMENT" != "$ENVIRONMENT" ]; then
  echo "ERROR: Parameter Store environment mismatch."
  exit 1
fi

case "$LOG_LEVEL" in
  debug|info|warn|error) ;;
  *)
    echo "ERROR: Invalid LOG_LEVEL."
    exit 1
    ;;
esac

# Retrieve sensitive credentials.
DB_JSON=$(get_secret "$DB_SECRET_ID")
APP_JSON=$(get_secret "$APP_SECRET_ID")

JWT_KEY=$(jq -er '.JWT_KEY | strings | select(length > 0)' <<< "$APP_JSON")
DB_USERNAME=$(jq -er '.username | strings | select(length > 0)' <<< "$DB_JSON")
DB_PASSWORD=$(jq -er '.password | strings | select(length > 0)' <<< "$DB_JSON")
DB_NAME=$(jq -er '.dbname | strings | select(length > 0)' <<< "$DB_JSON")
DB_HOSTNAME=$(jq -er '.host | strings | select(length > 0)' <<< "$DB_JSON")

# Write protected environment file atomically.
umask 077

TEMP_ENV=$(mktemp "$APP_DIR/backend/.env.XXXXXX")
trap 'rm -f "$TEMP_ENV"' EXIT

cat > "$TEMP_ENV" <<EOF
NODE_ENV=production
PORT=$PORT
LOG_LEVEL=$LOG_LEVEL
ENVIRONMENT=$APP_ENVIRONMENT
JWT_KEY=$JWT_KEY
PROD_DB_USERNAME=$DB_USERNAME
PROD_DB_PASSWORD=$DB_PASSWORD
PROD_DB_NAME=$DB_NAME
PROD_DB_HOSTNAME=$DB_HOSTNAME
PROD_DB_DIALECT=postgres
EOF

chmod 600 "$TEMP_ENV"
mv -f "$TEMP_ENV" "$APP_DIR/backend/.env"

unset DB_JSON APP_JSON PARAM_JSON
unset JWT_KEY DB_PASSWORD

echo "Parameter Store configuration retrieved successfully"
echo "Secrets Manager credentials retrieved successfully"
echo "backend/.env written successfully"