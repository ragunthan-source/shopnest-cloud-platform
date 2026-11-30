# ShopNest – Local Setup & Development Guide

## Prerequisites
- **Docker Engine** (v24.0+) & **Docker Compose** (v2.20+)
- **Python** (v3.11+)
- **Node.js** (v20+) & **npm** (v10+)
- **Make** utility

## Step-by-Step Local Deployment

### 1. Clone & Enter Repository
```bash
git clone https://github.com/your-username/shopnest-cloud-platform.git
cd shopnest-cloud-platform
```

### 2. Start Full Local Stack
```bash
make local-up
# Alternatively:
# bash scripts/local-development/start-local.sh
```

### 3. Verify Services
- **React Frontend**: [http://localhost:3000](http://localhost:3000)
- **FastAPI Documentation**: [http://localhost:8000/docs](http://localhost:8000/docs)
- **Backend Prometheus Metrics**: [http://localhost:8000/metrics](http://localhost:8000/metrics)
- **Prometheus UI**: [http://localhost:9090](http://localhost:9090)
- **Grafana Dashboards**: [http://localhost:3001](http://localhost:3001) (`admin` / `admin`)

### 4. Run Application Tests
```bash
make test-app
```

### 5. Stop Local Stack
```bash
make local-down
```
