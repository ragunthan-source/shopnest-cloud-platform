# Runbook 02: RDS Failover & Connection Pool Saturation

## 1. Trigger / Alert
CloudWatch Alarm: `shopnest-rds-high-connections-prod` or `BackendReadinessDegraded`.

## 2. Investigation Steps

### Step 1: Check RDS Active Connections & Metrics
```bash
aws cloudwatch get-metric-statistics \
    --namespace AWS/RDS \
    --metric-name DatabaseConnections \
    --dimensions Name=DBInstanceIdentifier,Value=shopnest-postgres-prod \
    --start-time $(date -u -d '1 hour ago' +%Y-%m-%dT%H:%M:%SZ) \
    --end-time $(date -u +%Y-%m-%dT%H:%M:%SZ) \
    --period 300 \
    --statistics Average Maximum
```

### Step 2: Trigger Manual Failover (If Primary Unhealthy)
If primary instance host is degraded:
```bash
aws rds reboot-db-instance \
    --db-instance-identifier shopnest-postgres-prod \
    --force-failover
```
*Monitors failover completion (typical duration: 30-60 seconds).*

### Step 3: Mitigate Connection Pool Saturation
- In `application/backend/app/database.py`, the connection pool is configured with `pool_size: 10`, `max_overflow: 20`.
- If pods scale from 2 to 10 under burst load, active connections reach up to 300.
- Mitigation: Scale down idle pods or implement AWS RDS Proxy between EKS and RDS to multiplex connections.
