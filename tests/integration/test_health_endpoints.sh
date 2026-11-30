#!/usr/bin/env bash
set -euo pipefail

BASE_URL="${1:-http://localhost:8000}"

echo "=================================================="
echo " Testing ShopNest Health & Probe Endpoints        "
echo " Target: $BASE_URL"
echo "=================================================="

# 1. Test Liveness Probe (/healthz)
echo "[1/3] Testing Liveness Endpoint /healthz..."
LIVENESS_STATUS=$(curl -s -o /dev/null -w "%{http_code}" "${BASE_URL}/healthz" || echo "000")
if [ "$LIVENESS_STATUS" -eq 200 ]; then
    echo "✔ Liveness probe returned HTTP 200 OK."
else
    echo "✖ Liveness probe returned HTTP $LIVENESS_STATUS (expected 200)."
    exit 1
fi

# 2. Test Readiness Probe (/readyz)
echo "[2/3] Testing Readiness Endpoint /readyz..."
READINESS_STATUS=$(curl -s -o /dev/null -w "%{http_code}" "${BASE_URL}/readyz" || echo "000")
if [ "$READINESS_STATUS" -eq 200 ]; then
    echo "✔ Readiness probe returned HTTP 200 OK (Database Connected)."
elif [ "$READINESS_STATUS" -eq 503 ]; then
    echo "⚠ Readiness probe returned HTTP 503 (Expected if database is not running)."
else
    echo "✖ Unexpected readiness HTTP status: $READINESS_STATUS"
fi

# 3. Test Prometheus Metrics (/metrics)
echo "[3/3] Testing Prometheus Metrics Endpoint /metrics..."
METRICS_CONTENT=$(curl -s "${BASE_URL}/metrics" || echo "")
if echo "$METRICS_CONTENT" | grep -q "shopnest_http_requests_total"; then
    echo "✔ Prometheus metric 'shopnest_http_requests_total' present in export."
else
    echo "✖ Expected Prometheus metrics missing."
    exit 1
fi

echo "Probe endpoint integration tests completed."
