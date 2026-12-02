#!/usr/bin/env bash
set -euo pipefail

export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:$PATH"

APP_DIR="${APP_DIR:-/opt/game-station}"
APP_PORT="${PORT:-3002}"
APP_NAME="${PM2_APP_NAME:-game-station}"

cd "$APP_DIR"

echo "==> Pulling latest main branch in $APP_DIR..."
git fetch origin main
git reset --hard origin/main

echo "==> Installing dependencies..."
npm install --no-audit --no-fund

echo "==> Building production bundle (Socket.IO realtime transport)..."
VITE_MULTIPLAYER_TRANSPORT=socketio npm run build

echo "==> Restarting PM2 process ($APP_NAME on port $APP_PORT)..."
if pm2 describe "$APP_NAME" >/dev/null 2>&1; then
  PORT="$APP_PORT" pm2 restart "$APP_NAME" --update-env
else
  PORT="$APP_PORT" pm2 start server/index.mjs --name "$APP_NAME"
fi
pm2 save

echo "==> Waiting for health check on http://127.0.0.1:${APP_PORT}/api/health..."
sleep 2
curl -fsS "http://127.0.0.1:${APP_PORT}/api/health"
echo ""
echo "==> Deploy completed successfully!"
