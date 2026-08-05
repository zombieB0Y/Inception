# Developer Documentation

## Prerequisites

- Docker Engine with the Compose plugin.
- The repository cloned locally.
- A `.env` file in `srcs/` with all required variables.
- Permission to create and remove directories under `/home/zoentifi/data`.

## Configuration files and secrets

The stack depends on these environment variables in `srcs/.env`:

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

Start from `srcs/.env.example`, copy it to `srcs/.env`, and customize the values before launching the stack.

Nginx also uses a self-signed certificate generated during the image build. MariaDB and WordPress read their values from the environment at container start.

## Build and launch

The Makefile is the main entry point.

```bash
make
```

This runs the host directory preparation step and then launches the Compose stack in detached mode.

Individual commands:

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

The Compose file is `srcs/docker-compose.yml`. Build context is split per service under `srcs/requirements/`.

## Container management

Typical Docker Compose commands used by the Makefile:

```bash
docker compose -f srcs/docker-compose.yml up -d --build
docker compose -f srcs/docker-compose.yml down
docker compose -f srcs/docker-compose.yml ps
docker compose -f srcs/docker-compose.yml logs -f
```

## Data storage and persistence

Persistent storage is configured through bind mounts:

- MariaDB data: `/home/zoentifi/data/mariadb`
- WordPress data: `/home/zoentifi/data/wordpress`

The directories are created by `make prepare` before Compose starts. The MariaDB initialization script only seeds the database on the first run, when the data directory does not already contain the database folder.

## Project structure

- `srcs/requirements/mariadb/Dockerfile`: installs MariaDB server.
- `srcs/requirements/mariadb/tools/mariadb_sc.sh`: initializes the database, root password, WordPress database, and application user.
- `srcs/requirements/mariadb/conf/50-server.cnf`: binds MariaDB to `0.0.0.0` on port 3306.
- `srcs/requirements/wordpress/dockerfile`: installs PHP-FPM, MariaDB client tools, WP-CLI, and the WordPress startup script.
- `srcs/requirements/wordpress/tools/wordpress.sh`: waits for MariaDB, downloads WordPress, creates `wp-config.php`, installs the site, and creates the regular user.
- `srcs/requirements/nginx/Dockerfile`: installs Nginx and OpenSSL and generates the self-signed certificate.
- `srcs/requirements/nginx/conf/default.conf`: terminates TLS and proxies PHP requests to the WordPress container.

## Operational notes

- The internal service name `mariadb` is used by WordPress to reach the database.
- Nginx listens on host port 443 and connects to WordPress on the internal Docker network.
- If you need a clean reset of stored data, use `make fclean`, which removes containers, images, Docker volumes, and the host data directories.