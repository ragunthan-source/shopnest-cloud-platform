#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "${REPO_ROOT}"

if [ "${1:-}" == "--clean" ]; then
    echo "Stopping containers and wiping local Docker volumes..."
    docker compose -f docker/docker-compose.yml down -v
else
    echo "Stopping containers (preserving volumes)..."
    docker compose -f docker/docker-compose.yml down
fi

echo "ShopNest local stack stopped."
