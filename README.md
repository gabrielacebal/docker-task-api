# Docker Task API

A small, Dockerized REST API for managing tasks. It uses Node.js and Express for the HTTP server, PostgreSQL for persistence, and Docker Compose to run both services together.

This project is intended as a practical introduction to containerizing an application, connecting services over a Docker network, waiting for a healthy dependency, and persisting database data with a named volume.

## Features

- Create, read, update, and delete tasks through a REST API
- PostgreSQL-backed data persistence
- Automatic database schema creation and sample data seeding
- Separate API and database containers
- Database health check before the API starts
- Persistent PostgreSQL data through a Docker named volume
- Parameterized SQL queries
- PowerShell helper scripts for common API operations

## Technology Stack

- Node.js 22 (Alpine Linux image)
- Express 5
- PostgreSQL 17
- `pg` PostgreSQL client
- Docker and Docker Compose

## Architecture

```text
Client
  |
  | HTTP (localhost:3000)
  v
Node.js / Express API container
  |
  | PostgreSQL protocol (database:5432)
  v
PostgreSQL container
  |
  v
Docker named volume (postgres_data)
```

Docker Compose creates a private network for the services. The API reaches PostgreSQL through the Compose service hostname `database`, not `localhost`. The database is not published to the host, so it is accessible only to other services on the Compose network by default.

## Project Structure

```text
docker-task-api/
|-- db/
|   `-- init.sql                 # Schema and initial task data
|-- scripts/
|   |-- deleteTask.ps1           # Delete a task
|   |-- getTasksCompleted.ps1    # Request the task collection
|   |-- postTaskWithTitleParameter.ps1
|   `-- putTaskId.ps1            # Mark a task as completed
|-- src/
|   |-- routes/
|   |   `-- tasks.js             # Task CRUD routes
|   |-- app.js                   # Express application entry point
|   `-- db.js                    # PostgreSQL connection pool
|-- .dockerignore
|-- .env
|-- .gitignore
|-- compose.yaml
|-- Dockerfile
|-- package-lock.json
|-- package.json
`-- README.md
```

## Prerequisites

The recommended setup requires:

- [Docker Desktop](https://www.docker.com/products/docker-desktop/) or Docker Engine
- Docker Compose v2

Confirm that both commands are available:

```bash
docker --version
docker compose version
```

Node.js and PostgreSQL do not need to be installed on the host when the project is run with Docker.

## Quick Start

Clone the repository and enter its directory:

```bash
git clone git@github.com:gabrielacebal/docker-task-api.git
cd docker-task-api
```

Build the API image and start both services:

```bash
docker compose up --build
```

The API is available at `http://localhost:3000`. Check it with:

```bash
curl http://localhost:3000
```

Expected response:

```json
{
  "message": "Docker Task API"
}
```

To start the stack in the background instead, run:

```bash
docker compose up --build -d
```

On its first initialization, PostgreSQL runs `db/init.sql`, creates the `tasks` table, and inserts three sample tasks. Initialization scripts run only when the database volume is empty.

## Data Model

Each task has the following fields:

| Field | PostgreSQL type | Description |
| --- | --- | --- |
| `id` | `SERIAL` | Auto-incrementing primary key |
| `title` | `VARCHAR(255)` | Required task title |
| `completed` | `BOOLEAN` | Completion status; defaults to `false` |
| `created_at` | `TIMESTAMP` | Creation time; defaults to the current database time |

Example task:

```json
{
  "id": 1,
  "title": "Learn Docker",
  "completed": false,
  "created_at": "2026-08-08T03:00:00.000Z"
}
```

## API Reference

Base URL: `http://localhost:3000`

| Method | Endpoint | Description | Success status |
| --- | --- | --- | --- |
| `GET` | `/` | Return the API name | `200 OK` |
| `GET` | `/tasks` | Return every task, ordered by ID | `200 OK` |
| `GET` | `/tasks/:id` | Return one task | `200 OK` |
| `POST` | `/tasks` | Create a task | `201 Created` |
| `PUT` | `/tasks/:id` | Update a task's title and/or status | `200 OK` |
| `DELETE` | `/tasks/:id` | Delete a task | `204 No Content` |

### List all tasks

```bash
curl http://localhost:3000/tasks
```

Example response:

