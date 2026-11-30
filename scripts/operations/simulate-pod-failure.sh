#!/usr/bin/env bash
set -euo pipefail

# Simulates unexpected pod crash/termination to verify Kubernetes self-healing
NAMESPACE="${1:-shopnest-dev}"
COMPONENT="${2:-backend}"

echo "=================================================="
echo " Simulating Pod Failure on [$NAMESPACE] ($COMPONENT)"
echo "=================================================="

# Check if kubectl is configured
if ! command -v kubectl >/dev/null 2>&1; then
    echo "Notice: kubectl is not installed or configured in this environment."
    echo "Command that would be executed in cluster:"
    echo "  kubectl delete pod -l app.kubernetes.io/component=$COMPONENT -n $NAMESPACE --now"
    exit 0
fi

# Find running pod
POD_NAME=$(kubectl get pods -n "$NAMESPACE" -l "app.kubernetes.io/component=$COMPONENT" -o jsonpath='{.items[0].metadata.name}' 2>/dev/null || true)

if [ -z "$POD_NAME" ]; then
    echo "No matching pod found in namespace $NAMESPACE for component $COMPONENT."
    exit 1
fi

echo "Terminating pod: $POD_NAME..."
kubectl delete pod "$POD_NAME" -n "$NAMESPACE" --now

echo "Monitoring recreation of replacement pod..."
kubectl get pods -n "$NAMESPACE" -l "app.kubernetes.io/component=$COMPONENT" -w
