# Contributing to ShopNest Cloud Platform

Thank you for your interest in contributing to the ShopNest cloud engineering repository. This project is structured as a professional DevOps capstone demonstrating cloud-native engineering standards.

## 1. Branching & Workflow Model

We follow GitHub Flow with environment promotion branches:

- `main`: Protected production-ready branch. Deploys to the production EKS cluster only after manual peer approval.
- `develop`: Development integration branch. Triggers automated deployment to the dev EKS environment upon pull request merge.
- `feature/<ticket-description>`: Topic branches for new capabilities, Terraform modules, or application routes.
- `fix/<defect-description>`: Bug fixes and security patches.

## 2. Commit Message Convention

Commits should follow Conventional Commits formatting:

```text
<type>(<scope>): <subject>

<body>
```

Examples:
- `feat(terraform/rds): add multi-az toggle and kms storage encryption`
- `fix(k8s/backend): correct liveness probe initialDelaySeconds`
- `ci(github-actions): integrate trivy vulnerability scanner step`
- `docs(runbooks): add rds point-in-time recovery runbook`

## 3. Pull Request Guidelines

Before submitting a pull request:

1. **Format & Lint**:
   - Python code must conform to `ruff` / `flake8` standards.
   - Terraform code must pass `terraform fmt -check` and `terraform validate`.
   - Kubernetes manifests must pass `kustomize build` checks.
2. **Local Tests**:
   - Run `make test` to execute application and configuration validation tests.
3. **No Secrets**:
   - Ensure no credentials, tokens, or private ARNs exist in your diff.
4. **Documentation**:
   - Update architecture documents, runbooks, or changelog if behavior changes.
