#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
echo "Testing Kubernetes YAML syntax..."
python3 -c "
import glob, yaml
for f in glob.glob('${REPO_ROOT}/kubernetes/**/*.yaml', recursive=True):
    with open(f) as fp:
        list(yaml.safe_load_all(fp))
print('✔ All manifests parsed successfully.')
"
