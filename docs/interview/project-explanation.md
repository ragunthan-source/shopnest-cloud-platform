# ShopNest – Project Walkthrough & Elevator Pitch

## The 60-Second Elevator Pitch

> *"ShopNest is a self-healing, multi-environment cloud platform on AWS designed for automated e-commerce microservice delivery. I architected the platform using Infrastructure as Code with Terraform, containerized the React and FastAPI application with Docker, and orchestrated workloads on Amazon EKS across three Availability Zones.*
>
> *To solve security and credential leakage risks, I implemented OpenID Connect (OIDC) between GitHub Actions and AWS STS, completely eliminating long-lived access keys. The platform features self-healing through Kubernetes health probes and Horizontal Pod Autoscalers, full-stack observability with Prometheus and Grafana, and automated Multi-AZ failover for RDS PostgreSQL. I also authored five detailed chaos failure test plans to validate recovery objectives under real-world disaster conditions."*

---

## Architectural Walkthrough for Interviewers

### 1. Ingress & Traffic Flow
Traffic arrives at an internet-facing AWS Application Load Balancer provisioned in public subnets across 3 AZs. The AWS Load Balancer Controller provisions target groups that route traffic directly to pod IPs via the AWS VPC CNI. Path-based routing sends `/api/*` and health probes to FastAPI backend pods, and `/*` to React static frontend pods.

### 2. Microservice Isolation & Zero Trust
Pods run in private subnets with unprivileged UIDs. Kubernetes NetworkPolicies enforce default-deny, permitting only frontend pods and Prometheus scrapers to communicate with backend pods on port 8000. PostgreSQL database instances live in completely isolated database subnets accessible only from worker node security groups on port 5432.

### 3. CI/CD & Security Gates
Every commit runs automated linting, unit tests, and Trivy container vulnerability scanning. The runner authenticates via GitHub OIDC to assume an IAM deployment role, pushes images to Amazon ECR, updates development automatically, and requires manual approval before rolling out to production with zero downtime.
