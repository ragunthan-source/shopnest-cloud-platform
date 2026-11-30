# ShopNest – CI/CD Pipeline Architecture

## 1. Overview & Core Philosophy

The ShopNest CI/CD architecture is automated via GitHub Actions, prioritizing **least-privilege security**, **zero static credentials**, and **automated quality gates**.

```mermaid
flowchart LR
    Commit["Code Push / PR"] --> Lint["Lint & Test"]
    Lint --> Build["Build Docker"]
    Build --> Trivy["Trivy Scan"]
    Trivy --> OIDC["AWS OIDC Auth"]
    OIDC --> PushECR["ECR Push"]
    PushECR --> DevDeploy["Dev Deployment"]
    DevDeploy --> Approval{"Manual Approval Gate"}
    Approval --> ProdDeploy["Prod Deployment"]
    ProdDeploy --> Verification["Smoke Test & Rollout Check"]
```

## 2. 12-Stage Delivery Pipeline

| Step | Stage Name | Implementation | Quality Gate |
| :--- | :--- | :--- | :--- |
| **1** | Checkout | `actions/checkout@v4` | Source integrity |
| **2** | Dependency Setup | `setup-python@v5`, `setup-node@v4` | Lockfile validation (`npm ci`) |
| **3** | Linting | `flake8`, `terraform fmt -check` | Syntax and PEP-8 conformance |
| **4** | Application Tests | `python -m unittest`, `npm test` | 100% unit test pass rate |
| **5** | Container Build | Multi-stage Docker builds | Layer caching & compilation |
| **6** | Vulnerability Scan | Aquasec Trivy | Scans OS and language dependencies |
| **7** | AWS OIDC Auth | `aws-actions/configure-aws-credentials` | Ephemeral JWT token authentication |
| **8** | ECR Push | Amazon ECR Docker login & push | Tagging (`dev-sha`, `prod-sha`) |
| **9** | Dev Deployment | `kustomize edit set image`, `kubectl apply` | Automated rollout to `shopnest-dev` |
| **10**| Manual Approval | GitHub Environment Protection Rules | Production reviewer sign-off required |
| **11**| Prod Deployment | Kustomize prod overlay apply | RollingUpdate deployment |
| **12**| Verification | Smoke curl & `kubectl rollout status` | Automatic rollback if probes fail |

## 3. GitHub OIDC Authentication (No Static Keys)

Traditional CI/CD pipelines store long-lived `AWS_ACCESS_KEY_ID` and `AWS_SECRET_ACCESS_KEY` secrets in GitHub, which risk exposure and credential leakage. ShopNest eliminates static keys:

1. The GitHub runner requests an OIDC JSON Web Token (JWT) signed by GitHub.
2. The runner invokes `sts:AssumeRoleWithWebIdentity`, passing the token.
3. AWS IAM validates the token signature against GitHub's public keys.
4. AWS validates trust conditions (e.g., `repo:shopnest-org/shopnest-cloud-platform:ref:refs/heads/main`).
5. AWS STS returns temporary credentials valid for 1 hour.

## 4. Production Approval Gate

Production deployments utilize GitHub Environment Protection:
- Environment: `production`
- Required Reviewers: Designated DevOps/Platform leads.
- Branch Protection: Commits to `main` require a clean pull request and status check approval.
