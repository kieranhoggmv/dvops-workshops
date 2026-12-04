#!/usr/bin/env bash

set -euo pipefail

SNAPSHOT_FILE=""
MANIFEST_FILE="/opt/m7u4/backups/db-snapshot-manifest.json"
CONTAINER_NAME="m7u4-postgres-db"
TARGET_DB="appdb"
DB_USER="postgres"
TIMELINE_LOG="/var/log/m7u4-incident-timeline.log"

log_timeline() {
    local status="$1"
    local message="$2"
    local timestamp
    timestamp=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
    echo "{\"timestamp\": \"${timestamp}\", \"stage\": \"RESTORE_DB\", \"status\": \"${status}\", \"message\": \"${message}\"}" | tee -a "${TIMELINE_LOG}" > /dev/null
    echo "[${timestamp}] [${status}] ${message}"
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --snapshot)
            SNAPSHOT_FILE="$2"
            shift 2
            ;;
        *)
            echo "Usage: $0 --snapshot <path-to-sql-snapshot>"
            exit 1
            ;;
    esac
done

if [[ -z "${SNAPSHOT_FILE}" ]]; then
    echo "Error: Missing required parameter: --snapshot"
    exit 1
fi

log_timeline "INITIATED" "Restoration started against container: ${CONTAINER_NAME}"

# Guardrail: Check execution environment
TARGET_ENV="${TARGET_ENVIRONMENT:-unknown}"
if [[ "${TARGET_ENV}" != "disaster-recovery" ]]; then
    log_timeline "ABORTED" "Safety guardrail prevented execution: TARGET_ENVIRONMENT not set to 'disaster-recovery'."
    echo "Error: TARGET_ENVIRONMENT must be set to 'disaster-recovery'." >&2
    exit 1
fi

# Checksum validation
EXPECTED_CHECKSUM=$(jq -r '.integrity.sha256_checksum' "${MANIFEST_FILE}")
ACTUAL_CHECKSUM=$(sha256sum "${SNAPSHOT_FILE}" | awk '{print $1}')

if [[ "${EXPECTED_CHECKSUM}" != "${ACTUAL_CHECKSUM}" ]]; then
    log_timeline "CHECKSUM_FAILED" "Snapshot corrupted. Checksums do not match."
    echo "Critical Error: Snapshot checksum mismatch." >&2
    exit 1
fi
log_timeline "CHECKSUM_VERIFIED" "Cryptographic SHA-256 signature verified."

# Drop and recreate database inside PostgreSQL container
log_timeline "DB_RECREATING" "Recreating database ${TARGET_DB} inside container."
docker exec -i "${CONTAINER_NAME}" psql -U "${DB_USER}" \
  -c "SELECT pg_terminate_backend(pid)
      FROM pg_stat_activity
      WHERE datname = '${TARGET_DB}'
      AND pid <> pg_backend_pid();" \
  -c "DROP DATABASE IF EXISTS ${TARGET_DB};" \
  -c "CREATE DATABASE ${TARGET_DB} OWNER ${DB_USER};" \
  > /dev/null

# Stream snapshot file into container
log_timeline "IMPORTING_DATA" "Streaming SQL snapshot into container database."
docker exec -i "${CONTAINER_NAME}" psql -U "${DB_USER}" -d "${TARGET_DB}" < "${SNAPSHOT_FILE}" > /dev/null

log_timeline "COMPLETED" "Database successfully restored inside container."
echo "Container database restoration completed successfully."
exit 0
