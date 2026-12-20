#!/usr/bin/env bash
set -euo pipefail

# Production deployment script with healthcheck verification
# Usage: bash scripts/deploy.sh

echo "==> Pulling latest code..."
git pull --ff-only origin main

echo "==> Rebuilding and updating app container..."
docker compose build app
docker compose up -d --no-deps --force-recreate app

echo "==> Waiting for app healthcheck..."
for i in {1..15}; do
  STATUS=$(docker inspect --format='{{.State.Health.Status}}' prod_app 2>/dev/null || echo "starting")
  if [ "$STATUS" = "healthy" ]; then
    echo "==> Deployment succeeded! Container is healthy."
    docker image prune -f >/dev/null 2>&1 || true
    exit 0
  fi
  echo "    Attempt $i/15: status=$STATUS..."
  sleep 2
done

echo "==> ERROR: Container failed to become healthy! Recent logs:"
docker compose logs --tail=50 app
exit 1
