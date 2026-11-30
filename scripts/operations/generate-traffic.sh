#!/usr/bin/env bash
set -euo pipefail

# ShopNest Traffic Simulation & Load Generator
# Simulates bursty client traffic to test HPA autoscaling and Prometheus metrics

TARGET_URL="${1:-http://localhost:8000}"
CONCURRENCY="${2:-20}"
TOTAL_REQUESTS="${3:-2000}"

echo "=================================================="
echo " ShopNest Traffic & Load Simulator                "
echo " Target URL:    $TARGET_URL"
echo " Concurrency:   $CONCURRENCY concurrent workers"
echo " Total Queries: $TOTAL_REQUESTS"
echo "=================================================="

# Check if Apache Bench or Python is available
if command -v ab >/dev/null 2>&1; then
    echo "Running load test using Apache Bench..."
    ab -n "$TOTAL_REQUESTS" -c "$CONCURRENCY" "${TARGET_URL}/api/v1/products"
else
    echo "Apache Bench not found. Running Python multi-threaded traffic simulator..."
    python3 -c "
import urllib.request
import concurrent.futures
import time

url = '${TARGET_URL}/api/v1/products'
total = ${TOTAL_REQUESTS}
concurrency = ${CONCURRENCY}

def fetch(i):
    try:
        start = time.time()
        with urllib.request.urlopen(url, timeout=5) as resp:
            status = resp.status
        return status, time.time() - start
    except Exception as e:
        return 'ERROR', 0

print(f'Sending {total} requests with {concurrency} threads...')
start_time = time.time()
with concurrent.futures.ThreadPoolExecutor(max_workers=concurrency) as executor:
    results = list(executor.map(fetch, range(total)))

duration = time.time() - start_time
successes = sum(1 for status, _ in results if status == 200)
print(f'Finished in {duration:.2f}s | Success (200 OK): {successes}/{total} | Throughput: {total/duration:.2f} req/s')
"
fi

echo "Traffic simulation completed."
