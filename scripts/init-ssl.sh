#!/usr/bin/env bash
set -euo pipefail

# Bootstraps Let's Encrypt SSL certificates cleanly without Nginx startup failure
# Usage: bash scripts/init-ssl.sh

if [ ! -f .env ]; then
  echo "Error: .env file not found. Copy .env.example to .env first."
  exit 1
fi

set -a
source .env
set +a

: "${DOMAIN:?DOMAIN must be set in .env}"
: "${CERTBOT_EMAIL:?CERTBOT_EMAIL must be set in .env}"

echo "==> Generating initial HTTP Nginx config for ${DOMAIN}..."
envsubst '${DOMAIN}' < nginx/conf.d/app-http.conf.template > nginx/conf.d/app.conf

echo "==> Starting app, database, redis, and nginx (HTTP)..."
docker compose up -d --build postgres redis app nginx

echo "==> Requesting Let's Encrypt certificate for ${DOMAIN}..."
docker compose run --rm certbot certonly \
  --webroot \
  --webroot-path=/var/www/certbot \
  --email "$CERTBOT_EMAIL" \
  --agree-tos \
  --no-eff-email \
  -d "$DOMAIN"

echo "==> Switching Nginx to production HTTPS config..."
envsubst '${DOMAIN}' < nginx/conf.d/app.conf.template > nginx/conf.d/app.conf

echo "==> Reloading Nginx and starting certbot auto-renewal..."
docker compose exec nginx nginx -t
docker compose exec nginx nginx -s reload
docker compose up -d certbot

echo "==> SSL is active for https://${DOMAIN}"
