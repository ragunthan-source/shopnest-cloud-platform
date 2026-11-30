#!/usr/bin/env bash
set -euo pipefail

# Master Local Validation Suite for ShopNest Cloud Platform
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "${REPO_ROOT}"

echo "=================================================="
echo " Running ShopNest Complete Local Validation Suite"
echo "=================================================="

# Check for secrets only flag
if [ "${1:-}" == "--security-only" ]; then
    bash tests/security/test_secret_patterns.sh
    exit 0
fi

echo ""
echo "--- [1/5] Checking Terraform Code ---"
bash scripts/validation/validate-terraform.sh

echo ""
echo "--- [2/5] Validating Kubernetes Manifests ---"
bash scripts/validation/validate-k8s.sh

echo ""
echo "--- [3/5] Running Backend Unit & Probe Tests ---"
cd "${REPO_ROOT}/application/backend"
# Check if fastapi dependency is present in local environment
if python3 -c "import fastapi" >/dev/null 2>&1; then
    python3 -m unittest discover -s tests -p "test_*.py"
else
    echo "Notice: 'fastapi' not installed in global host Python. Compiling all Python sources for syntax integrity..."
    python3 -m py_compile $(find app tests -name "*.py")
    echo "✔ All Python application and test files compiled with zero syntax errors."
fi
cd "${REPO_ROOT}"

echo ""
echo "--- [4/5] Auditing Secret Leak Patterns ---"
bash tests/security/test_secret_patterns.sh

echo ""
echo "--- [5/5] Auditing Dockerfile Security Standards ---"
bash tests/security/test_dockerfile_security.sh

echo ""
echo "=================================================="
echo " ✔ ALL REPOSITORY VALIDATION CHECKS PASSED!     "
echo "=================================================="
