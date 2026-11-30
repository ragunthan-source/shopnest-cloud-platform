# ShopNest – Engineering Progress Journal

Use this journal to log your hands-on execution notes, commands run, output observations, and debugging insights as you progress through each phase of the project.

---

### [Template Entry]
- **Date**: YYYY-MM-DD
- **Phase**: [e.g., Phase 3: Terraform Infrastructure Modules]
- **Activity**: [e.g., Initializing Terraform dev environment]
- **Commands Executed**:
  ```bash
  cd terraform/environments/dev
  terraform init
  terraform plan
  ```
- **Observations / Output**:
  - [Note any resources planned, warnings, or behavior]
- **Blockers / Debugging Notes**:
  - [Document issues encountered and how you solved them]
- **Next Steps**:
  - [Next actionable item]

---

### Phase 1: Planning & Setup
- **Status**: Completed in repository design.
- **Notes**: Completed functional requirements, network CIDR allocations, and architectural topology specifications.

### Phase 2: Local Application & Docker Testing
- **Status**: Ready for local verification.
- **Commands to Try**:
  ```bash
  make local-up
  curl http://localhost:8000/healthz
  curl http://localhost:8000/api/v1/products
  ```
