# Agent Instructions

This file defines the rules for AI coding agents working on this repository.

## Project Purpose

`docker-task-api` is responsible for the application and its Docker container lifecycle.

It contains:

* Node.js / Express API
* PostgreSQL integration
* Dockerfile
* Docker Compose local environment
* database initialization
* API helper scripts
* Docker validation
* container image publishing

## Architecture Boundary

Do not introduce Kubernetes resources into this repository.

The following belong in:

https://github.com/gabrielacebal/kubernetes-task-manager

* Deployments
* Services
* Ingress
* ConfigMaps
* Kubernetes Secrets
* namespaces
* HorizontalPodAutoscaler
* Kubernetes probes
* Kubernetes setup scripts
* cluster creation

The expected relationship is:

```text
docker-task-api
      |
      | build
      v
Docker image
      |
      v
kubernetes-task-manager
```

## Development Rules

When modifying the API:

1. Keep routes under `src/routes`.
2. Keep database access parameterized.
3. Never concatenate request data into SQL queries.
4. Preserve environment-based database configuration.
5. Avoid hardcoded production credentials.
6. Preserve compatibility with Docker Compose.
7. Keep the API stateless except for PostgreSQL persistence.

## Docker Rules

Changes to the application must continue to support:

```bash
docker compose build
docker compose up
```

Do not require Node.js or PostgreSQL to be installed on the host.

The Compose service names are part of the local architecture:

```text
api
database
```

The API must reach PostgreSQL using:

```text
database:5432
```

Do not replace it with `localhost`.

## Validation

Before considering a change complete:

```bash
docker compose config
docker compose build
docker compose up -d
```

Then validate:

```bash
curl http://localhost:3000
curl http://localhost:3000/tasks
```

For CRUD-related changes, also validate:

```text
POST /tasks
GET /tasks
PUT /tasks/:id
DELETE /tasks/:id
```

Finally:

```bash
docker compose down
```

## Database Changes

Database initialization is located in:

```text
db/init.sql
```

Remember that PostgreSQL initialization scripts execute only when the database volume is first created.

When testing schema changes:

```bash
docker compose down -v
docker compose up --build
```

Never run destructive volume commands automatically without explicitly explaining that local data will be deleted.

## CI/CD

Docker CI should remain owned by this repository.

The preferred pipeline is:

```text
Pull Request
     |
     v
Validate Compose
     |
     v
Build API image
     |
     v
Start stack
     |
     v
Smoke test API
```

For `main`:

```text
main
 |
 v
Build image
 |
 v
Publish
 |
 v
GitHub Container Registry
```

The resulting image is intended for downstream deployment by `kubernetes-task-manager`.

## Scope

Good changes for this repository include:

* API endpoints
* validation
* tests
* Dockerfile optimization
* Docker Compose improvements
* health checks
* smoke tests
* GitHub Actions
* GHCR publishing
* database changes
* application logging
* security improvements

Out-of-scope changes include:

* Kubernetes manifests
* cluster provisioning
* Helm charts
* Kubernetes Secrets
* Kubernetes Services
* Kubernetes Deployments

Those belong in `kubernetes-task-manager`.

## Documentation

When architecture or startup behavior changes, update:

* `README.md` for project-level information
* `SETUP.md` for local setup or troubleshooting
* `AGENTS.md` when agent behavior or repository boundaries change
