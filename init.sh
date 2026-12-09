#!/bin/bash

set -euo pipefail

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
SECRETS_DIR="$SCRIPT_DIR/secrets"
SECRET_FILES=(
	db_user.txt
	db_password.txt
	db_root_password.txt
	ftp_user.txt
	ftp_password.txt
	wp_admin_password.txt
	wp_user_password.txt
)

if [[ "${1:-}" == "--force" ]]; then
	rm -rf -- "$SECRETS_DIR"
elif [[ $# -ne 0 ]]; then
	echo "Usage: $0 [--force]" >&2
	exit 2
fi

umask 077
mkdir -p -- "$SECRETS_DIR"

for secret_file in "${SECRET_FILES[@]}"; do
	secret_path="$SECRETS_DIR/$secret_file"

	if [[ -s "$secret_path" ]]; then
		continue
	fi

	temporary_path=$(mktemp "$SECRETS_DIR/.${secret_file}.XXXXXX")

	case "$secret_file" in
		db_user.txt)
			printf '%s\n' "dbuser" > "$temporary_path"
			;;
		ftp_user.txt)
			printf '%s\n' "ftpuser" > "$temporary_path"
			;;
		*)
			openssl rand -hex 32 > "$temporary_path"
			;;
	esac

	mv -- "$temporary_path" "$secret_path"
done

chmod 600 -- "$SECRETS_DIR"/*.txt
