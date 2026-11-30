# ShopNest – Failure Testing & Chaos Engineering Plans

> **IMPORTANT**: This document outlines planned test procedures and verification steps to be executed in an active staging/sandbox environment. These are executable test specifications, not fabricated historical test results.

---

## Test Scenario 1: Pod Termination & Self-Healing Recreation

### 1. Objective
Validate that the Kubernetes control plane automatically detects unexpected container/pod termination and reschedules a new, healthy pod replica to maintain the desired state without service degradation.

### 2. Prerequisites
- ShopNest workloads deployed in `shopnest-dev` or `shopnest-prod`.
- `kubectl` authenticated with cluster administrator privileges.
- Deployment running at least 2 replicas.

### 3. Test Procedure
1. List currently running backend pods:
   ```bash
   kubectl get pods -n shopnest-dev -l app.kubernetes.io/component=backend
   ```
2. Select one running pod and forcefully delete it:
   ```bash
   TARGET_POD=$(kubectl get pods -n shopnest-dev -l app.kubernetes.io/component=backend -o jsonpath='{.items[0].metadata.name}')
   echo "Terminating pod: $TARGET_POD"
   kubectl delete pod "$TARGET_POD" -n shopnest-dev --now
   ```
3. Simultaneously monitor pod status in a watch loop:
   ```bash
   kubectl get pods -n shopnest-dev -l app.kubernetes.io/component=backend -w
   ```

### 4. Expected Result
- The targeted pod transitions to `Terminating`.
- The Kubernetes Deployment controller detects replica count is below desired (1 < 2) and immediately provisions a replacement pod.
- The new pod passes its `startupProbe`, then `readinessProbe`, and transitions to `Running` (1/1).
- Total service interruption to external API callers: **0 seconds** (traffic routed to remaining healthy pod).

### 5. Verification Commands
```bash
# Verify new pod has a fresh creation timestamp and age < 60s
kubectl get pods -n shopnest-dev -l app.kubernetes.io/component=backend

# Send continuous requests during termination to verify 200 OK responses
while true; do curl -s -o /dev/null -w "%{http_code}\n" http://localhost:8000/healthz; sleep 0.5; done
```

### 6. Evidence to Capture
- Output of `kubectl get events -n shopnest-dev --sort-by='.metadata.creationTimestamp'`.
- Terminal recording showing pod termination and replacement pod initialization.

### 7. Cleanup Procedure
- None required; Kubernetes restores deployment to configured desired replicas automatically.

### 8. Technical Interview Explanation
*"In Kubernetes, Deployments manage state through a continuous reconciliation loop. When a pod is deleted, the ReplicaSet controller detects the difference between desired state (2 replicas) and observed state (1 replica). It instantly issues an API call to the Kube-Scheduler to schedule a replacement pod. Because our Service is backed by a Readiness Probe, the new pod only receives traffic once it passes database connectivity checks, preventing 502 Bad Gateway errors."*

---

## Test Scenario 2: Deploying a Faulty Release & Executing Zero-Downtime Rollback

### 1. Objective
Validate that a deployment containing a severe configuration bug or broken startup image is halted by health probes and safely rolled back to the previous stable release with zero client-facing downtime.

### 2. Prerequisites
- Working deployment of `shopnest-backend`.
- Helm or Kustomize deployment pipeline operational.

### 3. Test Procedure
1. Record the current stable deployment revision:
   ```bash
   kubectl rollout history deployment/dev-shopnest-backend -n shopnest-dev
   ```
2. Intentionally deploy an invalid container image tag or broken environment variable:
   ```bash
   kubectl set image deployment/dev-shopnest-backend backend=shopnest-backend:non-existent-tag-v999 -n shopnest-dev
   ```
3. Monitor the rolling update progression:
   ```bash
   kubectl rollout status deployment/dev-shopnest-backend -n shopnest-dev
   ```
4. Observe that the new pod fails with `ImagePullBackOff` or `ErrImagePull`.
5. Execute an immediate zero-downtime rollback:
   ```bash
   kubectl rollout undo deployment/dev-shopnest-backend -n shopnest-dev
   ```

### 4. Expected Result
- Kubernetes attempts to create the new pod, but because `maxUnavailable: 0` is set in the RollingUpdate strategy, old stable pods are never terminated until the new pod is fully ready.
- The faulty pod never receives traffic.
- Rollback cleanly restores the previous deployment revision within seconds.

