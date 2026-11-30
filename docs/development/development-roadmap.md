# ShopNest – Engineering Development Roadmap & Execution Phases

This roadmap documents the engineering lifecycle of the ShopNest platform across 11 discrete phases.

---

## Phase 1: Requirements and Architecture Planning
- **Planned**: Define product boundaries, target availability, latency SLAs, and compliance scope for a modern e-commerce cloud platform.
- **Designed**: High-level multi-tier cloud topology, request lifecycle, service boundaries, and technology stack selection.
- **Files Created**: `docs/development/requirements.md`, `docs/development/design-decisions.md`, `docs/architecture/architecture-overview.md`.
- **Technical Decisions**: Adopted FastAPI for async performance and auto-generated OpenAPI schemas; selected Amazon EKS over ECS for portable Kubernetes primitives.
- **Challenges to Investigate**: Managing AWS cost trade-offs between dev and prod environments (NAT Gateways, Multi-AZ RDS).
- **Validation Steps**: Peer review of architecture diagrams and SLA targets.
- **Completion Criteria**: Complete architectural specification and formal requirements document approved.

---

## Phase 2: AWS Networking Design
- **Planned**: Design a resilient, segmented VPC architecture spanning three Availability Zones.
- **Designed**: Class B CIDR allocation (`10.0.0.0/16` dev, `10.100.0.0/16` prod), subnet tiers (public, private app, private db), route tables, NAT topology, and VPC flow logs.
- **Files Created**: `docs/architecture/network-architecture.md`, `docs/architecture/diagrams/network.mmd`.
- **Technical Decisions**: Implemented single NAT GW toggle for dev (cost saving) vs 3x NAT GWs for prod (fault tolerance); created S3 Gateway Endpoint to avoid NAT data charges.
- **Challenges to Investigate**: IP exhaustion in private application subnets when scaling Kubernetes pods via AWS VPC CNI.
- **Validation Steps**: Subnet mask calculations verifying at least 250 usable IPs per subnet.
- **Completion Criteria**: Network architecture diagrams and routing specifications finalized.

---

## Phase 3: Terraform Infrastructure Modules
- **Planned**: Author reusable, modular Infrastructure as Code (IaC) with remote state management and state locking.
- **Designed**: Dedicated modules for networking, security, eks, ecr, rds, iam, storage, and monitoring; separated `dev` and `prod` environment roots.
- **Files Created**: `terraform/bootstrap/*`, `terraform/modules/*`, `terraform/environments/*`.
- **Technical Decisions**: Configured Terraform 1.10+ native S3 state lockfiles (`use_lockfile = true`) eliminating DynamoDB requirements.
- **Challenges to Investigate**: Managing cross-module resource dependencies and avoiding circular IAM role references.
- **Validation Steps**: Executed `terraform fmt -check -recursive` and validated variable mappings.
- **Completion Criteria**: All Terraform configurations formatted and internally consistent.

---

## Phase 4: Application Development
- **Planned**: Develop realistic, small e-commerce application with React frontend and FastAPI backend.
- **Designed**: Catalog browsing, product detail view, cart state management, transactional checkout, and dedicated Kubernetes health endpoints (`/healthz`, `/readyz`).
- **Files Created**: `application/backend/*`, `application/frontend/*`, `application/database/*`.
- **Technical Decisions**: Implemented structured JSON logging with request IDs; added Prometheus metrics middleware measuring request latency and count.
- **Challenges to Investigate**: Preventing inventory overselling during concurrent checkout requests.
- **Validation Steps**: Python syntax verification and unit test suite execution.
- **Completion Criteria**: Backend API and React frontend fully functional with database integration.

---

## Phase 5: Docker Containerization
- **Planned**: Containerize frontend and backend applications using secure, minimal Docker images.
- **Designed**: Multi-stage builds, unprivileged non-root users (`appuser` UID 10001, `nginx` UID 101), dropped capabilities, and Docker Compose local environment.
- **Files Created**: `application/backend/Dockerfile`, `application/frontend/Dockerfile`, `docker/docker-compose.yml`, `docker/README.md`.
- **Technical Decisions**: Used `python:3.11-slim-bookworm` and `nginx-unprivileged:alpine` to minimize CVE footprint.
- **Challenges to Investigate**: Running Nginx on unprivileged port 8080 and handling client-side SPA routing (`try_files $uri /index.html`).
- **Validation Steps**: Dockerfile syntax audits and local compose stack verification.
- **Completion Criteria**: Working local multi-container development environment.

---

