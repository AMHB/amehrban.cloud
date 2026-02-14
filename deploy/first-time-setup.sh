#!/bin/bash
# Run this ONCE on your VPS (187.77.96.113) to prepare for deployments.
# Usage: ssh root@187.77.96.113 'bash -s' < deploy/first-time-setup.sh

set -e
DEPLOY_DIR="/var/www/amehrban.cloud"
NGINX_SITE="amehrban.cloud"

echo "Creating web directory..."
mkdir -p "$DEPLOY_DIR"
chown -R www-data:www-data "$DEPLOY_DIR" 2>/dev/null || true

echo "Installing nginx if needed..."
command -v nginx >/dev/null 2>&1 || (apt-get update -qq && apt-get install -y -qq nginx)

echo "Placeholder index so nginx doesn't 404 before first deploy..."
echo "<!DOCTYPE html><html><body><p>Deploying soon...</p></body></html>" > "$DEPLOY_DIR/index.html"

echo "Done. Add your nginx server block for $NGINX_SITE and point your domain DNS A record to this server."
