# ShopNest Cloud Platform – Architecture Overview

## 1. Executive Summary

ShopNest is a cloud-native, self-healing e-commerce platform designed for multi-tier microservices on Amazon Web Services (AWS). It provides a secure, observable, highly available infrastructure orchestrated with Terraform, Kubernetes (EKS), Docker, and GitHub Actions.

## 2. High-Level Architecture Diagram

```mermaid
flowchart TD
    Client["Clients & Web Browsers"] -->|HTTPS :443| ALB["AWS Application Load Balancer"]
    
    subgraph EKS["Amazon EKS Cluster (Private Subnets)"]
        ALB -->|/api/*| Backend["FastAPI Backend Pods (Port 8000)"]
        ALB -->|/*| Frontend["React Frontend Pods (Port 8080)"]
        Backend -.->|Internal API| Frontend
        HPA["Horizontal Pod Autoscaler"] -->|Autoscale| Backend
    end

    subgraph Data["Data Tier (Isolated Subnets)"]
        Backend -->|SQL :5432| RDS["Amazon RDS PostgreSQL (Multi-AZ)"]
    end

    subgraph Monitoring["Observability Tier"]
        Prometheus["Prometheus Server"] -->|Scrape /metrics| Backend
        Grafana["Grafana Dashboards"] -->|Query| Prometheus
        CloudWatch["CloudWatch Alarms & Logs"] -->|Notify| SNS["Amazon SNS Topic"]
    end
```

## 3. Core Architectural Pillars

### High Availability & Redundancy
- **Multi-AZ Distribution**: Infrastructure spans 3 Availability Zones (`us-east-1a`, `us-east-1b`, `us-east-1c`).
- **Kubernetes Pod Anti-Affinity & Topology Spread**: Pods are scheduled across multiple AZs to guarantee zero downtime during single-zone events.
- **RDS Multi-AZ**: Synchronous physical replication to a standby instance in an alternate AZ with automated failover in under 60 seconds.

### Self-Healing & Resilience
- **Proactive Probing**: Three-tiered health checking (Startup Probe, Liveness Probe, Readiness Probe). Unhealthy pods are automatically replaced by Kubelet without operator intervention.
- **Dynamic Autoscaling**: HorizontalPodAutoscaler dynamically expands and contracts application replicas based on real-time CPU and Memory utilization thresholds.
- **Zero-Downtime Deployments**: Kubernetes RollingUpdate strategy ensures `maxUnavailable: 0`, serving existing traffic until new pods pass health checks.

### Zero-Trust Cloud Security
- **Subnet Isolation**: Database instances reside in dedicated subnets with no route to the Internet Gateway or NAT Gateways.
- **No Static Credentials**: GitHub Actions uses OIDC identity federation with AWS STS (`AssumeRoleWithWebIdentity`).
- **Least-Privilege RBAC**: Kubernetes ServiceAccounts map to AWS IAM roles using IAM Roles for Service Accounts (IRSA).