## Phase 6: Kubernetes Orchestration
- **Planned**: Author cloud-native manifests for Amazon EKS deployment.
- **Designed**: Base manifests, Kustomize overlays (`dev`/`prod`), AWS Load Balancer Controller Ingress, HPAs, PodDisruptionBudgets, and NetworkPolicies.
- **Files Created**: `kubernetes/base/*`, `kubernetes/ingress/*`, `kubernetes/autoscaling/*`, `kubernetes/policies/*`, `kubernetes/overlays/*`.
- **Technical Decisions**: Implemented pod anti-affinity and `topologySpreadConstraints` across AZs in production.
- **Challenges to Investigate**: ALB Controller TargetGroupBinding latency during pod scaling events.
- **Validation Steps**: Validated YAML schema syntax across all Kubernetes files.
- **Completion Criteria**: Fully declarative Kustomize structure supporting multiple environments.

---

## Phase 7: CI/CD Automation
- **Planned**: Build a 12-stage automated delivery pipeline with GitHub Actions.
- **Designed**: Automated testing, Trivy vulnerability scanning, AWS OIDC authentication, ECR image push, automated dev rollout, and manual approval gate for production.
- **Files Created**: `.github/workflows/ci-cd.yaml`, `.github/workflows/pr-validation.yaml`, `.github/workflows/terraform-drift-check.yaml`.
- **Technical Decisions**: Replaced static AWS access keys with ephemeral AWS STS OIDC federation.
- **Challenges to Investigate**: Managing concurrency and preventing race conditions during simultaneous branch pushes.
- **Validation Steps**: GitHub Actions workflow syntax validation.
- **Completion Criteria**: Production-ready GitHub Actions workflow with zero static credentials.

---

## Phase 8: Security Implementation
- **Planned**: Establish defense-in-depth across network, compute, IAM, and container tiers.
- **Designed**: AWS KMS customer-managed encryption keys, AWS Secrets Manager templates, least-privilege IAM policies, Kubernetes NetworkPolicies.
- **Files Created**: `docs/architecture/security-architecture.md`, `SECURITY.md`, `kubernetes/policies/network-policies.yaml`.
- **Technical Decisions**: Implemented default-deny network policy for all ingress/egress within the Kubernetes application namespace.
- **Challenges to Investigate**: Ensuring CoreDNS egress is explicitly allowed when default-deny is applied.
- **Validation Steps**: Audited manifests for absence of hardcoded passwords and tokens.
- **Completion Criteria**: Complete security policy and zero-trust configuration established.

---

## Phase 9: Monitoring and Observability
- **Planned**: Implement full-stack observability with Prometheus, Alertmanager, Grafana, and CloudWatch.
- **Designed**: Scrape configurations, alert rules for latency/errors/restarts, Alertmanager Slack routing, and production Grafana dashboards.
- **Files Created**: `monitoring/prometheus/*`, `monitoring/alertmanager/*`, `monitoring/grafana/*`, `terraform/modules/monitoring/*`.
- **Technical Decisions**: Standardized on Prometheus 4 Golden Signals (Latency, Traffic, Errors, Saturation).
- **Challenges to Investigate**: Alert flapping during transient burst traffic spikes (mitigated via `stabilizationWindowSeconds` and `for: 3m`).
- **Validation Steps**: Validated Prometheus rule syntax and Grafana dashboard JSON schema.
- **Completion Criteria**: Observability stack configurations verified.

---

## Phase 10: Reliability and Disaster Recovery
- **Planned**: Architect self-healing automation, backup schedules, and disaster recovery procedures.
- **Designed**: Kubernetes rolling updates, pod crash recovery, RDS Multi-AZ automatic failover, and point-in-time recovery runbooks.
- **Files Created**: `docs/operations/disaster-recovery.md`, `docs/operations/backup-restore.md`, `docs/operations/troubleshooting.md`, `docs/operations/runbooks/*`.
- **Technical Decisions**: Established RPO <= 5 minutes and RTO <= 15 minutes targets.
- **Challenges to Investigate**: Database connection pool exhaustion during failover transitions.
- **Validation Steps**: Authored step-by-step verification commands and rollback checklists.
- **Completion Criteria**: Comprehensive disaster recovery and operations runbooks completed.

---

## Phase 11: Testing and Documentation
- **Planned**: Create failure testing plans, technical interview guides, and a comprehensive GitHub README.
- **Designed**: 5 realistic failure scenarios with exact commands, verification steps, and interview explanations; 20+ technical interview questions and answers.
- **Files Created**: `docs/testing/*`, `docs/interview/*`, `README.md`.
- **Technical Decisions**: Formatted test plans strictly as executable procedures rather than fabricated results.
- **Challenges to Investigate**: Explaining complex architectural trade-offs concisely in technical interviews.
- **Validation Steps**: Validated full repository links, syntax, and formatting consistency.
- **Completion Criteria**: Complete, GitHub-ready portfolio repository.
