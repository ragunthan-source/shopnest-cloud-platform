# ShopNest – Engineering Requirements Specification

## 1. Functional Requirements

- **Catalog Browsing**: Users must be able to view, search, and filter e-commerce catalog items by category and name.
- **Product Details**: Users must be able to view stock quantities, descriptions, and pricing.
- **Shopping Cart**: Users must be able to add products, modify quantities, remove items, and see real-time subtotal/tax calculations.
- **Transactional Checkout**: System must execute atomic transactions to check stock, decrement inventory, and record customer orders.
- **Health Probing**: System must expose distinct `/healthz` (liveness) and `/readyz` (readiness) endpoints for Kubernetes orchestrator checks.

## 2. Non-Functional Requirements

- **Availability**: 99.9% uptime target in production through Multi-AZ infrastructure across 3 Availability Zones.
- **Scalability**: Backend and frontend pods must autoscale horizontally (HPA) within 60 seconds of traffic spikes.
- **Security**: Zero static AWS credentials in CI/CD; unprivileged container execution; strict NetworkPolicies; encrypted data at rest (KMS) and in transit (TLS 1.3).
- **Observability**: Prometheus metrics export, structured JSON logging, and automated alerting on critical thresholds.
- **Recoverability**: Target Recovery Point Objective (RPO) <= 5 minutes; Target Recovery Time Objective (RTO) <= 15 minutes.
