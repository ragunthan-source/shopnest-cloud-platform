SHELL := /bin/bash
.DEFAULT_GOAL := help

PROJECT_NAME := shopnest-cloud-platform
BACKEND_DIR := application/backend
FRONTEND_DIR := application/frontend
TERRAFORM_DIR := terraform
K8S_DIR := kubernetes

.PHONY: help
help: ## Show this help message
	@echo "ShopNest Cloud Platform - Development & Engineering Automation"
	@echo "Usage: make [target]"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-24s\033[0m %s\n", $$1, $$2}'

.PHONY: local-up
local-up: ## Start local application stack with Docker Compose
	docker compose -f docker/docker-compose.yml up --build -d
	@echo "Stack started: Frontend http://localhost:3000, Backend http://localhost:8000/docs"

.PHONY: local-down
local-down: ## Stop local Docker Compose stack
	docker compose -f docker/docker-compose.yml down -v

.PHONY: local-logs
local-logs: ## View logs of running local containers
	docker compose -f docker/docker-compose.yml logs -f

.PHONY: test-app
test-app: ## Run backend unit and integration tests
	@echo "Running backend test suite..."
	cd $(BACKEND_DIR) && python3 -m unittest discover -s tests -p "test_*.py"

.PHONY: test-security
test-security: ## Run local secret and container security checks
	@echo "Scanning repository for potential secret leaks..."
	@bash scripts/validation/validate-all.sh --security-only

.PHONY: tf-fmt-check
tf-fmt-check: ## Check Terraform formatting across all modules
	terraform fmt -check -recursive $(TERRAFORM_DIR)

.PHONY: tf-fmt
tf-fmt: ## Format all Terraform files
	terraform fmt -recursive $(TERRAFORM_DIR)

.PHONY: tf-validate
tf-validate: ## Validate Terraform syntax and internal consistency
	@bash scripts/validation/validate-terraform.sh

.PHONY: k8s-validate
k8s-validate: ## Validate Kubernetes manifests with Kustomize
	@bash scripts/validation/validate-k8s.sh

.PHONY: lint-all
lint-all: tf-fmt-check ## Run all linting checks
	@echo "Linting complete."

.PHONY: validate
validate: tf-validate k8s-validate test-app ## Run complete local validation suite
	@echo "All local validation checks passed successfully!"
