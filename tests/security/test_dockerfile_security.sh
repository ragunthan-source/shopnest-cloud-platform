#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

echo "Auditing Dockerfiles for container security best practices..."

DOCKERFILES=(
    "${REPO_ROOT}/application/backend/Dockerfile"
    "${REPO_ROOT}/application/frontend/Dockerfile"
)

ERRORS=0

for df in "${DOCKERFILES[@]}"; do
    if [ ! -f "$df" ]; then
        echo "✖ Missing Dockerfile: $df"
        ERRORS=$((ERRORS+1))
        continue
    fi

    # Check for unprivileged USER or unprivileged image
    if grep -q "USER" "$df" || grep -q "nginx-unprivileged" "$df"; then
        echo "✔ $df: Unprivileged user execution verified."
    else
        echo "✖ $df: Fails non-root check (no USER directive found)."
        ERRORS=$((ERRORS+1))
    fi

    # Check for HEALTHCHECK
    if grep -q "HEALTHCHECK" "$df"; then
        echo "✔ $df: Container health check directive present."
    else
        echo "✖ $df: Missing HEALTHCHECK instruction."
        ERRORS=$((ERRORS+1))
    fi
done

if [ $ERRORS -gt 0 ]; then
    echo "Dockerfile security audit failed."
    exit 1
fi
echo "✔ All Dockerfiles conform to container security hardening guidelines."
