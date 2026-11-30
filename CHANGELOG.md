# Changelog

All notable changes to the ShopNest Cloud Platform project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-11-30

### Added
- **Core Architecture**: Designed multi-tier e-commerce platform architecture with multi-AZ AWS VPC.
- **Application Services**:
  - Python FastAPI backend with health/readiness probes, structured logging, and Prometheus metrics.
  - React frontend with product catalog, cart management, and responsive UI.
  - PostgreSQL schema with initialization scripts and realistic sample catalog.
- **Infrastructure as Code (Terraform)**:
  - Reusable modules for Networking (VPC, Subnets, NAT GW, Endpoints, Flow Logs), EKS, RDS, ECR, IAM, Storage, and CloudWatch.
  - S3 remote state backend configuration with native S3 state lockfiles (`use_lockfile = true`).
  - Separated `dev` and `prod` environment declarations with distinct sizing and high-availability settings.
- **Containerization & Local Dev**:
  - Unprivileged multi-stage Dockerfiles for backend and frontend.
  - Docker Compose stack enabling full local stack orchestration with Postgres and Prometheus.
- **Kubernetes & GitOps**:
  - Base manifests and Kustomize overlays for `dev` and `prod`.
  - AWS Load Balancer Controller Ingress definitions.
  - HorizontalPodAutoscaler (HPA) and PodDisruptionBudget (PDB) policies.
  - Strict NetworkPolicies enforcing zero-trust pod communication.
- **CI/CD Automation**:
  - GitHub Actions workflow utilizing AWS OIDC authentication (no static IAM credentials).
  - Trivy vulnerability scanner integration for container images.
  - Automated deployment to `dev` environment and manual gate for `prod`.
- **Configuration Management**:
  - Ansible playbooks and roles for Ubuntu baseline hardening, SSH tightening, fail2ban, and bastion host setup.
- **Observability**:
  - Prometheus custom scrape configurations and alerting rules for application latency, errors, and system metrics.
  - Grafana dashboard specifications for application throughput and Kubernetes cluster health.
  - CloudWatch alarms for infrastructure metrics and RDS saturation.
- **Documentation & Runbooks**:
  - Comprehensive architectural specifications, network diagrams (Mermaid), and threat models.
  - Detailed disaster recovery procedures and 5 failure scenario test plans.
  - Technical interview questions and engineering trade-off explanations.
