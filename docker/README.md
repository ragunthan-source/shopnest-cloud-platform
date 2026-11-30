# ShopNest Local Docker Stack

This directory contains the Docker Compose environment enabling full local development and testing of the ShopNest cloud platform before deploying to Amazon EKS.

## Services & Port Mappings

| Service | Port | Endpoint / Purpose | Credentials / Access |
| :--- | :--- | :--- | :--- |
| **Frontend** | `3000` | `http://localhost:3000` (React SPA) | Public UI |
| **Backend** | `8000` | `http://localhost:8000/docs` (Swagger UI) | Public API |
| **PostgreSQL** | `5432` | `localhost:5432` | `shopnest_user` / `shopnest_dev_password` |
| **Prometheus**| `9090` | `http://localhost:9090` (Metrics Explorer)| Open |
| **Grafana** | `3001` | `http://localhost:3001` (Dashboards) | `admin` / `admin` |

## Quick Start

### 1. Start the Environment
```bash
# From repository root
make local-up
# Or directly via docker compose:
docker compose -f docker/docker-compose.yml up --build -d
```

### 2. Verify Health
```bash
# Check container status
docker compose -f docker/docker-compose.yml ps

# Ping backend liveness & readiness
curl -i http://localhost:8000/healthz
curl -i http://localhost:8000/readyz
```

### 3. Connect to PostgreSQL
```bash
docker exec -it shopnest-postgres psql -U shopnest_user -d shopnest_db -c "\dt"
docker exec -it shopnest-postgres psql -U shopnest_user -d shopnest_db -c "SELECT id, name, price, stock_quantity FROM products;"
```

### 4. Stop the Environment
```bash
# Stop containers while preserving volume data
make local-down
# Or wipe volumes for clean state:
docker compose -f docker/docker-compose.yml down -v
```
