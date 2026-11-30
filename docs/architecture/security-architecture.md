# ShopNest – Security Architecture & Threat Model

## 1. Defense-in-Depth Model

ShopNest implements defense-in-depth across the following layers:

```text
+-------------------------------------------------------+
| Edge Tier: AWS WAF, ACM SSL/TLS 1.3, Rate Limiting   |
+-------------------------------------------------------+
| Network Tier: VPC Subnet Segmentation, SG Chaining    |
+-------------------------------------------------------+
| Compute Tier: Kubernetes RBAC, IRSA, NetworkPolicies  |
+-------------------------------------------------------+
| Container Tier: Non-root Execution, Trivy CVE Scans   |
+-------------------------------------------------------+
| Data Tier: KMS Customer-Managed Keys, Secrets Manager |
+-------------------------------------------------------+
```

## 2. Secrets Management & Credential Hygiene

- **No Hardcoded Secrets**: Secrets and passwords are excluded from git via `.gitignore`.
- **AWS Secrets Manager**: Database master credentials and API keys are stored encrypted at rest with customer-managed KMS keys.
- **Runtime Injection**: In production Kubernetes, secrets are mounted via the AWS Secrets Store CSI Driver or injected securely through Kubernetes Secrets.

## 3. Kubernetes Isolation & Hardening

- **Unprivileged Containers**:
  - Backend runs as UID `10001` (`appuser`).
  - Frontend runs as UID `101` (`nginx`).
  - `allowPrivilegeEscalation: false` enforced.
  - All default Linux capabilities dropped (`drop: ["ALL"]`).
- **NetworkPolicies**:
  - `default-deny-all` blocks all unauthorized pod-to-pod and egress traffic.
  - Egress strictly whitelisted to RDS (port 5432) and CoreDNS (port 53).

## 4. Vulnerability Scanning & Supply Chain

- **Container Images**: Built on minimal distroless/slim base images (`python:3.11-slim-bookworm` and `nginx-unprivileged:alpine`).
- **Trivy Scanner**: Every build in CI is scanned for OS vulnerabilities and CVEs before pushing to Amazon ECR.
- **Immutable Tags**: Production ECR tags are immutable (`IMMUTABLE`), preventing malicious or accidental image overwrites.
