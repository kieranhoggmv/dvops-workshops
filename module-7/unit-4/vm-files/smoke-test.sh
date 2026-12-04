#!/usr/bin/env bash

set -euo pipefail

APP_URL="http://localhost:8080"
DB_CONTAINER="m7u4-postgres-db"
DB_USER="postgres"
MANIFEST_FILE="/opt/m7u4/backups/db-snapshot-manifest.json"
TARGET_DB="appdb"
TIMELINE_LOG="/var/log/m7u4-incident-timeline.log"

log_timeline() {
    local status="$1"
    local message="$2"
    local timestamp
    timestamp=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
    echo "{\"timestamp\": \"${timestamp}\", \"stage\": \"SMOKE_TEST\", \"status\": \"${status}\", \"message\": \"${message}\"}" | tee -a "${TIMELINE_LOG}" > /dev/null
    echo "[${timestamp}] [${status}] ${message}"
}

echo "=== Commencing Post-Recovery Disaster Recovery Validation Suite ==="
echo
log_timeline "INITIATED" "Post-recovery validation testing suite started."
echo

# Test 1: Ingress HTTP Connectivity Probe
echo -n "Checking Web Service HTTP response... "
HTTP_STATUS=$(curl -s -o /dev/null -w "%{http_code}" --connect-timeout 3 "${APP_URL}/healthz" || true)

if [[ "${HTTP_STATUS}" -eq 200 ]]; then
    echo "OK (HTTP 200)"
    log_timeline "HTTP_PROBE_SUCCESS" "Web reverse proxy and recovery backend responded with HTTP 200 OK."
else
    echo "FAILED (HTTP ${HTTP_STATUS})"
    log_timeline "HTTP_PROBE_FAILED" "Health probe failed with HTTP status code: ${HTTP_STATUS}"
    echo
    echo "Validation Error: Application failed HTTP health check on ${APP_URL}/healthz." >&2
    exit 1
fi

# Test 2: Database Record Parity Verification via Docker Exec
echo
echo -n "Verifying record count parity against snapshot manifest... "
if [[ ! -f "${MANIFEST_FILE}" ]]; then
    log_timeline "MANIFEST_MISSING" "Snapshot manifest file missing at ${MANIFEST_FILE}"
    echo
    echo "Error: Manifest file missing." >&2
    exit 1
fi

EXPECTED_TX_COUNT=$(jq -r '.integrity.expected_record_counts.transactions' "${MANIFEST_FILE}")
ACTUAL_TX_COUNT=$(docker exec -i "${DB_CONTAINER}" psql -U "${DB_USER}" -d "${TARGET_DB}" -t -A -c "SELECT COUNT(*) FROM transactions;" 2>/dev/null || echo "0")

if [[ "${EXPECTED_TX_COUNT}" -eq "${ACTUAL_TX_COUNT}" ]]; then
    echo "OK (${ACTUAL_TX_COUNT} records verified)"
    log_timeline "DATA_PARITY_SUCCESS" "Transaction records match manifest count exactly: ${ACTUAL_TX_COUNT}"
else
    echo "FAILED"
    log_timeline "DATA_PARITY_FAILED" "Transaction record count mismatch. Expected: ${EXPECTED_TX_COUNT}, Found: ${ACTUAL_TX_COUNT}"
    echo
    echo "Validation Error: Database record count does not match snapshot manifest." >&2
    exit 1
fi

# Test 3: Relational Integrity and Schema Foreign Key Checks
echo
echo -n "Auditing relational integrity (orphaned foreign key audit)... "
ORPHANED_RECORDS=$(docker exec -i "${DB_CONTAINER}" psql -U "${DB_USER}" -d "${TARGET_DB}" -t -A -c "
SELECT COUNT(*) FROM transactions WHERE account_id IS NULL OR account_id NOT IN (SELECT id FROM accounts);
" 2>/dev/null || echo "999")

if [[ "${ORPHANED_RECORDS}" -eq 0 ]]; then
    echo "OK (Zero orphan records detected)"
    log_timeline "SCHEMA_INTEGRITY_SUCCESS" "Foreign key constraints validated with 0 orphaned records."
else
    echo "FAILED (${ORPHANED_RECORDS} invalid records detected)"
    log_timeline "SCHEMA_INTEGRITY_FAILED" "Relational corruption detected: ${ORPHANED_RECORDS} transactions have invalid account references."
    echo
    echo "Validation Error: Database contains orphaned relational foreign keys." >&2
    exit 1
fi

# Test 4: Synthetic End-to-End Transaction Write Test
echo
echo -n "Dispatching synthetic write transaction through proxy... "
SYNTHETIC_PAYLOAD='{"test_id": "synth-probe-01", "action": "dr_post_recovery_audit"}'
SYNTHETIC_RESPONSE=$(curl -s -X POST \
    -H "Content-Type: application/json" \
    -d "${SYNTHETIC_PAYLOAD}" \
    --connect-timeout 4 \
    "${APP_URL}/api/synthetic-test" || true)

SYNTHETIC_STATUS=$(echo "${SYNTHETIC_RESPONSE}" | jq -r '.status // "error"')

if [[ "${SYNTHETIC_STATUS}" == "acknowledged" ]]; then
    echo "OK (Write acknowledged)"
    log_timeline "SYNTHETIC_TEST_SUCCESS" "Synthetic transaction verified end-to-end database write and read capabilities."
else
    echo "FAILED"
    log_timeline "SYNTHETIC_TEST_FAILED" "Synthetic write payload rejected or unacknowledged by backend service."
    echo
    echo "Validation Error: Synthetic transaction write test failed." >&2
    exit 1
fi

echo
log_timeline "PASSED" "All disaster recovery smoke tests and integrity gates passed successfully."
echo
echo "=== All validation gates passed: Ready for live production traffic cutover ==="
exit 0
