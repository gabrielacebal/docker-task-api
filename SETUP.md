# Docker Task API — Setup Guide

This guide explains how to run and troubleshoot the Docker Task API locally.

## Requirements

You only need:

* Git
* Docker Desktop or Docker Engine
* Docker Compose v2

Node.js and PostgreSQL do not need to be installed locally.

Verify Docker:

```bash
docker --version
docker compose version
docker info
```

`docker info` must display both client and server information.

## Clone

```bash
git clone https://github.com/gabrielacebal/docker-task-api.git
cd docker-task-api
```

## Start

Build the application image and start PostgreSQL and the API:

```bash
docker compose up --build
```

Or run everything in the background:

```bash
docker compose up --build -d
```

Check containers:

```bash
docker compose ps
```

## Test the API

Root endpoint:

```bash
curl http://localhost:3000
```

Tasks:

```bash
curl http://localhost:3000/tasks
```

Create:

```bash
curl -X POST http://localhost:3000/tasks \
  -H "Content-Type: application/json" \
  -d '{"title":"Learn Docker"}'
```

Update:

```bash
curl -X PUT http://localhost:3000/tasks/1 \
  -H "Content-Type: application/json" \
  -d '{"completed":true}'
```

Delete:

```bash
curl -X DELETE http://localhost:3000/tasks/1
```

## Logs

All services:

```bash
docker compose logs -f
```

API only:

```bash
docker compose logs -f api
```

Database only:

```bash
docker compose logs -f database
```

## Stop

```bash
docker compose down
```

The PostgreSQL data remains stored in the Docker volume.

## Reset Database

```bash
docker compose down -v
docker compose up --build
```

Warning: `-v` deletes the PostgreSQL volume and all local task data.

## Docker Networking

The API uses:

```text
DB_HOST=database
```

instead of:

```text
DB_HOST=localhost
```

Inside the API container, `localhost` refers to the API container itself.

Docker Compose provides internal DNS, allowing:

```text
api
 |
 | database:5432
 v
database
```

## PostgreSQL Initialization

The file:

```text
db/init.sql
```

is mounted into:

```text
/docker-entrypoint-initdb.d/
```

PostgreSQL executes initialization scripts only when creating a new database volume.

If `init.sql` changes after the volume was already initialized, reset it with:

```bash
docker compose down -v
docker compose up --build
```

## Common Windows Error

If you receive:

```text
failed to connect to the docker API
npipe:////./pipe/docker_engine
```

Docker Desktop is normally not running.

Start Docker Desktop and verify:

```bash
docker info
```

If necessary:

```powershell
wsl --shutdown
```

Then restart Docker Desktop.

## PowerShell Scripts

The `scripts` directory contains helper scripts for interacting with the API.

Example:

```powershell
cd scripts

./postTaskWithTitleParameter.ps1 -Title "Learn Docker"

./putTaskId.ps1 -Id 1

./deleteTask.ps1 -Id 1
```

## Useful Commands

List running containers:

```bash
docker ps
```

List Docker images:

```bash
docker images
```

Inspect Compose services:

```bash
docker compose ps
```

Enter the API container:

```bash
docker compose exec api sh
```

Enter PostgreSQL:

```bash
docker compose exec database \
  psql -U postgres -d tasks
```

## Kubernetes

Do not add Kubernetes resources to this repository.

Kubernetes manifests and deployment automation belong in:

[kubernetes-task-manager](https://github.com/gabrielacebal/kubernetes-task-manager)

This project should produce the Docker image that Kubernetes consumes.
