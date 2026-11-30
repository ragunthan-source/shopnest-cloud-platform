# ShopNest – Engineering Trade-Offs & Technical Decisions

When designing the ShopNest platform, every architectural choice involved deliberate trade-offs between cost, complexity, operational overhead, and reliability. This document explains the engineering rationale behind these decisions.

---

## 1. Multi-AZ NAT Gateways vs. Single NAT Gateway

### The Trade-off:
- Single NAT Gateway: Cost ~$32/month. If the AZ hosting the NAT Gateway experiences an outage, all private subnets across all AZs lose outbound internet connectivity.
- Multi-AZ NAT Gateways (3x): Cost ~$96/month + data processing fees. Each AZ has dedicated egress redundancy.

### The Decision:
- **Dev**: Single NAT Gateway (`enable_single_nat_gateway = true`). Dev workloads do not require strict 99.9% availability, saving ~$65/month.
- **Prod**: Multi-AZ NAT Gateways (`enable_single_nat_gateway = false`). Guarantees zero cross-AZ dependencies and prevents single-point-of-failure network outages.

---

## 2. Kubernetes Rolling Updates vs. Blue/Green Deployments

### The Trade-off:
- Blue/Green Deployments: Requires running two identical production environments simultaneously, effectively doubling compute costs during deployments.
- Rolling Updates: Uses existing cluster capacity, gradually replacing old pods with new ones.

### The Decision:
- Adopted Kubernetes `RollingUpdate` with `maxSurge: 1, maxUnavailable: 0` alongside rigorous Startup, Readiness, and Liveness probes.
- **Why**: Provides zero-downtime application releases without requiring double the compute infrastructure or complex DNS/ALB traffic switching.

---

## 3. GitHub OIDC vs. Long-Lived IAM User Keys

### The Trade-off:
- Static IAM Access Keys: Simpler initial setup (paste two strings into GitHub Secrets). High security liability; credentials can leak, be committed by mistake, or remain active indefinitely without rotation.
- GitHub OIDC: Requires configuring an IAM OpenID Connect Provider and role trust policies with Subject string condition checks.

### The Decision:
- Implemented **GitHub OIDC authentication**.
- **Why**: Industry best practice. Ephemeral credentials generated dynamically via AWS STS valid for 1 hour only, scoped precisely to repository and branch names.

---

## 4. Kustomize vs. Helm for Kubernetes Management

### The Trade-off:
- Helm: Powerful package manager, but introduces templating complexity (`{{ .Values... }}`), values sprawl, and requires managing Helm charts.
- Kustomize: Native to `kubectl` (`kubectl apply -k`), template-free, uses pure Kubernetes YAML with environment overlays and declarative patches.

### The Decision:
- Selected **Kustomize**.
- **Why**: Clean separation between `base/` resources and environment-specific `overlays/` (`dev` vs `prod`). Easy to understand, diff, and audit without learning a separate templating language.

---

## 5. PostgreSQL on Amazon RDS vs. Self-Hosted PostgreSQL on EKS

### The Trade-off:
- Self-Hosted PostgreSQL on EKS (e.g. CloudNative-PG Operator): Lower AWS bill, but requires complex operational management of StatefulSets, persistent volume replication, snapshot orchestration, and manual failover tuning.
- Amazon RDS PostgreSQL: Managed service with automated backups, automated point-in-time recovery, automated minor upgrades, and synchronous Multi-AZ failover.

### The Decision:
- Selected **Amazon RDS PostgreSQL**.
- **Why**: Production e-commerce platforms cannot compromise database reliability. Offloading backups, Multi-AZ replication, and underlying OS patches to AWS managed services frees engineering focus for application availability.
