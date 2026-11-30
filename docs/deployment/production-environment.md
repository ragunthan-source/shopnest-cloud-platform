# ShopNest – Production Environment Specification

## Overview & Resilience Focus
The production (`prod`) environment prioritizes high availability, strict zero-trust security boundaries, automated failover, and comprehensive compliance auditing.

## Technical Specifications
- **AWS Region**: `us-east-1`
- **VPC CIDR**: `10.100.0.0/16`
- **NAT Gateways**: 3 dedicated NAT Gateways (one per Availability Zone to eliminate cross-AZ failure dependencies).
- **Amazon EKS**:
  - Version: 1.31
  - Node Group: 3x `m5.large` instances (General Purpose, 2 vCPU, 8GB RAM).
  - Autoscaling: min 2, desired 3, max 6.
  - Sizing Rationale: Dedicated vCPU and memory headroom; spread across all 3 AZs.
  - Pod Topology: Enforces `topologySpreadConstraints` across `topology.kubernetes.io/zone`.
- **Amazon RDS PostgreSQL**:
  - Engine: PostgreSQL 16.3
  - Instance Class: `db.t4g.small` (AWS Graviton2).
  - Storage: 50 GiB GP3, autoscaling enabled up to 300 GiB.
  - Multi-AZ: Enabled (Synchronous standby instance in secondary AZ).
  - Backup Retention: 30 days (Point-in-Time Recovery enabled).
  - Deletion Protection: Enabled.
- **Amazon ECR**:
  - Image Tag Mutability: `IMMUTABLE` (prevents tag overwrites; enforces cryptographic auditability).
  - Lifecycle: Retains last 50 images.
- **Delivery Pipeline**:
  - Manual approval gate required via GitHub Environment Protection rules before rolling out changes.
