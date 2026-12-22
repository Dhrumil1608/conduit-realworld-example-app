#!/bin/bash
set -euo pipefail

APP_DIR="/opt/conduit/app"

sudo -u ubuntu -H bash -c "
  set -euo pipefail

  export PM2_HOME=/home/ubuntu/.pm2

  cd '$APP_DIR'

  pm2 startOrReload ecosystem.config.js --update-env

  pm2 save
"

echo "Application startup completed"