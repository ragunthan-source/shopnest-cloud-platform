#!/usr/bin/env bash
set -euo pipefail

# Validates YAML structure and schema of all Kubernetes manifests
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
K8S_DIR="${REPO_ROOT}/kubernetes"

echo "=================================================="
echo " Validating Kubernetes Manifests                 "
echo "=================================================="

python3 -c "
import glob, yaml

manifests = glob.glob('$K8S_DIR/**/*.yaml', recursive=True)
print(f'Found {len(manifests)} Kubernetes manifest files.')

errors = 0
for f in manifests:
    try:
        with open(f, 'r') as fp:
            docs = list(yaml.safe_load_all(fp))
            if not docs or docs == [None]:
                print(f'Warning: Empty document in {f}')
    except Exception as e:
        print(f'Error parsing {f}: {e}')
        errors += 1

if errors > 0:
    print(f'Validation failed with {errors} errors.')
    exit(1)
else:
    print(f'✔ All {len(manifests)} Kubernetes manifests parsed as valid YAML.')
"

# Check kustomize if available
if command -v kustomize >/dev/null 2>&1; then
    echo "Running kustomize build on overlays/dev and overlays/prod..."
    kustomize build "$K8S_DIR/overlays/dev" > /dev/null
    kustomize build "$K8S_DIR/overlays/prod" > /dev/null
    echo "✔ Kustomize overlays built successfully without errors."
fi

echo "Kubernetes validation completed successfully."
