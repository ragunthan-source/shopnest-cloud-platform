# ShopNest – Disaster Recovery & Business Continuity Plan

## 1. RTO & RPO Objectives

- **Recovery Point Objective (RPO)**: <= 5 minutes.
  - Achieved via continuous transaction log archiving on RDS and S3 cross-version backup retention.
- **Recovery Time Objective (RTO)**: <= 15 minutes.
  - Achieved via Multi-AZ automatic failover, Kubernetes self-healing pod recreation, and Terraform automated infrastructure recreation.

## 2. Disaster Scenarios & Recovery Matrix

| Disaster Scenario | Impact Level | Primary Automated Defense | Recovery Runbook | Target Recovery |
| :--- | :--- | :--- | :--- | :--- |
| **Individual Pod Crash** | Low | Kubelet restart policy & Liveness probes | Self-Healing / Kubelet | < 30 seconds |
| **Worker Node Outage** | Medium | EKS Node Group Auto-healing | Automatic rescheduling | < 3 minutes |
| **AWS Availability Zone Failure** | High | Multi-AZ ALB + Multi-AZ RDS | Automatic DNS failover | < 60 seconds |
| **Database Corruption** | Critical | RDS Point-in-Time Recovery (PITR) | `docs/operations/backup-restore.md` | < 15 minutes |
| **Full Region Outage** | Disaster | Terraform multi-region deployment from S3 | Regional DR Playbook | < 45 minutes |

## 3. High Availability Self-Healing Mechanisms

### Kubernetes Pod Auto-Healing
1. Pod crashes or fails liveness check 3 consecutive times (`failureThreshold: 3`).
2. Kubelet terminates container and restarts according to `restartPolicy: Always`.
3. If node suffers hardware failure, Kubernetes controller detects NodeNotReady and reschedules pods onto surviving nodes.

### RDS Multi-AZ Automatic Failover
1. Primary database in AZ-A becomes unreachable.
2. RDS detects loss of heartbeat.
3. Synchronous standby in AZ-B is automatically promoted to primary.
4. Database CNAME record dynamically updates to point to the new primary.
5. Backend pods reconnect automatically via SQLAlchemy pool reconnect.
