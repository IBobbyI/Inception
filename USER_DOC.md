# User Documentation

## Overview
This project runs a small Docker-based web stack made of several services:

- NGINX: handles HTTPS traffic on port 443 and terminates TLS
- WordPress: serves the main website and administration panel
- MariaDB: stores the WordPress database
- Redis: provides caching support for WordPress
- Bonus services: FTP, Adminer, static website, and Portainer

The stack is meant to be managed as a single project and should be started and stopped together.

## Starting the project
From the repository root, run:

```bash
make up
```

This command builds the required images and starts the containers in the background.

## Stopping the project
To stop the running stack:

```bash
make stop
```

To completely stop and remove the containers:

```bash
make down
```

## Accessing the website
Once the services are running, open the following URL in a browser:

```text
https://<login>.42.fr
```

If the project is configured correctly and the hostname resolves locally, the WordPress site should be reachable there.

## Accessing the administration panel
The WordPress administration interface is available at:

```text
https://<login>.42.fr/wp-admin
```

Use the credentials created during setup. The administrator credentials are stored in generated secret files and should be handled carefully.

## Locating credentials
The credentials are generated locally and are not meant to be committed to the repository.

Typical files created in the local `secrets/` directory include:

- `db_password.txt`
- `db_root_password.txt`
- `wp_admin_password.txt`
- `wp_user_password.txt`
- `ftp_password.txt`

Keep these files private and do not share them in Git.

## Checking the services
Useful commands:

```bash
docker ps
make logs
```

You can also inspect individual containers with:

```bash
docker ps -a
docker logs <container_name>
```

Common service names include:
- `nginx`
- `mariadb`
- `wordpress`
- `redis`
- `ftp-server`
- `adminer`
- `static-website`
- `portainer`

## Data persistence
The project uses Docker-managed named volumes for both the MariaDB data and the WordPress files. These are stored on the host under a path such as:

```text
/home/<login>/data/
```

This keeps the data persistent across container restarts and rebuilds without using raw bind mounts for the primary project data.

## Troubleshooting
If the website does not load:
1. Ensure Docker is running.
2. Run `make logs` to inspect startup errors.
3. Confirm the domain points to the correct local IP.
4. Check the containers with `docker ps`.

## Security note
Do not commit generated secret files or credentials to Git. Keep them local and restrict their permissions.
