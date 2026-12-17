# Docker Container Management

A three-container web app I built to practice the core parts of running applications with Docker: images, networks, volumes, health checks, and Docker Compose. This is a clean rebuild of the Docker Container Management project from my IT Operations training at FDM Group.

## What it does

- **web**: a small Python (Flask) app that counts page views and saves notes
- **redis**: stores the visit count and notes
- **proxy**: Nginx in front of the app, the only container open to the outside

```
            port 8080
 browser ──────────────► proxy (nginx) ──► web (flask) ──► redis
                        └── frontend network ──┘ └── backend network ──┘
```

## Things this project shows

| Concept | Where |
|---|---|
| Writing a Dockerfile (slim base image, layer caching, non-root user, health check) | `app/Dockerfile` |
| Multi-container setup with Compose | `docker-compose.yml` |
| Network isolation: Redis is only on the backend network, so it can't be reached from outside | `networks:` in compose |
| Persistent data with a named volume | `redis-data` volume |
| Start order with health checks (`depends_on: condition: service_healthy`) | compose |
| Restart policies | `restart: unless-stopped` |
| Doing the same thing with plain `docker` commands | `scripts/manual-run.sh` |

## Run it

With Docker Compose:

```bash
docker compose up -d --build
# open http://localhost:8080
docker compose ps
docker compose logs -f web
docker compose down          # stop, keep data
docker compose down -v       # stop and delete the volume
```

With plain Docker commands:

```bash
./scripts/manual-run.sh
./scripts/cleanup.sh             # keeps the Redis volume
./scripts/cleanup.sh --volumes   # deletes it too
```

## What happens if...

**...I delete the Redis container?**
The visit count and notes are still there when you start a new one, because they live in the `redis-data` volume, not inside the container. Try it: `docker compose rm -sf redis && docker compose up -d`.

**...I run `docker compose down -v`?**
The `-v` deletes the named volume too, so the data is gone for good.

**...Redis goes down while the app is running?**
The `/health` endpoint returns `503` with `"redis": "down"`, and Docker marks the web container unhealthy. Once Redis comes back, it recovers on its own.

**...I try to reach Redis from the proxy container?**
It fails. The proxy is only on the `frontend` network, and Redis is only on `backend`. Only the web container is on both.

**...a container crashes?**
`restart: unless-stopped` brings it back automatically, unless you stopped it yourself.

## Handy commands

```bash
docker network inspect docker-container-management_backend   # see who's on a network
docker volume inspect docker-container-management_redis-data  # see where data lives
docker exec -it <redis-container> redis-cli LRANGE notes 0 -1 # look at saved notes
docker stats                                                  # live CPU/memory use
```

## Tools

Docker, Docker Compose, Python (Flask, Gunicorn), Redis, Nginx, Bash
