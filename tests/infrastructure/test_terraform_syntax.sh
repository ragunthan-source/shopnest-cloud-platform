#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
echo "Testing Terraform formatting..."
terraform fmt -check -recursive "${REPO_ROOT}/terraform"
echo "✔ Terraform formatting test passed."
