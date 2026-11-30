# ShopNest – Backup & Restore Operational Procedures

## 1. Automated Backup Configuration
- **RDS PostgreSQL**: Automated snapshots take place daily during the `03:00-04:00 UTC` window with 30-day retention in production.
- **Transaction Logs**: Archived to Amazon S3 every 5 minutes, allowing Point-in-Time Recovery (PITR) to any second within the retention window.

---

## 2. Procedure: Creating an On-Demand Manual Snapshot

Before executing high-risk schema migrations or application upgrades:

```bash
SNAPSHOT_ID="shopnest-manual-snap-$(date +%Y%m%d%H%M%S)"
echo "Initiating snapshot: $SNAPSHOT_ID"

aws rds create-db-snapshot \
    --db-instance-identifier shopnest-postgres-prod \
    --db-snapshot-identifier "$SNAPSHOT_ID"

# Wait for snapshot completion
aws rds wait db-snapshot-completed \
    --db-snapshot-identifier "$SNAPSHOT_ID"

echo "Snapshot completed successfully."
```

---

## 3. Procedure: Restoring PostgreSQL from a Point-in-Time

If data corruption or accidental table deletion occurs:

### Step 1: Identify Target Timestamp
Determine the exact UTC timestamp immediately prior to the incident (e.g., `2026-11-30T10:15:00Z`).

### Step 2: Restore to a New DB Instance
```bash
RESTORED_DB_ID="shopnest-postgres-restored-$(date +%s)"

aws rds restore-db-instance-to-point-in-time \
    --source-db-instance-identifier shopnest-postgres-prod \
    --target-db-instance-identifier "$RESTORED_DB_ID" \
    --restore-time "2026-11-30T10:15:00Z" \
    --db-subnet-group-name shopnest-db-subnet-group-prod \
    --vpc-security-group-ids sg-xxxxxx \
    --no-multi-az # Disable Multi-AZ initially to accelerate restore
```

### Step 3: Monitor Restoration Progress
```bash
aws rds wait db-instance-available \
    --db-instance-identifier "$RESTORED_DB_ID"

RESTORED_ENDPOINT=$(aws rds describe-db-instances \
    --db-instance-identifier "$RESTORED_DB_ID" \
    --query "DBInstances[0].Endpoint.Address" \
    --output text)

echo "Restored database available at: $RESTORED_ENDPOINT"
```

### Step 4: Verification & Cutover
1. Connect to `$RESTORED_ENDPOINT` via Bastion host and run table integrity checks:
   ```bash
   psql -h $RESTORED_ENDPOINT -U shopnest_admin -d shopnest_db -c "SELECT count(*) FROM orders;"
   ```
2. Update the Kubernetes `shopnest-config` ConfigMap or Secrets Manager secret with the new hostname.
3. Restart backend pods: `kubectl rollout restart deployment/prod-shopnest-backend -n shopnest-prod`.
