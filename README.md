*This project has been created as part of the 42 curriculum by boschwie.*

# Inception

## Description
Inception is a system administration project designed to introduce Docker-based infrastructure management in a practical and reproducible way. The main goal is to deploy a small web stack made of several services working together behind a single HTTPS entry point.

This project includes:
- NGINX configured with TLSv1.2 and TLSv1.3
- WordPress served via PHP-FPM
- MariaDB as the database service
- Docker-managed persistent storage for the application and database
- A dedicated Docker network for service communication
- Bonus services such as Redis, FTP, Adminer, a static website, and Portainer

The purpose of the project is to practice container orchestration, secure configuration, service isolation, secrets management, and persistence in a realistic system administration environment.

### Architecture

```
                         host
  ───────────────────────┬──────────────┬──────────────┬─────────────
                    443 (HTTPS)      21 (FTP)     9443 (HTTPS)
                         │              │              │
  ┌──────────────────────┼──────────────┼──────────────┼───────────┐
  │ network: inception   ▼              │              ▼           │
  │                 ┌─────────┐         │        ┌───────────┐     │
  │                 │  NGINX  │         │        │ Portainer │     │
  │                 └────┬────┘         │        └───────────┘     │
  │      /*.php  ┌───────┼────────┐     │                          │
  │              ▼       ▼        ▼     ▼                          │
  │      ┌───────────┐ /adminer/ /static/  ┌────────────┐          │
  │      │ WordPress │ Adminer  Static     │ FTP server │          │
  │      │ (PHP-FPM) │    │     website    └─────┬──────┘          │
  │      └──┬─────┬──┘    │                      │                 │
  │         │     └──► Redis (object cache)      │                 │
  │         ▼             ▼                      │                 │
  │      ┌──────────────────┐                    │                 │
  │      │     MariaDB      │                    │                 │
  │      └────────┬─────────┘                    │                 │
  └───────────────┼──────────────────────────────┼─────────────────┘
                  ▼                              ▼
       /home/<login>/data/mariadb    /home/<login>/data/wordpress
```

Only NGINX (443), the FTP server (21 and 21100-21110 for passive mode) and Portainer (9443) are reachable from the host. Every other service is only visible inside the `inception` network.

For more detail, see [USER_DOC.md](USER_DOC.md) (how to use the stack) and [DEV_DOC.md](DEV_DOC.md) (how it is built).

## Project design and technical choices

### Virtual Machines vs. Docker
A virtual machine includes its own operating system and kernel, which makes it heavier and slower to start. Docker containers share the host kernel, making them lighter, faster, and better suited for service isolation. In this project, Docker is used to package each component of the stack in a compact and modular way.

### Docker and Docker Compose
Docker packages applications and their dependencies into isolated containers that share the host system's kernel. Each container runs a specific service, such as NGINX, WordPress, or MariaDB, and containers can communicate through Docker networks and persist data through volumes.

Docker Compose is a tool for defining and running multi-container applications. It uses the `docker-compose.yml` file to describe services, networks, volumes, ports, dependencies, and environment configuration. With Compose, the entire stack can be started, stopped, and managed using simple commands such as `docker compose up` and `docker compose down`.

### Docker Images With and Without Docker Compose
A Docker image is a reusable, read-only template used to create containers. It can be built and started directly with Docker commands, for example with `docker build` and `docker run`. This approach is useful when managing a single container, but networking, volumes, environment variables, and dependencies must be configured manually.

When used with Docker Compose, the same image is referenced by a service in the Compose configuration. Compose coordinates multiple containers and automatically applies the declared networks, volumes, ports, environment variables, and service relationships. Docker Compose does not change the image itself; it provides an organized way to deploy and manage containers created from that image, especially when several services work together.

### Secrets vs. Environment Variables
Environment variables are appropriate for non-sensitive configuration such as the domain name or database names. Secrets are better for credentials and passwords because they avoid exposing sensitive information in the repository. This project uses Docker secrets for confidential values and keeps general configuration in the `.env` file.

### Docker Network vs. Host Network
A Docker network allows containers to communicate using service names while staying isolated from the host environment. This is cleaner and safer for multi-container applications. Host networking is more direct but removes the isolation and service-discovery model expected for this type of stack.

### Docker Volumes vs. Bind Mounts
Docker named volumes are the preferred choice for persistent data because they are managed by Docker and are more portable and easier to maintain. Bind mounts tie the containers directly to host filesystem paths, which is more fragile and less portable. In this project, the WordPress and MariaDB data live in Docker named volumes, as the subject requires, and those volumes store their files on the host under `/home/<login>/data`.

## Instructions

### Prerequisites
- Docker Engine
- Docker Compose plugin
- A Linux environment or virtual machine
- A valid hostname in the form `<login>.42.fr`
- `openssl` (used to generate the secrets)

The login `boschwie` is written into the `Makefile`, `srcs/.env`, `docker-compose.yml`, the NGINX configuration and the WordPress setup script. To run the project under another login, replace it in those files.

### Setup
1. Clone the repository.
2. Make the domain point to your machine:

   ```bash
   echo "127.0.0.1 boschwie.42.fr" | sudo tee -a /etc/hosts
   ```

3. Build and start the stack:

   ```bash
   make
   ```

   On the first run, `init.sh` generates every credential in `secrets/` (random 64-character passwords, readable only by you). Existing secrets are kept on later runs.

### Makefile rules

| Rule | Description |
| :--- | :---------- |
| `make` / `make up` | Generate missing secrets, create the data folders, build the images and start the stack |
| `make stop` | Stop the containers |
| `make down` | Stop and remove the containers and the network |
| `make logs` | Show the logs of every service |
| `make populate` | Regenerate **all** secrets |
| `make fclean` | Remove the containers, the data in `/home/<login>/data`, the secrets, and **all unused Docker images and build cache on the machine** (`docker system prune -af`) |
| `make re` | `fclean` then `up` |

### Accessing the stack

| Service | Address |
| :------ | :------ |
| WordPress | `https://<login>.42.fr` |
| WordPress admin | `https://<login>.42.fr/wp-admin` |
| Adminer (database admin) | `https://<login>.42.fr/adminer/` |
| Static website | `https://<login>.42.fr/static/` |
| Portainer | `https://<login>.42.fr:9443` |
| FTP (WordPress files) | `ftp://<login>.42.fr`, port 21 |

The TLS certificate is self-signed, so the browser shows a warning on the first visit. Credentials are in the `secrets/` folder.

## Resources
- [Docker documentation](https://docs.docker.com/)
- [Docker Compose documentation](https://docs.docker.com/compose/)
- [Docker secrets in Compose](https://docs.docker.com/compose/how-tos/use-secrets/)
- [NGINX documentation](https://nginx.org/en/docs/)
- [MariaDB documentation](https://mariadb.com/docs/)
- [WordPress developer documentation](https://developer.wordpress.org/) and [WP-CLI](https://wp-cli.org/)

## AI usage
AI tools were used to assist with repetitive configuration tasks, syntax checking, and structured Docker setup examples.
