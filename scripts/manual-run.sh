#!/usr/bin/env bash
# Runs the same setup as docker-compose.yml using plain docker commands,
# to show what Compose does for you behind the scenes.
set -euo pipefail

docker network create notes-frontend 2>/dev/null || true
docker network create notes-backend 2>/dev/null || true
docker volume create notes-redis-data >/dev/null

# Redis: backend network only, data in a named volume
docker run -d --name notes-redis \
  --network notes-backend \
  -v notes-redis-data:/data \
  --restart unless-stopped \
  redis:7-alpine redis-server --appendonly yes

# Web app: built locally, joins the backend network first...
docker build -t docker-notes-web:1.0 ./app
docker run -d --name notes-web \
  --network notes-backend \
  -e REDIS_HOST=notes-redis \
  --restart unless-stopped \
  docker-notes-web:1.0
# ...then also joins the frontend network so nginx can reach it
docker network connect notes-frontend notes-web

# Nginx: frontend network only, published on port 8080
docker run -d --name notes-proxy \
  --network notes-frontend \
  -p 8080:80 \
  -v "$(pwd)/nginx/manual.conf:/etc/nginx/conf.d/default.conf:ro" \
  --restart unless-stopped \
  nginx:1.27-alpine

echo "App running at http://localhost:8080"
