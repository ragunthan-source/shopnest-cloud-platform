#!/usr/bin/env bash
set -euo pipefail

# ShopNest Local Development Launcher
echo "=================================================="
echo " Starting ShopNest Local Containerized Stack     "
echo "=================================================="

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "${REPO_ROOT}"

echo "[1/3] Spinning up containers via Docker Compose..."
docker compose -f docker/docker-compose.yml up --build -d

echo "[2/3] Waiting for PostgreSQL database readiness..."
RETRIES=20
until docker exec shopnest-postgres pg_isready -U shopnest_user -d shopnest_db > /dev/null 2>&1 || [ $RETRIES -eq 0 ]; do
    echo "Waiting for PostgreSQL... ($RETRIES retries left)"
    RETRIES=$((RETRIES-1))
    sleep 2
done

if [ $RETRIES -eq 0 ]; then
    echo "ERROR: PostgreSQL failed to become healthy in time."
    docker compose -f docker/docker-compose.yml logs postgres
    exit 1
fi

echo "[3/3] Checking Backend API liveness..."
RETRIES=15
until curl -s http://localhost:8000/healthz | grep -q "ok" || [ $RETRIES -eq 0 ]; do
    echo "Waiting for Backend API... ($RETRIES retries left)"
    RETRIES=$((RETRIES-1))
    sleep 2
done

echo ""
echo "=================================================="
echo " ShopNest Local Stack Ready!"
echo " - React Frontend:      http://localhost:3000"
echo " - FastAPI Swagger UI:  http://localhost:8000/docs"
echo " - Backend Metrics:     http://localhost:8000/metrics"
echo " - Prometheus Server:   http://localhost:9090"
echo " - Grafana Dashboards:  http://localhost:3001 (admin/admin)"
echo "=================================================="
