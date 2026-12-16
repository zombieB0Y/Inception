# Inception

Containerized multi-service web infrastructure built from custom `debian:bookworm` Dockerfiles and orchestrated with Docker Compose. Deploys an isolated HTTPS WordPress stack backed by MariaDB alongside a bonus static site and live container telemetry via cAdvisor.

## Architecture & Engineering Decisions

- **Custom Minimal Images (No Prebuilt App Images):** Every service under `srcs/requirements/` builds directly from `debian:bookworm` with explicit package installation and foreground entrypoints (`nginx -g "daemon off;"`, `php-fpm8.2 -F`, `mariadbd --user=mysql`, `cadvisor`).
- **TLSv1.3 Reverse Proxy (`nginx`):** Exposes port `443` exclusively over `TLSv1.3` with an OpenSSL-generated X.509 certificate, routing:
  - `/` -> WordPress PHP-FPM (`wordpress:9000`) via FastCGI
  - `/site/` -> Bonus static resume site (`static_site:8080`)
  - `/cadvisor/` -> Bonus cAdvisor container metrics UI (`cadvisor:8080`)
- **Idempotent First-Boot Initialization:**
  - `mariadb_sc.sh` initializes the database, root password, and application user on first boot only, reusing persisted storage on subsequent starts.
  - `wordpress.sh` waits on MariaDB readiness via `mariadb-admin ping`, downloads WordPress with WP-CLI, writes `wp-config.php`, and provisions admin and author accounts if `wp-config.php` does not yet exist.
- **Isolation & Persistence:** All five containers communicate over a dedicated Docker bridge network (`inception_network`). MariaDB and WordPress data persist across rebuilds through host bind mounts under `$(HOME)/data/{mariadb,wordpress}`.

## Tech Stack

- **Containers & Orchestration:** Docker Engine, Docker Compose, custom `debian:bookworm` Dockerfiles
- **Services:** Nginx (TLSv1.3), PHP-FPM 8.2, WordPress + WP-CLI, MariaDB, Google cAdvisor v0.47.0
- **Automation:** GNU Make, Bash entrypoint scripts

## Quick Start

### Prerequisites
- Linux host with Docker Engine, Docker Compose plugin, and GNU `make`
- Local `/etc/hosts` entry mapping `zoentifi.42.fr` (or your configured `DOMAIN_NAME`) to `127.0.0.1`

### Setup & Run

```bash
git clone https://github.com/zombieB0Y/Inception.git
cd Inception

# Create environment configuration from the template
cp srcs/.env.example srcs/.env
# Edit srcs/.env with your database, WordPress, and domain settings

# Create host data directories, build images, and start the stack
make
```

### Common Make Targets

```bash
make up       # Prepare host directories and start containers in detached mode
make down     # Stop and remove containers and orphan services
make status   # Show container status
make logs     # Tail service logs
make clean    # Stop stack and remove images, volumes, and networks
make fclean   # Full cleanup including host bind-mounted data (uses sudo)
make re       # Full clean and rebuild
```

### Endpoints

- WordPress site: `https://<DOMAIN_NAME>/`
- WordPress admin: `https://<DOMAIN_NAME>/wp-admin`
- Bonus static site: `https://<DOMAIN_NAME>/site/`
- Bonus cAdvisor dashboard: `https://<DOMAIN_NAME>/cadvisor/`

## Project Structure

```text
Inception/
├── Makefile
├── DEV_DOC.md
├── USER_DOC.md
└── srcs/
    ├── .env.example
    ├── docker-compose.yml
    └── requirements/
        ├── nginx/                # TLSv1.3 reverse proxy Dockerfile & default.conf
        ├── wordpress/            # PHP-FPM 8.2 + WP-CLI Dockerfile & wordpress.sh
        ├── mariadb/              # MariaDB Dockerfile, 50-server.cnf & mariadb_sc.sh
        └── bonus/
            ├── static_site/      # Static HTML/CSS/JS resume served via Nginx
            └── cAdvisor/         # Container resource monitoring (v0.47.0)
```
