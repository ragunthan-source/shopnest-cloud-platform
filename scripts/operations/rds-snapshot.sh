#!/usr/bin/env bash
set -euo pipefail

# Initiates manual RDS snapshot prior to application deployments or schema changes
ENVIRONMENT="${1:-prod}"
DB_INSTANCE="shopnest-postgres-${ENVIRONMENT}"
SNAPSHOT_NAME="shopnest-manual-${ENVIRONMENT}-$(date +%Y%m%d-%H%M%S)"

echo "=================================================="
echo " Creating On-Demand Amazon RDS Snapshot           "
echo " Target Instance: $DB_INSTANCE"
echo " Snapshot Name:   $SNAPSHOT_NAME"
echo "=================================================="

if ! command -v aws >/dev/null 2>&1; then
    echo "Notice: AWS CLI is not installed in local environment."
    echo "Command that would be executed in production:"
    echo "  aws rds create-db-snapshot --db-instance-identifier $DB_INSTANCE --db-snapshot-identifier $SNAPSHOT_NAME"
    exit 0
fi

aws rds create-db-snapshot \
    --db-instance-identifier "$DB_INSTANCE" \
    --db-snapshot-identifier "$SNAPSHOT_NAME"

echo "Snapshot request submitted. Monitor status with:"
echo "  aws rds describe-db-snapshots --db-snapshot-identifier $SNAPSHOT_NAME"
