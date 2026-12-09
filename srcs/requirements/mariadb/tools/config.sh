#!/bin/bash

set -eu

read_secret() {
	tr -d '\r\n' < "$1"
}

for secret_file in /run/secrets/db_user /run/secrets/db_password /run/secrets/db_root_password; do
	if [ ! -s "$secret_file" ]; then
		echo "Missing or empty secret: $secret_file" >&2
		exit 1
	fi
done

SQL_USER=$(read_secret /run/secrets/db_user)
SQL_PASSWORD=$(read_secret /run/secrets/db_password)
SQL_ROOT_PASSWORD=$(read_secret /run/secrets/db_root_password)

mkdir -p /run/mysqld
chown -R mysql:mysql /run/mysqld
chown -R mysql:mysql /var/lib/mysql

if [ ! -d /var/lib/mysql/mysql ]; then
	mariadb-install-db --user=mysql --datadir=/var/lib/mysql \
		--auth-root-authentication-method=normal
fi

INIT_FILE=$(mktemp /tmp/mariadb-init.XXXXXX.sql)

cat > "${INIT_FILE}" << EOF
CREATE DATABASE IF NOT EXISTS \`${SQL_DATABASE}\`;
CREATE USER IF NOT EXISTS \`${SQL_USER}\`@'%' IDENTIFIED BY '${SQL_PASSWORD}';
GRANT ALL PRIVILEGES ON \`${SQL_DATABASE}\`.* TO \`${SQL_USER}\`@'%';
ALTER USER \`${SQL_USER}\`@'%' IDENTIFIED BY '${SQL_PASSWORD}';
ALTER USER 'root'@'%' IDENTIFIED BY '${SQL_ROOT_PASSWORD}';
FLUSH PRIVILEGES;
EOF

chown mysql:mysql "${INIT_FILE}"
chmod 600 "${INIT_FILE}"

exec mariadbd --user=mysql --init-file="${INIT_FILE}" --console
