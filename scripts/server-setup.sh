#!/usr/bin/env bash
# Run once on a fresh Ubuntu/Debian server to prepare it for Next.js deployments.
# Usage: bash server-setup.sh
set -euo pipefail

echo "==> Installing Node.js 20 LTS"
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt-get install -y nodejs

echo "==> Installing PM2"
sudo npm install -g pm2
pm2 startup systemd -u "$USER" --hp "$HOME" | sudo bash

echo "==> Creating deploy directories"
sudo mkdir -p /var/www/web-dev /var/www/web-stg /var/www/web-prod
sudo chown -R "$USER:$USER" /var/www

echo "==> Creating PM2 ecosystem file"
cat > /var/www/ecosystem.config.js <<'EOF'
module.exports = {
  apps: [
    {
      name: "web-development",
      script: "/var/www/web-dev/server.js",
      cwd: "/var/www/web-dev",
      env: { PORT: 3001, NODE_ENV: "production", HOSTNAME: "0.0.0.0" },
    },
    {
      name: "web-staging",
      script: "/var/www/web-stg/server.js",
      cwd: "/var/www/web-stg",
      env: { PORT: 3002, NODE_ENV: "production", HOSTNAME: "0.0.0.0" },
    },
    {
      name: "web-production",
      script: "/var/www/web-prod/server.js",
      cwd: "/var/www/web-prod",
      env: { PORT: 3000, NODE_ENV: "production", HOSTNAME: "0.0.0.0" },
    },
  ],
};
EOF

echo "==> Done. Next steps:"
echo "  1. Configure Nginx reverse proxy (see nginx.conf.example)"
echo "  2. Add your SSH public key to ~/.ssh/authorized_keys"
echo "  3. Set GitHub Environment secrets (SSH_HOST, SSH_USER, SSH_PORT, SSH_PRIVATE_KEY, BUILD_ENV_VARS)"
echo "  4. Set GitHub Environment variable DEPLOY_PATH for each environment:"
echo "       development → /var/www/web-dev"
echo "       staging     → /var/www/web-stg"
echo "       production  → /var/www/web-prod"
