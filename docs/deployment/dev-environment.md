# ShopNest – Development Environment Specification

## Overview & Optimization Focus
The development (`dev`) environment is engineered for rapid developer testing while minimizing monthly AWS cloud costs.

## Technical Specifications
- **AWS Region**: `us-east-1`
- **VPC CIDR**: `10.0.0.0/16`
- **NAT Gateways**: 1 shared NAT Gateway (saves ~$65/month compared to Multi-AZ NAT GWs).
- **Amazon EKS**:
  - Version: 1.31
  - Node Group: 2x `t3.medium` instances (Burstable, 2 vCPU, 4GB RAM).
  - Autoscaling: min 1, desired 2, max 3.
  - Sizing Rationale: Provides adequate memory for core add-ons and dev workloads without idle waste.
- **Amazon RDS PostgreSQL**:
  - Engine: PostgreSQL 16.3
  - Instance Class: `db.t4g.micro` (AWS Graviton2).
  - Storage: 20 GiB GP3.
  - Multi-AZ: Disabled (Single-AZ).
  - Backup Retention: 7 days.
  - Deletion Protection: Disabled (allows clean teardown).
- **Amazon ECR**:
  - Image Tag Mutability: `MUTABLE` (permits `dev-latest` overwrites during active development).
  - Lifecycle: Retains last 15 images.
- **Estimated Monthly Cost**: ~$120 - $140 / month (primarily EKS control plane $73/mo + 1 NAT GW $32/mo + EC2 instances).
