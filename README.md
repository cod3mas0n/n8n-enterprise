# n8n Enterprise Build

This repository builds a patched n8n image from a selected n8n release. The build applies the repository's `patch.sh` changes, compiles n8n, and packages the compiled application in a small Node.js runtime image.

The runtime Compose stack provides n8n in queue mode with PostgreSQL, Redis, and external task-runner sidecars.

## Prerequisites

- Docker Engine with Docker Compose v2
- BuildKit support for the Dockerfile cache mounts
- Enough disk space and memory to compile n8n

## Configure

Copy the sample environment file and replace the placeholder values.

```bash
cp .env.sample .env
```

Set a stable, private `N8N_ENCRYPTION_KEY`, a private `N8N_RUNNERS_AUTH_TOKEN`, and a strong `POSTGRES_PASSWORD`. Set `N8N_IMAGE_REPOSITORY` to an image repository that the runtime host can pull from. Keep `N8N_RUNNERS_IMAGE_TAG` aligned with `N8N_VERSION`.

## Build the image

The build Compose file passes the n8n release, pnpm version, Node.js build memory, and image tag to the Docker build.

```bash
docker compose --env-file .env -f docker-compose.build.yml build
```

The resulting image is tagged as `${N8N_IMAGE_REPOSITORY}:${N8N_IMAGE_TAG}`.

## Start the stack

```bash
docker compose --env-file .env up -d
docker compose --env-file .env ps
```

The editor is available at the configured `N8N_EDITOR_BASE_URL`. The default local address is `http://localhost:5678/`.

The stack contains the following services.

- `n8n` receives editor, API, webhook, and trigger traffic.
- `n8n-worker` processes queued workflow executions.
- `n8n-task-runner` provides external JavaScript and Python task runners for the main process.
- `n8n-worker-task-runner` provides the task runners used by the queue worker.
- `redis` stores the execution queue.
- `postgres` stores n8n state and execution data.

The main process and worker share the same encryption key, PostgreSQL connection, Redis connection, queue mode, and external task-runner settings through YAML anchors in `docker-compose.yml`.

## PostgreSQL initialization

Put initialization files in [postgres-init](postgres-init/). The official PostgreSQL image runs files with these extensions in sorted order during first database initialization.

- `*.sql` files run through `psql`.
- Executable `*.sh` files run as scripts.
- Non-executable `*.sh` files are sourced by the entrypoint.

Initialization scripts run only when the PostgreSQL data directory is empty. Adding a script after the database has already initialized does not rerun it. Test scripts against a disposable database before using them with persistent n8n data.

The Compose stack currently uses the configurable `POSTGRES_IMAGE` value from `.env`, with PostgreSQL 17.12 as the sample default. PostgreSQL major-version upgrades require a planned PostgreSQL migration for existing data volumes.

## Updating versions

1. Set `N8N_VERSION` in `.env`.
2. Set `N8N_RUNNERS_IMAGE_TAG` to the same n8n release.
3. Review the PostgreSQL compatibility policy and any required migration steps.
4. Rebuild the image with `docker-compose.build.yml`.
5. Recreate the runtime services with `docker compose up -d`.

Keep the n8n main image, worker image, and task-runner image on compatible releases during an upgrade.

## Production deployment

The default `.env.sample` and Compose fallbacks are convenient for a local stack, not a production deployment. Before exposing the stack, review the following requirements.

### Public URL and TLS

Set the public values in `.env`:

```dotenv
N8N_SECURE_COOKIE=true
N8N_HOST=n8n.example.com
N8N_PROTOCOL=https
N8N_EDITOR_BASE_URL=https://n8n.example.com/
N8N_WEBHOOK_URL=https://n8n.example.com/
N8N_SECURE_COOKIE=true
N8N_PROXY_HOPS=1
```

`N8N_PROXY_HOPS=1` assumes exactly one reverse proxy in front of n8n. The proxy must forward `X-Forwarded-Proto`, `X-Forwarded-Host`, and `X-Forwarded-For`.

Back up `N8N_ENCRYPTION_KEY` securely and separately from the database. Losing it makes encrypted credentials in the PostgreSQL database unrecoverable.

### Licensing and patched builds

`patch.sh` disables n8n license checks and forces Enterprise/unlimited feature behavior. This is a legal and compliance risk in production. Use a properly licensed n8n edition or obtain explicit legal approval before deploying a patched image.

## Data and operations

Named volumes persist n8n data, PostgreSQL data, and Redis data. Back up the n8n and PostgreSQL volumes before upgrades or database maintenance. Inspect service logs with:

```bash
docker compose logs -f n8n n8n-worker postgres redis
```

Scale queue workers when the host has enough resources. Each additional worker needs a matching external task-runner sidecar and the same encryption key and database settings.

## License and use

n8n and its dependencies retain their original licenses. Review the n8n license, the licenses of all dependencies, and the legal requirements for any custom patches before using a built image in production.

For n8n documentation and the upstream project, see [n8n documentation](https://docs.n8n.io/) and [n8n on GitHub](https://github.com/n8n-io/n8n).
