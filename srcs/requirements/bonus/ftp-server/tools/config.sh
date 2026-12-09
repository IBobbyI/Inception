#!/bin/bash

set -eu

for secret_file in /run/secrets/ftp_user /run/secrets/ftp_password; do
	if [ ! -s "$secret_file" ]; then
		echo "Missing or empty secret: $secret_file" >&2
		exit 1
	fi
done

FTP_USER=$(tr -d '\r\n' < /run/secrets/ftp_user)
FTP_PASSWORD=$(tr -d '\r\n' < /run/secrets/ftp_password)

if ! grep -qx "/usr/sbin/nologin" /etc/shells; then
	echo "/usr/sbin/nologin" >> /etc/shells
fi

if ! id "$FTP_USER" >/dev/null 2>&1; then
	useradd \
		--create-home \
		--shell /usr/sbin/nologin \
		"$FTP_USER"
fi

echo "$FTP_USER:$FTP_PASSWORD" | chpasswd
unset FTP_PASSWORD

usermod -aG www-data "$FTP_USER"

chown -R www-data:www-data /var/www/wordpress/wp-content

find /var/www/wordpress/wp-content -type d -exec chmod 2775 {} \;
find /var/www/wordpress/wp-content -type f -exec chmod 0664 {} \;

unset FTP_USER

mkdir -p /var/run/vsftpd/empty

exec /usr/sbin/vsftpd /etc/vsftpd.conf
