# User Documentation

## What this stack provides

This project deploys a simple WordPress website behind an Nginx HTTPS reverse proxy, backed by a MariaDB database.

Services in the stack:

- Nginx: serves the website over HTTPS on port 443.
- WordPress: handles the application logic and PHP requests.
- MariaDB: stores the WordPress database.

## Start and stop

From the repository root, start everything with:

```bash
make
```

To stop the stack without deleting data:

```bash
make down
```

Other useful commands:

```bash
make start
make stop
make status
make logs
```

## Access the website and admin panel

- Main website: `https://<DOMAIN_NAME>`
- Administration panel: `https://<DOMAIN_NAME>/wp-admin`

The site uses a self-signed TLS certificate, so your browser may show a warning the first time you open it.

## Credentials

Credentials are taken from the `srcs/.env` file. That file is intentionally not tracked in Git.

Use `srcs/.env.example` as the template, then copy it to `srcs/.env` and replace the placeholder values.

You will usually find:

- Database name and MariaDB credentials.
- WordPress administrator credentials.
- A second regular WordPress user.

If you need to change credentials, update `srcs/.env` and rebuild the stack with `make re`.

## Check service health

Use these checks:

- `make status` to see whether the containers are running.
- `make logs` to inspect container output.
- Open the website in a browser and confirm WordPress loads over HTTPS.

## Data persistence

The database and WordPress files are stored on the host under `/home/zoentifi/data`. This means your content survives container recreation unless you run the full cleanup commands.