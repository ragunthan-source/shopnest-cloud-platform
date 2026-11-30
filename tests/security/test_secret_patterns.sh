#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

echo "Scanning repository for potential high-risk secret leaks..."

LEAK_FOUND=0

# Check for AWS Access Key patterns (AKIA...)
if grep -rEI "(A3T[A-Z0-9]|AKIA|AGPA|AIDA|AROA|AIPA|ANPA|ANVA|ASIA)[A-Z0-9]{16}" \
    --exclude-dir={.git,node_modules,__pycache__} \
    --exclude={"*.sh","*.md"} \
    "${REPO_ROOT}"; then
    echo "✖ Potential AWS Access Key identified!"
    LEAK_FOUND=1
fi

# Check for Unencrypted Private Keys
if grep -rEI "BEGIN (RSA|OPENSSH|DSA|EC) PRIVATE KEY" \
    --exclude-dir={.git,node_modules} \
    "${REPO_ROOT}"; then
    echo "✖ Private Key file identified!"
    LEAK_FOUND=1
fi

if [ $LEAK_FOUND -eq 0 ]; then
    echo "✔ No private keys or AWS access key signatures detected."
else
    echo "✖ Secret pattern audit failed."
    exit 1
fi