```json
[
  {
    "id": 1,
    "title": "Learn Docker",
    "completed": false,
    "created_at": "2026-08-08T03:00:00.000Z"
  }
]
```

### Get one task

```bash
curl http://localhost:3000/tasks/1
```

If the ID does not exist, the API returns `404 Not Found`:

```json
{
  "message": "Task not found"
}
```

### Create a task

Only `title` is accepted when creating a task. The database supplies the initial completion status and creation time.

```bash
curl -X POST http://localhost:3000/tasks \
  -H "Content-Type: application/json" \
  -d '{"title":"Write API documentation"}'
```

If `title` is missing or empty, the API returns `400 Bad Request`:

```json
{
  "message": "Title is required"
}
```

### Update a task

The update endpoint accepts `title`, `completed`, or both. Omitted fields retain their existing values.

```bash
curl -X PUT http://localhost:3000/tasks/1 \
  -H "Content-Type: application/json" \
  -d '{"title":"Learn Docker thoroughly","completed":true}'
```

### Delete a task

```bash
curl -X DELETE http://localhost:3000/tasks/1
```

A successful deletion returns `204 No Content` with an empty response body. Requests for a task that does not exist return `404 Not Found`.

### Error responses

Unexpected database or server errors return `500 Internal Server Error`:

```json
{
  "message": "Internal server error"
}
```

## PowerShell Examples

The `scripts` directory contains helper commands for Windows PowerShell. Run them from that directory while the API is running:

```powershell
cd scripts
./postTaskWithTitleParameter.ps1 -Title "Create Dockerfile"
./putTaskId.ps1 -Id 1
./deleteTask.ps1 -Id 1
```

`getTasksCompleted.ps1` sends a `completed` query parameter, but the current API does not implement filtering yet; `GET /tasks` always returns all tasks.

## Configuration

Docker Compose configures the API with these environment variables:

| Variable | Default in `compose.yaml` | Purpose |
| --- | --- | --- |
| `PORT` | `3000` | HTTP server port inside the API container |
| `DB_HOST` | `database` | PostgreSQL hostname on the Compose network |
| `DB_PORT` | `5432` | PostgreSQL port |
| `DB_NAME` | `tasks` | Database name |
| `DB_USER` | `postgres` | Database user |
| `DB_PASSWORD` | `postgres` | Database password |

The committed Compose values are suitable for local development only. Use secrets or a secure environment configuration before deploying the application.

The application also loads variables from a local `.env` file when run outside Docker. In that case, provide all database variables shown above and ensure PostgreSQL is reachable from the host.

## Docker Commands

Start or rebuild the stack:

```bash
docker compose up --build
```

View service status:

```bash
docker compose ps
```

Follow logs from all services or only the API:

```bash
docker compose logs -f
docker compose logs -f api
```

Stop and remove the containers and network:

```bash
docker compose down
```

The `postgres_data` volume remains intact, so stored tasks survive container recreation.

To also delete the database volume and reset all data:

```bash
docker compose down -v
```

> **Warning:** `docker compose down -v` permanently removes all task data stored in the Compose volume. The sample data will be inserted again the next time a fresh database volume is created.

## Running Without Docker

Docker Compose is the primary workflow. For local Node.js development, first start a reachable PostgreSQL database and create the schema from `db/init.sql`. Then configure the required environment variables and run:

```bash
npm install
npm start
```

The application does not currently include a development watcher or a separate test command.

## Docker Concepts Demonstrated

- Building a custom image from a Dockerfile
- Using an official image for PostgreSQL
- Publishing a container port to the host
- Service discovery through Compose hostnames
- Passing configuration through environment variables
- Coordinating startup with a dependency health check
- Initializing a database with an entrypoint script
- Persisting data in a named volume
- Rebuilding images after source or dependency changes
- Inspecting container state and logs

## Current Limitations and Possible Improvements

- Add stronger request validation and type checking
- Add filtering and pagination to `GET /tasks`
- Validate task IDs before querying PostgreSQL
- Add centralized error-handling middleware
- Add unit and integration tests
- Add API and container health endpoints
- Add database migrations instead of relying only on the initialization script
- Add OpenAPI/Swagger documentation
- Add authentication and authorization
- Use secrets and production-specific configuration
- Use `npm ci` in the image build for reproducible dependency installation
- Add a development workflow with source watching