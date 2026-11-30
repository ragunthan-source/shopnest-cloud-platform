# ShopNest Security Policy

## 1. Security Architecture Principles

ShopNest adheres to defense-in-depth principles across all architectural tiers:

- **Identity & Access Management**: AWS IAM least-privilege policies, no long-lived static credentials, GitHub Actions OIDC integration, and Kubernetes IAM Roles for Service Accounts (IRSA / EKS Pod Identity).
- **Data Protection**: Encryption at rest using AWS KMS managed keys for EBS volumes, S3 buckets, and RDS PostgreSQL instances; TLS 1.3 in transit via AWS ALB Ingress.
- **Network Isolation**: Multi-AZ VPC architecture with strict subnet segmentation (public, private application, private database), security groups with minimal ingress rules, and Kubernetes NetworkPolicies enforcing default-deny egress/ingress boundaries.
- **Container Hygiene**: Unprivileged container execution (`USER 10001`), read-only root filesystems where applicable, multi-stage minimal container builds, and Trivy static image vulnerability scanning in CI.

## 2. Reporting Vulnerabilities

If you identify a security vulnerability within this repository's architectural configurations, templates, or application code:

1. Do **not** open a public GitHub issue.
2. Draft an advisory detailing:
   - Component affected (Terraform module, Kubernetes manifest, API endpoint)
   - Threat model and reproduction steps
   - Potential impact on confidentiality, integrity, or availability
3. Send your findings to `security-advisory@shopnest.local` (internal portfolio contact).
4. The team will review and address valid findings within 72 hours.

## 3. Secret Management Standard

- Real API tokens, AWS access keys, database passwords, or private certificates must **never** be committed to version control.
- In production, database credentials are created within AWS Secrets Manager and retrieved dynamically at runtime or injected via the AWS Secrets Store CSI Driver.
- Local development leverages sample `.env.example` templates with mock credentials only.
