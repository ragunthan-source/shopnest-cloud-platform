# ShopNest – Testing Strategy & Quality Assurance

## 1. Testing Pyramid

```text
               / \
              /   \     Chaos / Failure Testing (5 Scenarios)
             /     \
            /-------\   Integration Tests (FastAPI + SQLite, Probes)
           /         \
          /-----------\ Container & Trivy Vulnerability Scans
         /             \
        /---------------\ Static Linting & Terraform Validate / fmt
       /                 \
      /-------------------\ Application Unit Tests (FastAPI, React)
```

## 2. Testing Levels & Tooling

| Testing Level | Scope | Tooling | Execution Trigger |
| :--- | :--- | :--- | :--- |
| **Unit Testing** | Backend route logic & schemas | Python `unittest` | Every commit & PR |
| **Linting & Formatting** | Code style & PEP-8 | `flake8`, `terraform fmt` | Pre-commit & CI |
| **IaC Validation** | Terraform syntax & configuration | `terraform validate` | PR validation |
| **Manifest Auditing** | Kubernetes schema validity | `kustomize build` & dry-run | PR validation |
| **Container Scanning** | OS and library CVEs | Aquasec Trivy | CI build step |
| **Failure Testing** | Chaos & disaster recovery | Test plans in `failure-testing.md` | Staging verification |
