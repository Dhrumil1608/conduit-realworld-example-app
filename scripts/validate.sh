#!/bin/bash
set -euo pipefail

export PM2_HOME=/home/ubuntu/.pm2

MAX_ATTEMPTS=20
API_URL="http://127.0.0.1:3001/api/tags"

for i in $(seq 1 "$MAX_ATTEMPTS"); do

  PID=$(sudo -u ubuntu -H env \
    PM2_HOME="$PM2_HOME" \
    pm2 pid conduit-api 2>/dev/null || true)

  if [[ "$PID" =~ ^[1-9][0-9]*$ ]] &&
     ps -p "$PID" -o user= | grep -qx ubuntu &&
     ss -lntp 'sport = :3001' | grep -F "pid=$PID," >/dev/null &&
     curl -fsS --connect-timeout 2 --max-time 4 \
       "$API_URL" >/dev/null; then

    echo "PM2 process, listening port and API are healthy"
    exit 0
  fi

  echo "Waiting for application health: attempt $i/$MAX_ATTEMPTS"
  sleep 3

done

echo "Application validation failed" >&2
exit 1