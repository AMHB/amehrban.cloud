#!/bin/bash
# Run this ONCE on your VPS. Either:
#   Option A: SSH in (ssh root@187.77.96.113) and paste this entire script, or
#   Option B: Run from your PC: ssh root@187.77.96.113 'bash -s' < deploy/vps-setup-with-key.sh
set -e
DEPLOY_DIR="/var/www/amehrban.cloud"
PUBKEY="ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKbAzTRCej2gc7LATzNY1Vmk0b5zBO5fPky5NNOTiWTh github-deploy-amehrban"

echo "Creating web directory..."
mkdir -p "$DEPLOY_DIR"

echo "Adding GitHub deploy public key to authorized_keys..."
mkdir -p /root/.ssh
chmod 700 /root/.ssh
grep -qF "$PUBKEY" /root/.ssh/authorized_keys 2>/dev/null || echo "$PUBKEY" >> /root/.ssh/authorized_keys
chmod 600 /root/.ssh/authorized_keys 2>/dev/null || true

echo "Installing nginx..."
apt-get update -qq && apt-get install -y -qq nginx

echo "Writing Nginx site config..."
cat > /etc/nginx/sites-available/amehrban.cloud << 'NGINX_EOF'
server {
    listen 80;
    listen [::]:80;
    server_name amehrban.cloud www.amehrban.cloud;
    root /var/www/amehrban.cloud;
    index index.html;
    location / {
        try_files $uri $uri/ /index.html;
    }
    location ~* \.(json|js|css|html)$ {
        expires 1h;
        add_header Cache-Control "public, must-revalidate";
    }
}
NGINX_EOF

ln -sf /etc/nginx/sites-available/amehrban.cloud /etc/nginx/sites-enabled/
rm -f /etc/nginx/sites-enabled/default 2>/dev/null || true

echo "Placeholder until first deploy..."
echo '<!DOCTYPE html><html><body><p>Deploying soon...</p></body></html>' > "$DEPLOY_DIR/index.html"

nginx -t && systemctl reload nginx
echo "VPS setup done. Add GitHub Secrets and push to main to deploy."
chown -R www-data:www-data "$DEPLOY_DIR" 2>/dev/null || true