### 5. Verification Commands
```bash
kubectl rollout status deployment/dev-shopnest-backend -n shopnest-dev
kubectl get pods -n shopnest-dev -l app.kubernetes.io/component=backend
curl -I http://localhost:8000/healthz
```

### 6. Evidence to Capture
- Deployment rollout history output showing revision rollback.
- Continuous ping curl log proving zero failed requests during the attempted bad deployment.

### 7. Cleanup Procedure
- Verify stable revision is active: `kubectl rollout history deployment/dev-shopnest-backend -n shopnest-dev`.

### 8. Technical Interview Explanation
*"By pairing a RollingUpdate strategy of `maxSurge: 1, maxUnavailable: 0` with Kubernetes Startup and Readiness probes, the cluster guarantees that an unready pod never displaces healthy workloads. When `rollout undo` is executed, the deployment controller points the service back to the previous stable ReplicaSet instantly."*

---

## Test Scenario 3: CPU Load Generation, HPA Autoscaling & Alert Verification

### 1. Objective
Validate that high CPU utilization triggers Horizontal Pod Autoscaling (HPA) from 2 to multiple replicas, verifies Prometheus and CloudWatch alerts fire, and confirms scale-down stabilization behavior once load subsides.

### 2. Prerequisites
- Metrics Server installed and running in EKS (`kubectl top pods`).
- ShopNest Backend HPA configured with 70% CPU target.
- Prometheus and Alertmanager running.

### 3. Test Procedure
1. Open a terminal to monitor HPA and pods:
   ```bash
   kubectl get hpa dev-shopnest-backend-hpa -n shopnest-dev -w
   ```
2. Generate synthetic CPU load using the helper script or Apache Bench:
   ```bash
   # Executes parallel load queries hitting the API
   bash scripts/operations/generate-traffic.sh http://localhost:8000 50 10000
   ```
3. Observe CPU utilization rise above 70%.
4. Observe HPA scale up deployment replicas from 2 to 4+.
5. Check Prometheus Alertmanager UI for `HighRequestLatency` or CPU warning triggers.
6. Terminate the load generator and observe the 300-second scale-down stabilization window.

### 4. Expected Result
- HPA scales pods up within 15-30 seconds of sustained load.
- ALB distributes incoming traffic evenly across newly spawned pods.
- Replicas safely scale back down to minimum after 5 minutes of low traffic.

### 5. Verification Commands
```bash
kubectl top pods -n shopnest-dev
kubectl get hpa -n shopnest-dev
curl -s http://localhost:9090/api/v1/alerts | jq .
```

### 6. Evidence to Capture
- Screenshot or log of `kubectl get hpa -w` demonstrating transition: `2 -> 4 -> 6 -> 2`.
- Grafana dashboard screenshot showing CPU spike and corresponding replica count curve.

### 7. Cleanup Procedure
- Stop load generator processes (`killall ab` or stop script).

### 8. Technical Interview Explanation
*"Autoscaling relies on Metrics Server collecting cAdvisor resource telemetry. The HPA calculates desired replicas using the formula: `desired = ceil(current * (current_metric / target_metric))`. To prevent thrashing during bursty network requests, we configured a `stabilizationWindowSeconds: 300` on scale-down, ensuring pods remain available during short traffic pauses."*

---

## Test Scenario 4: PostgreSQL Backup Restoration & Point-in-Time Recovery (PITR)

### 1. Objective
Validate the disaster recovery runbook for restoring an Amazon RDS PostgreSQL database from an automated snapshot or specific point-in-time, measuring Recovery Time (RTO) and verifying table integrity.

### 2. Prerequisites
- Amazon RDS PostgreSQL instance running with automated backups enabled.
- AWS CLI configured with `rds:RestoreDBInstanceToPointInTime` permissions.

### 3. Test Procedure
1. Record current database state and note timestamp `T0`:
   ```bash
   psql -h <rds-endpoint> -U shopnest_admin -d shopnest_db -c "SELECT count(*) FROM orders;"
   T0=$(date -u +%Y-%m-%dT%H:%M:%SZ)
   echo "Baseline timestamp: $T0"
   ```
