#!/usr/bin/env bash

set -euo pipefail

BOLD_GREEN="\033[1;32m"
BOLD_RED="\033[1;31m"
RESET="\033[0m"

echo "==========================="
echo " Checking Prometheus setup "
echo "==========================="

# Test 1: Verify node_exporter local service status
echo -n "[TEST 1] Checking node_exporter systemd service... "
if systemctl is-active --quiet prometheus-node-exporter; then
    echo -e "${BOLD_GREEN}PASS${RESET}"
else
    echo -e "${BOLD_RED}FAIL${RESET} (node_exporter service is not running)"
    exit 1
fi

# Test 2: Test local exporter HTTP metrics endpoint
echo -n "[TEST 2] Testing HTTP connectivity to http://127.0.0.1:9100/metrics... "
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" http://127.0.0.1:9100/metrics || true)
if [ "$HTTP_CODE" -eq 200 ]; then
    echo -e "${BOLD_GREEN}PASS${RESET} (HTTP 200 OK)"
else
    echo -e "${BOLD_RED}FAIL${RESET} (HTTP status code: $HTTP_CODE)"
    exit 1
fi

# Test 3: Validate Prometheus configuration file syntax using promtool
echo -n "[TEST 3] Validating /etc/prometheus/prometheus.yml using promtool... "
if promtool check config /etc/prometheus/prometheus.yml > /dev/null 2>&1; then
    echo -e "${BOLD_GREEN}PASS${RESET}"
else
    echo -e "${BOLD_RED}FAIL${RESET} (Syntax errors found in configuration file)"
    exit 1
fi

# Test 4: Query Prometheus API for target health status
echo -n "[TEST 4] Verifying node_exporter target health status in Prometheus... "
# Wait briefly to allow scrape loop execution post-reload
sleep 6

TARGET_HEALTH=$(curl -s http://localhost:9090/api/v1/targets | jq -r '.data.activeTargets[] | select(.discoveredLabels.job=="node_exporter") | .health' || true)

if [ "$TARGET_HEALTH" == "up" ]; then
    echo -e "${BOLD_GREEN}PASS${RESET} (Target status: UP)"
else
    echo -e "${BOLD_RED}FAIL${RESET} (Target status: ${TARGET_HEALTH:-UNKNOWN})"
    echo "         Hint: Ensure target endpoint in prometheus.yml is set to 127.0.0.1:9100 or localhost:9100."
    exit 1
fi

# Test 5: Verify time-series data ingestion via PromQL API query
echo -n "[TEST 5] Confirming time-series metric ingestion (node_cpu_seconds_total)... "
QUERY_RESULT=$(curl -G -s 'http://localhost:9090/api/v1/query' --data-urlencode 'query=node_cpu_seconds_total' | jq -r '.data.result | length' || true)

if [ -n "$QUERY_RESULT" ] && [ "$QUERY_RESULT" -gt 0 ]; then
    echo -e "${BOLD_GREEN}PASS${RESET} ($QUERY_RESULT time-series streams returning metrics)"
else
    echo -e "${BOLD_RED}FAIL${RESET} (No metric time-series data found for node_cpu_seconds_total)"
    exit 1
fi

echo "========"
echo -e " ${BOLD_GREEN}SUCCESS!${RESET} "
echo "========"
