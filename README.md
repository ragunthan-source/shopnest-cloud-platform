# ShopNest – Self-Healing, Multi-Environment Cloud Platform on AWS

## Table of Contents
1. [Executive Summary](#1-executive-summary)
2. [Key Platform Features](#2-key-platform-features)
3. [Technology Stack](#3-technology-stack)
4. [Architecture Diagrams](#4-architecture-diagrams)
   - [Overall Cloud Architecture](#41-overall-cloud-architecture)
   - [Multi-AZ Network Architecture](#42-multi-az-network-architecture)
   - [CI/CD Deployment Pipeline](#43-cicd-deployment-pipeline)
   - [Application Request Flow](#44-application-request-flow)
   - [Disaster Recovery & Self-Healing](#45-disaster-recovery--self-healing)
5. [Repository Structure](#5-repository-structure)
6. [Application Overview](#6-application-overview)
7. [Infrastructure as Code (Terraform)](#7-infrastructure-as-code-terraform)
8. [Kubernetes Orchestration & GitOps](#8-kubernetes-orchestration--gitops)
9. [CI/CD Automation & GitHub OIDC](#9-cicd-automation--github-oidc)
10. [Observability & Monitoring](#10-observability--monitoring)
11. [Configuration Management (Ansible)](#11-configuration-management-ansible)
12. [Local Development Quickstart](#12-local-development-quickstart)
13. [Failure Testing Plans](#13-failure-testing-plans)
14. [AWS Cost Analysis](#14-aws-cost-analysis)
15. [Documentation Index](#15-documentation-index)

---

## 1. Executive Summary

**ShopNest** is an e-commerce cloud platform designed to demonstrate modern DevOps, platform engineering, and cloud architecture capabilities on Amazon Web Services (AWS). 

The platform addresses real-world engineering challenges: zero-downtime rolling updates, cross-AZ high availability, dynamic pod autoscaling under load, zero static credentials in CI/CD via OpenID Connect (OIDC), least-privilege IAM and Kubernetes RBAC, and full-stack observability with the Four Golden Signals.

The repository is organized for technical review, local testing via Docker Compose, and eventual automated provisioning to an AWS account.

---

## 2. Key Platform Features

- **Multi-AZ Fault Tolerance**: VPC spanning 3 Availability Zones with dedicated public, private application, and isolated database subnets.
- **Self-Healing Orchestration**: Amazon EKS cluster with 3-tiered Kubernetes health probes (`startupProbe`, `livenessProbe`, `readinessProbe`) that automatically restart and reschedule failed pods.
- **Zero Static AWS Secrets in CI/CD**: Ephemeral GitHub Actions authentication via AWS STS OpenID Connect (`AssumeRoleWithWebIdentity`).
- **Dynamic Autoscaling**: Horizontal Pod Autoscaler (HPA) targeting CPU (70%) and Memory (80%) with a 300-second stabilization window to prevent thrashing.
- **Native S3 State Locking**: Remote Terraform state locking using Terraform 1.10+ native S3 lockfiles (`use_lockfile = true`), eliminating DynamoDB costs.
- **Zero-Trust Network Policies**: Default-deny pod network policies restricting ingress and egress to explicit service ports.
- **Full Observability Stack**: Custom Prometheus metrics (latency percentiles, request count, error rates), Alertmanager routing, pre-configured Grafana dashboards, and CloudWatch infrastructure alarms.

---

## 3. Technology Stack

| Layer | Technology | Version | Purpose |
| :--- | :--- | :--- | :--- |
| **Cloud Provider** | Amazon Web Services (AWS) | - | VPC, EKS, RDS, ECR, S3, KMS, CloudWatch, IAM |
| **Infrastructure as Code** | HashiCorp Terraform | v1.10.0+ | Modular IaC with native S3 state lockfiles |
| **Container Orchestration**| Kubernetes (Amazon EKS) | v1.31 | Deployments, HPA, PDB, Ingress, NetworkPolicies |
| **Backend API** | Python / FastAPI | 3.11 / 0.115 | Async REST API, SQLAlchemy ORM, Prometheus metrics |
| **Frontend UI** | React / HTML5 / CSS3 | 18.3 | Responsive e-commerce single-page application |
| **Database** | PostgreSQL | 16.3 | Relational database on Amazon RDS (Multi-AZ) |
| **Container Engine** | Docker / Docker Compose | 24.0+ | Hardened multi-stage builds, non-root users |
| **CI/CD Automation** | GitHub Actions | - | 12-stage delivery pipeline with OIDC authentication |
| **Configuration Mgmt** | Ansible | 2.15+ | Ubuntu baseline hardening, SSH tightening, bastion setup |
| **Observability** | Prometheus / Grafana | 2.54 / 11.1 | Telemetry scraping, alerting rules, APM dashboards |
| **Security Scanning** | Aquasec Trivy | 0.24 | Automated container image vulnerability scanning |

---

## 4. Architecture Diagrams

### 4.1 Overall Cloud Architecture

```mermaid
flowchart TD
    subgraph Clients["Clients & External Consumers"]
        Browser["User Browser / Client"]
    end

    subgraph AWSCloud["AWS Cloud (us-east-1)"]
        subgraph Edge["Edge & Ingress Tier"]
            ALB["AWS Application Load Balancer"]
            ACM["AWS Certificate Manager (TLS 1.3)"]
        end

        subgraph VPC["Multi-AZ VPC (10.100.0.0/16)"]
            subgraph EKS["Amazon EKS Cluster (Private App Subnets)"]
                IngressCtrl["AWS Load Balancer Controller"]
                FrontendPods["React Frontend Pods (Nginx, :8080)"]
                BackendPods["FastAPI Backend Pods (Python, :8000)"]
                HPA["Horizontal Pod Autoscaler"]
                Prometheus["Prometheus Server (:9090)"]
            end

            subgraph DataTier["Isolated Database Subnets"]
                RDSPrimary["Amazon RDS PostgreSQL (Primary)"]
                RDSStandby["Amazon RDS PostgreSQL (Standby AZ)"]
            end
        end

        subgraph Supporting["Managed AWS Cloud Services"]
            ECR["Amazon ECR (Backend & Frontend)"]
            S3["Amazon S3 (Media Assets & State)"]
            KMS["AWS KMS (Envelope Encryption)"]
            SecretsMgr["AWS Secrets Manager"]
            CloudWatch["CloudWatch Logs & Metric Alarms"]
        end
    end

    Browser -->|HTTPS :443| ALB
    ACM --- ALB
    ALB -->|Forward /*| FrontendPods
    ALB -->|Forward /api/*| BackendPods
    FrontendPods -.->|API Requests| BackendPods
    BackendPods -->|SQL :5432| RDSPrimary
    RDSPrimary -.->|Sync Replication| RDSStandby
    BackendPods -->|KMS Decryption| KMS
    BackendPods -->|Fetch Secrets| SecretsMgr
    Prometheus -->|Scrape /metrics| BackendPods
    CloudWatch -->|Trigger Alarms| Supporting
```

---

### 4.2 Multi-AZ Network Architecture

```mermaid
flowchart LR
    subgraph Internet["Public Internet"]
        IGW["Internet Gateway (IGW)"]
    end

    subgraph VPC["VPC: 10.100.0.0/16 (3 Availability Zones)"]
        subgraph AZ_A["us-east-1a"]
            PubA["Public Subnet A<br/>10.100.1.0/24<br/>(ALB / NAT GW A)"]
            AppA["Private App Subnet A<br/>10.100.11.0/24<br/>(EKS Nodes)"]
            DBA["Private DB Subnet A<br/>10.100.21.0/24<br/>(RDS Primary)"]
        end

        subgraph AZ_B["us-east-1b"]
            PubB["Public Subnet B<br/>10.100.2.0/24<br/>(ALB / NAT GW B)"]
            AppB["Private App Subnet B<br/>10.100.12.0/24<br/>(EKS Nodes)"]
            DBB["Private DB Subnet B<br/>10.100.22.0/24<br/>(RDS Standby)"]
        end

        subgraph AZ_C["us-east-1c"]
            PubC["Public Subnet C<br/>10.100.3.0/24<br/>(ALB / NAT GW C)"]
            AppC["Private App Subnet C<br/>10.100.13.0/24<br/>(EKS Nodes)"]
            DBC["Private DB Subnet C<br/>10.100.23.0/24<br/>(RDS Spare)"]
        end
    end

    IGW <--> PubA & PubB & PubC
    PubA -->|NAT Egress| AppA
    PubB -->|NAT Egress| AppB
    PubC -->|NAT Egress| AppC
    AppA & AppB & AppC -->|Port 5432 Ingress Only| DBA
```

---

### 4.3 CI/CD Deployment Pipeline

```mermaid
flowchart TD
    Commit["Git Push / PR"] --> Lint["1. Linting & Formatting<br/>(flake8, terraform fmt)"]
    Lint --> Test["2. Unit & Integration Tests<br/>(unittest, jest)"]
    Test --> DockerBuild["3. Docker Multi-Stage Build"]
    DockerBuild --> Trivy["4. Trivy Vulnerability Scan"]
    Trivy --> OIDC["5. AWS OIDC Authentication<br/>(AssumeRoleWithWebIdentity)"]
    OIDC --> ECRPush["6. Push Images to Amazon ECR"]
    ECRPush --> DevDeploy["7. Auto-Deploy Dev (Kustomize)"]
    DevDeploy --> Approval{"8. Production Approval Gate<br/>(Manual Review)"}
    Approval -->|Approved| ProdDeploy["9. Zero-Downtime Prod Deploy"]
    ProdDeploy --> Verification["10. Smoke Tests & Verification"]
```

---

### 4.4 Application Request Flow

```mermaid
sequenceDiagram
    autonumber
    actor User as Client Browser
    participant ALB as AWS Application Load Balancer
    participant Frontend as Frontend Pod (Nginx/React)
    participant Backend as Backend Pod (FastAPI)
    participant DB as Amazon RDS PostgreSQL

    User->>ALB: HTTPS GET / (Load ShopNest Catalog)
    ALB->>Frontend: Forward HTTP :8080 /
    Frontend-->>User: 200 OK (HTML & JavaScript Assets)

    User->>ALB: HTTPS GET /api/v1/products
    ALB->>Backend: Forward HTTP :8000 /api/v1/products
    Backend->>DB: SQL: SELECT * FROM products WHERE is_active = true
    DB-->>Backend: Return product catalog rows
    Backend-->>User: 200 OK (JSON Catalog + Prometheus latency update)

    User->>ALB: HTTPS POST /api/v1/orders (Checkout)
    ALB->>Backend: Forward HTTP :8000 /api/v1/orders
    critical Database Transaction
        Backend->>DB: Check stock & decrement inventory
        Backend->>DB: INSERT INTO orders & order_items
    end
    DB-->>Backend: Transaction Committed
    Backend-->>User: 201 Created (Order Confirmed)
```

---

### 4.5 Disaster Recovery & Self-Healing

```mermaid
flowchart TD
    Alert["Alert Triggered<br/>(Prometheus / CloudWatch)"] --> Triage{"Incident Type"}

    Triage -->|Pod Failure| PodRecovery["Kubelet Restart Policy<br/>Replacement Pod Scheduled<br/>Recovery: < 30s"]
    Triage -->|AZ Outage| AZRecovery["ALB Shifts Traffic to Surviving AZs<br/>RDS Multi-AZ Failover<br/>Recovery: < 60s"]
    Triage -->|Data Corruption| DBRecovery["Point-in-Time Recovery (PITR)<br/>Restore from S3 WAL Logs<br/>Recovery: < 15m"]
```

---

## 5. Repository Structure

```text
shopnest-cloud-platform/
├── README.md                      # Primary project portfolio documentation
├── LICENSE                        # Open-source educational license notice
├── .gitignore                     # Comprehensive exclusions for Terraform, Python, Node, Secrets
├── .dockerignore                  # Docker build context exclusions
├── Makefile                       # Unified task runner (make local-up, make validate, make test-app)
├── CONTRIBUTING.md                # Git branching model, commit conventions, PR requirements
├── SECURITY.md                    # Vulnerability reporting standard & security principles
├── CHANGELOG.md                   # Semantic versioning release and phase history
│
├── docs/                          # Comprehensive technical documentation
│   ├── architecture/              # Architectural deep-dives and Mermaid diagrams
│   │   ├── architecture-overview.md
│   │   ├── network-architecture.md
│   │   ├── ci-cd-architecture.md
│   │   ├── security-architecture.md
│   │   ├── monitoring-architecture.md
│   │   └── diagrams/              # Standalone Mermaid diagram source files (.mmd)
│   ├── development/               # Engineering planning, ADRs, requirements, roadmap
│   │   ├── project-planning.md
│   │   ├── requirements.md
│   │   ├── design-decisions.md    # Architecture Decision Records (ADRs)
│   │   ├── development-roadmap.md # Phases 1 through 11 breakdown
│   │   └── development-journal.md # Progress tracking template
│   ├── deployment/                # Environment deployment guides
│   │   ├── local-setup.md
│   │   ├── aws-deployment-guide.md
│   │   ├── dev-environment.md
│   │   └── production-environment.md
│   ├── operations/                # Runbooks & operational procedures
│   │   ├── disaster-recovery.md
│   │   ├── backup-restore.md
│   │   ├── troubleshooting.md
│   │   └── runbooks/              # Detailed step-by-step incident runbooks
│   ├── testing/                   # Testing strategy & chaos failure plans
│   │   ├── test-strategy.md
│   │   ├── failure-testing.md     # 5 executable failure scenario test plans
│   │   └── security-testing.md
│   └── interview/                 # Technical interview preparation guides
│       ├── project-explanation.md # Elevator pitch and walkthrough
│       ├── architecture-questions.md # 20+ interview Q&As
│       └── technical-decisions.md # Detailed engineering trade-offs
│
├── application/                   # ShopNest microservices
│   ├── frontend/                  # React 18 SPA, Nginx configuration, multi-stage Dockerfile
│   ├── backend/                   # FastAPI REST API, SQLAlchemy ORM, Prometheus metrics
│   └── database/                  # PostgreSQL DDL schema & sample e-commerce seed catalog
│
├── docker/                        # Local container orchestration
│   ├── docker-compose.yml         # Full local stack (Frontend, Backend, DB, Prometheus, Grafana)
│   └── README.md
│
├── terraform/                     # Reusable Infrastructure as Code
│   ├── bootstrap/                 # S3 state bucket, KMS encryption, native S3 locking
│   ├── modules/                   # Reusable infrastructure modules
│   │   ├── networking/            # Multi-AZ VPC, subnets, NAT GW, Flow Logs, Endpoints
│   │   ├── security/              # Customer-managed KMS keys & Secrets Manager
│   │   ├── eks/                   # EKS cluster, managed node groups, IRSA OIDC, add-ons
│   │   ├── ecr/                   # Registries, scanning, lifecycle expiration policies
│   │   ├── rds/                   # PostgreSQL instance, subnet groups, Multi-AZ, encryption
│   │   ├── iam/                   # GitHub Actions OIDC provider, deployment roles, IRSA
│   │   ├── storage/               # Application S3 media bucket, lifecycle, CORS
│   │   └── monitoring/            # CloudWatch log groups, metric alarms, SNS topics
│   └── environments/              # Environment-specific root configurations
│       ├── dev/                   # Single NAT GW, t3.medium, single-AZ RDS
│       └── prod/                  # 3x NAT GWs, m5.large, Multi-AZ RDS, deletion protection
│
├── kubernetes/                    # Declarative Kubernetes manifests
│   ├── base/                      # Deployments, Services, ConfigMaps, ServiceAccounts
│   ├── overlays/                  # Kustomize environment overlays
│   │   ├── dev/                   # Dev replicas (1-2), dev image tags, resource limits
│   │   └── prod/                  # Prod replicas (3-5), topologySpread across AZs
│   ├── ingress/                   # AWS Load Balancer Controller Ingress definitions
│   ├── autoscaling/               # HorizontalPodAutoscalers & PodDisruptionBudgets
│   ├── policies/                  # Zero-trust NetworkPolicies (default-deny, allow-dns)
│   └── monitoring/                # Prometheus Operator ServiceMonitors
│
├── ansible/                       # Host baseline hardening & configuration
│   ├── ansible.cfg
│   ├── inventory/                 # Inventory templates & group variables
│   ├── playbooks/                 # site.yml, hardening.yml, bastion.yml
│   └── roles/                     # common, security, bastion, monitoring_agent
│
├── .github/                       # CI/CD automation
│   └── workflows/
│       ├── ci-cd.yaml             # 12-stage automated pipeline with OIDC authentication
│       ├── pr-validation.yaml     # PR checks: linting, unit tests, terraform fmt, k8s syntax
│       └── terraform-drift-check.yaml # Scheduled drift detection
│
├── monitoring/                    # Observability configurations
│   ├── prometheus/                # Scrape configs & alert rules (Latency, 5xx, Restarts)
│   ├── grafana/                   # Dashboard JSON definitions & datasource auto-provisioning
│   └── alertmanager/              # Alert routing, Slack notifications & on-call email
│
├── scripts/                       # Engineering automation scripts
│   ├── validation/                # validate-all.sh, validate-terraform.sh, validate-k8s.sh
│   ├── local-development/         # start-local.sh, seed-db.sh, stop-local.sh
│   └── operations/                # generate-traffic.sh, simulate-pod-failure.sh, rds-snapshot.sh
│
└── tests/                         # Automated test suites
    ├── application/               # Backend API and schema test cases
    ├── infrastructure/            # Terraform & Kubernetes syntax validation
    ├── security/                  # Secret scanning & Dockerfile hardening verification
    └── integration/               # Health & readiness probe validation
```

---

## 6. Application Overview

ShopNest includes a functional e-commerce microservice application:

### Backend (FastAPI / Python 3.11)
- **Framework**: FastAPI with asynchronous endpoints.
- **ORM**: SQLAlchemy with resilient connection pooling (`pool_pre_ping=True`, `pool_recycle=300`).
- **Telemetry**: Prometheus metrics middleware exporting request count by status code and execution latency histogram.
- **Structured Logging**: JSON formatter emitting `timestamp`, `level`, `request_id`, `duration_ms`, and `client_ip`.
- **Health Probes**:
  - `/healthz`: Liveness check verifying process vitality.
  - `/readyz`: Readiness check verifying live PostgreSQL connectivity.
  - `/metrics`: Prometheus scraping endpoint.

### Frontend (React 18 / Nginx)
- **UI Architecture**: Component-driven single-page application with product catalog grid, search and category filtering, modal detail views, shopping cart drawer, and live platform health status indicators.
- **Container Hardening**: Multi-stage build running on `nginxinc/nginx-unprivileged:alpine` with security headers (`X-Frame-Options DENY`, `X-Content-Type-Options nosniff`) on port 8080.

---

## 7. Infrastructure as Code (Terraform)

### Modular Organization
All AWS infrastructure is encapsulated into clean, reusable modules located in `terraform/modules/`.

### Native S3 State Locking
Terraform 1.10+ native lockfiles are configured in the S3 remote backend:
```hcl
terraform {
  backend "s3" {
    bucket       = "shopnest-terraform-state-backend-prod"
    key          = "environments/prod/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true # Eliminates DynamoDB dependency
  }
}
```

### Dev vs. Prod Environment Comparison

| Dimension | Dev Environment | Prod Environment | Engineering Rationale |
| :--- | :--- | :--- | :--- |
| **NAT Gateways** | 1 (Shared) | 3 (One per AZ) | Dev saves ~$65/mo; Prod prevents cross-AZ single point of failure |
| **EKS Node Type** | `t3.medium` (2 nodes) | `m5.large` (3-6 nodes) | Dev uses burstable compute; Prod guarantees dedicated vCPU & RAM |
| **Pod Spread** | Default Scheduler | `topologySpreadConstraints` | Prod distributes replicas evenly across AWS Availability Zones |
| **RDS Instance** | `db.t4g.micro` (Single-AZ)| `db.t4g.small` (Multi-AZ) | Prod maintains synchronous hot standby in secondary AZ |
| **Backup Window**| 7 days | 30 days (PITR enabled) | Prod enables 30-day point-in-time recovery |
| **ECR Mutability**| `MUTABLE` | `IMMUTABLE` | Prod enforces cryptographic auditability and prevents tag overwriting |
| **Deletion Protection** | Disabled | Enabled | Prod prevents catastrophic accidental deletion |

---

## 8. Kubernetes Orchestration & GitOps

### Deployment Manifests
- Uses **Kustomize** to overlay environment-specific patches onto a common base without template sprawl.
- **Ingress**: Uses AWS Load Balancer Controller with `alb.ingress.kubernetes.io/target-type: ip`, routing traffic directly to pod IP addresses assigned by the AWS VPC CNI.
- **Autoscaling**: HorizontalPodAutoscaler targets 70% CPU and 80% Memory with scale-down stabilization windows.
- **Availability Guardrails**: PodDisruptionBudget ensures `maxUnavailable: 1` during node drains and cluster updates.
- **Zero Trust**: `NetworkPolicy` resources enforce default-deny ingress and egress across the namespace.

---

## 9. CI/CD Automation & GitHub OIDC

### Ephemeral OIDC Authentication
The GitHub Actions workflow connects to AWS STS without long-lived static keys:
```yaml
permissions:
  id-token: write
  contents: read

steps:
  - name: Authenticate to AWS via OIDC
    uses: aws-actions/configure-aws-credentials@v4
    with:
      role-to-assume: ${{ secrets.AWS_PROD_OIDC_ROLE_ARN }}
      aws-region: us-east-1
```

### Production Approval Gate
Workflows deploying to `production` utilize GitHub Environment Protection rules requiring manual approval from designated platform leads before initiating production container rollouts.

---

## 10. Observability & Monitoring

### The Four Golden Signals
1. **Latency**: Monitored via FastAPI Prometheus histogram (`shopnest_http_request_duration_seconds`). Alerts trigger if 95th percentile latency exceeds 500ms for 3 minutes.
2. **Traffic**: Monitored via request rate per second (`shopnest_http_requests_total`).
3. **Errors**: Evaluated as percentage of 5xx HTTP responses over total requests. Alerts trigger if error rate exceeds 5%.
4. **Saturation**: Monitored across EKS nodes and RDS CPU/Memory utilization. Alerts trigger if utilization exceeds 85%.

### Dashboards & Alerts
- Pre-provisioned Grafana dashboards for Application APM and Kubernetes Cluster Health.
- Prometheus Alertmanager routing critical incidents to Slack channels and on-call notification endpoints.

---

## 11. Configuration Management (Ansible)

For instances outside Kubernetes (such as Bastion jump hosts):
- **Baseline Hardening**: Kernel `sysctl` security parameter tuning (SYN flood protection, ICMP broadcast ignore).
- **SSH Hardening**: Disables password authentication, disables root login, enforces client alive timeouts, and restricts auth attempts to 3.
- **Intrusion Prevention**: Configures `fail2ban` jails and `ufw` firewall rules.
- **Telemetry**: Deploys Prometheus `node_exporter` systemd service.

---

## 12. Local Development Quickstart

You can spin up the complete application stack locally in seconds without an AWS account:

```bash
# 1. Start the stack
make local-up

# 2. View endpoints:
#    - React Frontend:     http://localhost:3000
#    - FastAPI Swagger UI: http://localhost:8000/docs
#    - Prometheus UI:      http://localhost:9090
#    - Grafana Dashboards: http://localhost:3001 (admin/admin)

# 3. Run validation test suite
make validate

# 4. Stop the stack
make local-down
```

---

## 13. Failure Testing Plans

The repository includes five executable failure testing plans in [`docs/testing/failure-testing.md`](docs/testing/failure-testing.md):

1. **Pod Termination & Self-Healing**: Verifies Kubelet recreation of terminated pods with zero client errors.
2. **Bad Release Rollback**: Verifies zero-downtime rollback when a broken image is deployed.
3. **CPU Load Generation & HPA**: Simulates traffic surges, verifies HPA scale-up, and tests scale-down stabilization.
4. **PostgreSQL Point-in-Time Recovery**: Restores database from automated snapshot to a target timestamp.
5. **Security Group Misconfiguration**: Simulates dropped database packets, diagnoses using VPC Flow Logs, and restores connectivity.

---

## 14. AWS Cost Analysis

| Component | Dev Environment (Estimated) | Prod Environment (Estimated) | Cost Optimization Strategy |
| :--- | :--- | :--- | :--- |
| **Amazon EKS Control Plane** | $73.00 / month | $73.00 / month | Single cluster per environment |
| **EC2 Worker Nodes** | ~$35.00 (2x t3.medium) | ~$140.00 (3x m5.large) | Sized according to workload needs |
| **NAT Gateways** | ~$32.00 (1x NAT GW) | ~$96.00 (3x NAT GWs) | Dev uses single shared NAT GW |
| **Amazon RDS PostgreSQL** | ~$15.00 (db.t4g.micro) | ~$55.00 (db.t4g.small Multi-AZ) | AWS Graviton2 processors |
| **VPC Endpoints & S3** | ~$5.00 | ~$15.00 | S3 Gateway Endpoint is free |
| **Total Estimated** | **~$160 / month** | **~$379 / month** | Clean teardown via `terraform destroy` |

---

## 15. Documentation Index

- **Architecture Deep-Dives**:
  - [Architecture Overview](docs/architecture/architecture-overview.md)
  - [Network Architecture](docs/architecture/network-architecture.md)
  - [CI/CD Pipeline Architecture](docs/architecture/ci-cd-architecture.md)
  - [Security & Threat Model](docs/architecture/security-architecture.md)
  - [Observability Architecture](docs/architecture/monitoring-architecture.md)
- **Deployment & Runbooks**:
  - [AWS Deployment Guide](docs/deployment/aws-deployment-guide.md)
  - [Disaster Recovery Guide](docs/operations/disaster-recovery.md)
  - [Backup & Restore Procedures](docs/operations/backup-restore.md)
  - [Operational Runbooks](docs/operations/runbooks/)
- **Technical Interview Guides**:
  - [Project Walkthrough & Pitch](docs/interview/project-explanation.md)
  - [20+ Technical Interview Q&As](docs/interview/architecture-questions.md)
  - [Engineering Trade-Offs](docs/interview/technical-decisions.md)
- **Roadmap & Planning**:
  - [11-Phase Development Roadmap](docs/development/development-roadmap.md)
  - [Architecture Decision Records (ADRs)](docs/development/design-decisions.md)
  - [Engineering Requirements](docs/development/requirements.md)
