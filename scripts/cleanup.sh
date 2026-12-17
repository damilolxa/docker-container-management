#!/usr/bin/env bash
# Removes everything created by manual-run.sh.
# Pass --volumes to also delete the saved Redis data.
set -uo pipefail

docker rm -f notes-proxy notes-web notes-redis 2>/dev/null
docker network rm notes-frontend notes-backend 2>/dev/null

if [[ "${1:-}" == "--volumes" ]]; then
  docker volume rm notes-redis-data
  echo "Removed containers, networks, and the Redis volume."
else
  echo "Removed containers and networks. Redis data kept in volume notes-redis-data."
fi
