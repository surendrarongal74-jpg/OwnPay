#!/usr/bin/env bash
set -e
sudo apt-get update -y
sudo apt-get install -y mariadb-server libicu-dev libzip-dev
sudo docker-php-ext-install pdo_mysql bcmath intl zip >/dev/null 2>&1 || true
composer install --no-interaction --prefer-dist || true
