# ShopNest – Architecture Decision Records (ADRs)

## ADR-001: Selection of FastAPI (Python) and React
- **Status**: Accepted
- **Context**: The platform needs a high-performance, asynchronous REST backend and a modern responsive frontend.
- **Decision**: Choose FastAPI for the backend due to native async support, automatic OpenAPI/Swagger documentation, and Pydantic validation. Choose React for the single-page application frontend.
- **Consequences**: Fast developer iteration; lightweight Docker containers; clear separation of concerns.

## ADR-002: Amazon EKS over Amazon ECS
- **Status**: Accepted
- **Context**: Need a robust container orchestration engine for multi-environment deployments.
- **Decision**: Choose Amazon EKS (Kubernetes 1.31) over Amazon ECS.
- **Decision Rationale**: Kubernetes offers cloud-agnostic primitives (Deployments, Ingress, HPA, NetworkPolicies) and rich ecosystem tools (Kustomize, Prometheus Operator).
- **Consequences**: Higher initial configuration overhead, but demonstrates enterprise DevOps knowledge and portable container architecture.

## ADR-003: Native S3 Lockfiles vs DynamoDB for State Locking
- **Status**: Accepted
- **Context**: Prior to Terraform 1.10, state locking on S3 required an Amazon DynamoDB table.
- **Decision**: Use Terraform 1.10+ native S3 lockfiles (`use_lockfile = true`) for remote state locking.
- **Consequences**: Eliminates DynamoDB billing and IAM configuration complexity while guaranteeing concurrent lock safety.

## ADR-004: GitHub OIDC vs Static IAM User Keys
- **Status**: Accepted
- **Context**: GitHub Actions needs AWS deployment permissions.
- **Decision**: Use OpenID Connect (OIDC) identity federation.
- **Consequences**: Eliminates long-lived static credentials, preventing credential exfiltration vulnerabilities.

## ADR-005: Kustomize over Helm for Environment Overlays
- **Status**: Accepted
- **Context**: Application manifests differ between `dev` and `prod` in replicas, resources, and image tags.
- **Decision**: Use native Kustomize overlays.
- **Consequences**: Keeps Kubernetes manifests declarative and template-free without requiring a package manager.
