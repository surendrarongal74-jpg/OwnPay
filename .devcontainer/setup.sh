#!/usr/bin/env bash
set -e
# The base image ships an unsigned yarn apt repo that breaks apt-get update.
sudo rm -f /etc/apt/sources.list.d/yarn*.list /etc/apt/sources.list.d/yarn*.sources
sudo apt-get update -y
sudo apt-get install -y mariadb-server libicu-dev libzip-dev
for ext in pdo_mysql bcmath intl zip; do
  php -m | grep -qi "^${ext}$" || sudo docker-php-ext-install -j"$(nproc)" "$ext"
done
composer install --no-interaction --prefer-dist
