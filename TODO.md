# TODO

## Build and releases

- Add CI validation for both Compose files with `docker compose config`.
- Add a build smoke test that starts the image and checks the n8n health endpoint.
- Keep `N8N_VERSION` and `N8N_RUNNERS_IMAGE_TAG` synchronized automatically during releases.
- Pin base and dependency images by digest and publish an image provenance record.
- Add image vulnerability scanning and SBOM generation to the release workflow.

## Runtime operations

- Document a tested PostgreSQL backup and restore procedure.
- Document PostgreSQL major-version migrations, including the PostgreSQL 18 volume-layout change.
- Add an optional reverse-proxy and TLS example for production deployments.
- Add metrics, structured logs, and a basic monitoring example.
- Add resource limits and a documented worker-scaling pattern with matching task-runner sidecars.
- Move encryption, database, and runner credentials to Docker secrets or an external secret manager.

## PostgreSQL initialization

- Add a tested example migration or extension script under `postgres-init`.
- Add a disposable Compose profile for testing initialization scripts from an empty database.
- Add a convention for recording the schema version applied by initialization scripts.

## Maintenance

- Review the custom patch set against each n8n release before upgrading.
- Add a changelog for image, patch, and Compose changes.
- Add contributor guidance for testing builds and runtime upgrades.
