#!/usr/bin/env bash
# Starts MariaDB and the AlloraPay server on port 8000, and makes the port public.
sudo service mariadb start || sudo service mysql start
sudo mysql -e "CREATE DATABASE IF NOT EXISTS ownpay CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci; CREATE USER IF NOT EXISTS 'allora'@'localhost' IDENTIFIED BY 'allora'; GRANT ALL ON ownpay.* TO 'allora'@'localhost'; FLUSH PRIVILEGES;"
pkill -f "php -S 0.0.0.0:8000" || true
nohup php -S 0.0.0.0:8000 -t public public/index.php > /tmp/allorapay.log 2>&1 &
if [ -n "$CODESPACE_NAME" ]; then
  gh codespace ports visibility 8000:public -c "$CODESPACE_NAME" || true
  echo "AlloraPay: https://${CODESPACE_NAME}-8000.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN}"
fi
