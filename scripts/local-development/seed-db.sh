#!/usr/bin/env bash
set -euo pipefail

# Injects schema and initial seed data into running PostgreSQL container
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

echo "Seeding ShopNest database..."
docker exec -i shopnest-postgres psql -U shopnest_user -d shopnest_db < "${REPO_ROOT}/application/database/init.sql"
docker exec -i shopnest-postgres psql -U shopnest_user -d shopnest_db < "${REPO_ROOT}/application/database/seed_data.sql"

echo "Database seeded successfully. Current product count:"
docker exec -i shopnest-postgres psql -U shopnest_user -d shopnest_db -c "SELECT count(*) FROM products;"
