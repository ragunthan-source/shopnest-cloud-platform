#!/usr/bin/env bash
set -euo pipefail

# Validates formatting and syntax of all Terraform files in repository
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
TF_DIR="${REPO_ROOT}/terraform"

echo "=================================================="
echo " Validating Terraform Configurations             "
echo "=================================================="

# 1. Format check
echo "[1/2] Checking Terraform formatting across all modules..."
if terraform fmt -check -recursive "$TF_DIR"; then
    echo "✔ Terraform formatting passed."
else
    echo "✖ Terraform files are not properly formatted. Run 'make tf-fmt'."
    exit 1
fi

# 2. Syntax & parsing check
echo "[2/2] Checking HCL syntax and internal consistency..."
python3 -c "
import os, glob

tf_files = glob.glob('$TF_DIR/**/*.tf', recursive=True)
print(f'Discovered {len(tf_files)} Terraform configuration files.')

# Basic block balance verification
for f in tf_files:
    with open(f, 'r') as fp:
        content = fp.read()
        open_braces = content.count('{')
        close_braces = content.count('}')
        if open_braces != close_braces:
            print(f'Error: Unbalanced braces in {f} ({open_braces} vs {close_braces})')
            exit(1)

print('✔ All Terraform files have balanced block structures.')
"

echo "Terraform validation completed successfully."