2. Simulate accidental data loss (e.g., dropping a test order table in sandbox).
3. Execute the point-in-time restore command to a new instance:
   ```bash
   RESTORED_ID="shopnest-rds-restore-test-$(date +%s)"
   aws rds restore-db-instance-to-point-in-time \
       --source-db-instance-identifier shopnest-postgres-dev \
       --target-db-instance-identifier "$RESTORED_ID" \
       --restore-time "$T0" \
       --db-subnet-group-name shopnest-db-subnet-group-dev \
       --vpc-security-group-ids sg-xxxxxx
   ```
4. Measure time taken until `aws rds wait db-instance-available` succeeds.
5. Verify order counts match baseline state `T0`.

### 4. Expected Result
- New database instance provisions with identical data as of timestamp `T0`.
- Data dropped after `T0` is omitted, successfully rolling back corruption.
- RTO target of < 15 minutes achieved.

### 5. Verification Commands
```bash
aws rds describe-db-instances --db-instance-identifier "$RESTORED_ID" --query "DBInstances[0].DBInstanceStatus"
psql -h <new-endpoint> -U shopnest_admin -d shopnest_db -c "SELECT count(*) FROM orders;"
```

### 6. Evidence to Capture
- AWS CLI timestamps measuring duration from restore API call to `available` status.
- Verification query output showing restored database rows.

### 7. Cleanup Procedure
- Delete temporary test instance:
  ```bash
  aws rds delete-db-instance --db-instance-identifier "$RESTORED_ID" --skip-final-snapshot
  ```

### 8. Technical Interview Explanation
*"Point-in-Time Recovery on RDS works by combining the latest daily EBS storage snapshot with continuous Write-Ahead Logs (WAL) stored in S3. When restoring to timestamp T0, AWS creates a new EBS volume from the closest preceding snapshot and replays the WAL logs up to the exact target second."*

---

## Test Scenario 5: Security Group Misconfiguration Troubleshooting via VPC Flow Logs

### 1. Objective
Simulate a network connectivity failure between EKS worker nodes and RDS PostgreSQL, use VPC Flow Logs and CloudWatch Insights to diagnose the dropped packets, and repair the security group rule.

### 2. Prerequisites
- VPC Flow Logs active and logging to CloudWatch.
- EKS cluster and RDS running in private subnets.

### 3. Test Procedure
1. Verify initial healthy connectivity:
   ```bash
   curl http://localhost:8000/readyz # Returns 200 OK
   ```
2. Introduce misconfiguration: remove port 5432 ingress rule from `shopnest-rds-sg`:
   ```bash
   RULE_ID=$(aws ec2 describe-security-group-rules --filters "Name=group-id,Values=<rds-sg-id>" --query "SecurityGroupRules[?FromPort==\`5432\`].SecurityGroupRuleId" --output text)
   aws ec2 revoke-security-group-ingress --group-id <rds-sg-id> --security-group-rule-ids "$RULE_ID"
   ```
3. Observe backend readiness probe fail:
   - Pods transition to unready (`0/1`); ALB stops forwarding traffic.
   - Prometheus fires `BackendReadinessDegraded`.
4. Diagnose using CloudWatch Logs Insights on VPC Flow Logs:
   ```sql
   fields @timestamp, srcAddr, dstAddr, srcPort, dstPort, protocol, action, logStatus
   | filter dstPort = 5432
   | filter action = 'REJECT'
   | sort @timestamp desc
   | limit 20
   ```
5. Confirm dropped packets (`REJECT`) from EKS worker node IP to RDS IP on port 5432.
6. Re-authorize the ingress rule:
   ```bash
   aws ec2 authorize-security-group-ingress --group-id <rds-sg-id> --protocol tcp --port 5432 --source-group <node-sg-id>
   ```

### 4. Expected Result
- CloudWatch Insights clearly identifies `REJECT` packets on port 5432.
- Restoring the security group rule immediately restores `/readyz` probe to 200 OK without restarting pods.

### 5. Verification Commands
```bash
curl http://localhost:8000/readyz
kubectl get pods -n shopnest-dev
```

### 6. Evidence to Capture
- CloudWatch Logs Insights query output table showing REJECT entries.
- Transition of `/readyz` from 503 to 200.

### 7. Cleanup Procedure
- Ensure RDS Security Group permits port 5432 only from EKS Node SG.

### 8. Technical Interview Explanation
*"When debugging silent network timeouts in AWS, VPC Flow Logs provide layer 4 network packet visibility. A timeout at the application layer without a connection refused error almost always indicates packets being dropped by a stateful Security Group (marked REJECT in Flow Logs) or a stateless NACL."*
