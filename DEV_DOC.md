# Developer Documentation

## Overview

This document describes how to set up, build, and manage the Docker stack used in this project.

## Prerequisites

Before running the project, ensure your environment includes:

- Docker Engine
- Docker Compose plugin
- A Linux environment or virtual machine
- A valid login and hostname in the form `<login>.42.fr`

## Repository structure

The project is organized as follows:

```text
.
├── Makefile
├── init.sh
├── srcs/
│   ├── .env
│   ├── docker-compose.yml
│   └── requirements/
│       ├── mariadb/
│       ├── nginx/
│       ├── wordpress/
│       └── bonus/
├── secrets/
├── README.md
├── USER_DOC.md
├── DEV_DOC.md
└── .gitignore
```

The `srcs/requirements` folder contains the per-service Dockerfiles and configuration files. The `secrets/` directory stores generated credentials locally and should not be committed to the repository.

## Secret generation

The project uses an initialization script to generate local secrets automatically.

Run:

```bash
./init.sh
```

To force regeneration:

```bash
./init.sh --force
```

This creates files such as:

- `db_password.txt`
- `db_root_password.txt`
- `wp_admin_password.txt`
- `wp_user_password.txt`
- `ftp_password.txt`

The files are created with restricted permissions and must remain local.

## Environment variables

The non-sensitive configuration is stored in:

```text
srcs/.env
```

Example entries include:

- `DOMAIN_NAME=<login>.42.fr`
- `SQL_DATABASE=inception`

Database and FTP usernames are stored in `secrets/db_user.txt` and
`secrets/ftp_user.txt` alongside the other generated secrets.

## Build and launch

From the repository root:

```bash
make up
```

This command:

1. creates the required local secret files
2. creates the required host-side data directories
3. starts the stack with Docker Compose using `srcs/docker-compose.yml`
4. builds all images and launches the containers

## Useful management commands

```bash
make stop
make down
make logs
make re
```

### Docker Compose direct usage

```bash
docker compose -f srcs/docker-compose.yml --env-file srcs/.env up -d --build
docker compose -f srcs/docker-compose.yml logs
docker compose -f srcs/docker-compose.yml down
```

## Container and volume management

### List containers

```bash
docker ps
```

### List volumes

```bash
docker volume ls
```

### Inspect a volume

```bash
docker volume inspect <volume_name>
```

### Inspect logs for a service

```bash
docker logs <container_name>
```

## Data persistence and host storage

The project keeps its persistent application data in Docker-managed named volumes. The host-side storage is created under:

```text
/home/<login>/data/
```

This is used for the database and WordPress content so the data survives restarts and rebuilds.

## Service responsibilities

- `nginx`: HTTPS entry point and reverse proxy
- `wordpress`: WordPress application running with PHP-FPM
- `mariadb`: main database service
- `redis`: WordPress cache
- `ftp-server`: FTP access to website content
- `adminer`: database administration interface
- `static-website`: static sample site
- `portainer`: optional management dashboard

## Troubleshooting

If the stack fails to start:

1. Check that the generated secret files exist and are readable.
2. Review the logs using `make logs`.
3. Validate the Compose configuration with:

```bash
docker compose -f srcs/docker-compose.yml config
```

4. Confirm the hostname resolves to the correct local IP.
5. Inspect the container state with `docker ps -a`.

## Security notes

- Never commit generated secrets to the repository.
- Keep secret files permissions restricted.
- Avoid exposing unnecessary ports beyond the subject’s requirements.
