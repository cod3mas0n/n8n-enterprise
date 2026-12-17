# PostgreSQL initialization scripts

Place PostgreSQL initialization files in this directory. The runtime Compose file mounts it at `/docker-entrypoint-initdb.d`.

Use a numeric prefix when order matters, for example `001-extensions.sql` and `010-seed-data.sh`.

- `*.sql` files run through `psql`.
- Executable `*.sh` files run as scripts.
- Non-executable `*.sh` files are sourced by the PostgreSQL entrypoint.

The official PostgreSQL image runs these files in sorted order only when the database data directory is empty. Existing databases are left unchanged on later container starts. Keep scripts idempotent where possible and test them against a disposable database before applying them to persistent n8n data.
