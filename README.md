*This project has been created as part of the 42 curriculum by zoentifi.*

# Inception

## Description

Inception is a containerized web stack built with Docker Compose. It provides a small but complete self-hosted website composed of three services:

- Nginx as the HTTPS entry point and reverse proxy.
- WordPress running with PHP-FPM.
- MariaDB as the database backend.

The stack is designed to reproduce a production-like deployment while keeping each service isolated in its own container. The project source is organized by service under `srcs/requirements/`, with one Dockerfile and one set of startup/configuration files per container. The root `Makefile` is the entry point used to build, start, stop, inspect, and clean the environment.

Main design choices:

- Nginx terminates TLS and forwards PHP requests to WordPress over the internal Docker network.
- WordPress boots with `wp-cli`, connects to MariaDB, installs the site automatically, and creates the required administrator and regular user.
- MariaDB initializes its database and credentials on first launch only, then reuses the persisted data directory on later runs.
- Persistent data is stored on the host through bind mounts so rebuilding containers does not erase the website or database.

## Instructions

### Prerequisites

- Docker Engine and Docker Compose plugin.
- A local hostname entry for the domain used by the stack, usually pointing to `127.0.0.1`.
- A `.env` file in `srcs/` containing the database, WordPress, and domain variables used by the containers. Use `srcs/.env.example` as the template.

### Environment variables

The stack expects variables such as:

- `MYSQL_DATABASE`
- `MYSQL_USER`
- `MYSQL_PASSWORD`
- `MYSQL_ROOT_PASSWORD`
- `DOMAIN_NAME`
- `WP_ADMIN_USER`
- `WP_ADMIN_PASSWORD`
- `WP_ADMIN_EMAIL`
- `WP_USER`
- `WP_EMAIL`
- `WP_PASSWORD`

To get started, copy `srcs/.env.example` to `srcs/.env` and adjust the values for your local setup.

### Build and run

From the repository root:

```bash
make
```

This creates the host data directories under `/home/zoentifi/data`, builds the images, and starts the stack in detached mode.

Useful commands:

```bash
make up
make down
make start
make stop
make status
make logs
make clean
make fclean
make re
```

### Access

- Website: `https://<DOMAIN_NAME>`
- WordPress administration panel: `https://<DOMAIN_NAME>/wp-admin`

Because the Nginx container uses a self-signed certificate, the browser will warn you on first access.

## Project Description

This project uses Docker to package the full web stack into isolated services that communicate over a dedicated bridge network. The stack includes the following sources:

- `Makefile` for automation and host directory setup.
- `srcs/docker-compose.yml` for service orchestration, networking, ports, and volumes.
- `srcs/requirements/nginx/Dockerfile` and `srcs/requirements/nginx/conf/default.conf` for the HTTPS reverse proxy.
- `srcs/requirements/wordpress/dockerfile` and `srcs/requirements/wordpress/tools/wordpress.sh` for WordPress installation and PHP-FPM startup.
- `srcs/requirements/mariadb/Dockerfile`, `srcs/requirements/mariadb/tools/mariadb_sc.sh`, and `srcs/requirements/mariadb/conf/50-server.cnf` for database initialization and server configuration.

### Virtual Machines vs Docker

Virtual machines virtualize an entire operating system and usually require more CPU, memory, and disk overhead. Docker shares the host kernel and isolates processes at the container level, which makes the stack lighter, faster to start, and easier to rebuild during development.

### Secrets vs Environment Variables

Secrets are built for secure runtime delivery of sensitive values, while environment variables are simpler and easier to use for small setups. This project uses environment variables from a `.env` file because the 42 evaluation model focuses on reproducible Docker Compose deployments, but real production deployments would usually prefer secret managers for passwords and certificates.

### Docker Network vs Host Network

A Docker bridge network keeps the services isolated and lets them reach each other by container name, such as `wordpress` connecting to `mariadb`. Host networking removes that isolation and exposes containers directly on the host stack, which is simpler but less controlled and less aligned with the project goals.

### Docker Volumes vs Bind Mounts

Docker volumes are managed by Docker, while bind mounts map a host directory into the container. This project uses bind mounts for the persistent WordPress and MariaDB data so the files remain visible at `/home/zoentifi/data` and survive container rebuilds and removals.

## Resources

Classic references:

- Docker documentation: https://docs.docker.com/
- Docker Compose documentation: https://docs.docker.com/compose/
- Nginx documentation: https://nginx.org/en/docs/
- MariaDB documentation: https://mariadb.com/kb/en/documentation/
- WordPress documentation: https://wordpress.org/documentation/
- WP-CLI documentation: https://wp-cli.org/

AI usage:

- AI was used to turn the inspected Dockerfiles, Compose file, and shell scripts into user-facing documentation.
- AI also helped structure the comparison sections and summarize how the persistence and startup flow work.
- No secrets were generated or stored by AI, and the runtime behavior was inferred from the repository files only.