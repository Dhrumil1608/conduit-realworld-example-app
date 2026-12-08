#!/bin/bash
set -euo pipefail

APP_DIR="/opt/conduit/app"
LOG_DIR="/var/log/conduit"

# Ensure application log directory exists.
install -d -o ubuntu -g ubuntu -m 0755 "$LOG_DIR"

# Restore application directory ownership.
chown -R ubuntu:ubuntu "$APP_DIR"

# Install backend dependencies and configure the application.
sudo -u ubuntu -H bash -c "
  set -euo pipefail

  cd '$APP_DIR'

  npm ci -w backend --include=dev

  bash scripts/fetch-env.sh

  NODE_ENV=production npm run sqlz -- db:migrate
"

echo "Application installation completed"