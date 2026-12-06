#!/bin/bash
set -euo pipefail

sudo -u ubuntu -H bash -c '
  export PM2_HOME=/home/ubuntu/.pm2

  if pm2 describe conduit-api >/dev/null 2>&1; then
    pm2 stop conduit-api
  else
    echo "No existing conduit-api process to stop"
  fi
'