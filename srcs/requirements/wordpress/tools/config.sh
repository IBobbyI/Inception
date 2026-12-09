#!/bin/bash

FILE="/var/www/wordpress/wp-config.php"
PHP="/run/php"

set -e

read_secret() {
	tr -d '\r\n' < "$1"
}

for secret_file in /run/secrets/db_user /run/secrets/db_password /run/secrets/wp_admin_password /run/secrets/wp_user_password; do
	if [ ! -s "$secret_file" ]; then
		echo "Missing or empty secret: $secret_file" >&2
		exit 1
	fi
done

SQL_USER=$(read_secret /run/secrets/db_user)
SQL_PASSWORD=$(read_secret /run/secrets/db_password)
WP_ADMIN_PASSWORD=$(read_secret /run/secrets/wp_admin_password)
WP_USER_PASSWORD=$(read_secret /run/secrets/wp_user_password)

if [ ! -f "$PHP" ]; then
	mkdir -p /run/php
fi

if [ ! -f "$FILE" ]; then
	wp config create \
		--allow-root \
		--dbname="$SQL_DATABASE" \
		--dbuser="$SQL_USER" \
		--dbpass="$SQL_PASSWORD" \
		--dbhost="mariadb:3306" \
		--path="/var/www/wordpress"

	wp core install \
		--path="/var/www/wordpress" \
		--allow-root \
		--url="boschwie.42.fr" \
		--title="Inception" \
		--admin_user="supervisor" \
		--admin_password="$WP_ADMIN_PASSWORD" \
		--admin_email="admin@boschwie.42.fr"

	if ! wp user get boschwie \
		--allow-root \
		--path="/var/www/wordpress" >/dev/null 2>&1; then
		wp user create boschwie "boschwie@boschwie.42.fr" \
		--user_pass="$WP_USER_PASSWORD" \
		--allow-root \
		--path="/var/www/wordpress"

	wp plugin install redis-cache \
		--activate \
		--allow-root \
		--path="/var/www/wordpress"
	wp config set WP_REDIS_HOST redis \
		--type=constant \
		--allow-root \
		--debug \
		--path="/var/www/wordpress"
	wp config set WP_REDIS_PORT 6379 \
		--type=constant \
		--raw \
		--allow-root \
		--debug \
		--path="/var/www/wordpress"
	wp redis enable \
		--allow-root \
		--path="/var/www/wordpress"
	fi
fi

unset SQL_PASSWORD WP_ADMIN_PASSWORD WP_USER_PASSWORD

exec php-fpm8.2 -F
