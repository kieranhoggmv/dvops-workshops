#!/usr/bin/env bash
set -euo pipefail

CONTAINER_NAME="container-web-locked"
PORT="8081"
IMAGE="nginx:1.30.4"

echo "[*] Step 1: Removing old instances..."
docker rm -f "${CONTAINER_NAME}" 2>/dev/null || true

echo "[*] Step 2: Launching hardened read-only container..."
docker run -d \
  --name "${CONTAINER_NAME}" \
  -p "${PORT}:80" \
  --read-only \
  --tmpfs /var/run:rw,noexec,nosuid,size=10m \
  --tmpfs /var/cache/nginx:rw,noexec,nosuid,size=50m \
  --tmpfs /tmp:rw,noexec,nosuid,size=20m \
  "${IMAGE}"

# Allow Nginx to initialize
sleep 1

echo "[*] Step 3: Verifying Nginx service availability..."
HTTP_STATUS=$(curl -s -o /dev/null -w "%{http_code}" "http://localhost:${PORT}")
if [ "${HTTP_STATUS}" -ne 200 ]; then
  echo "[-] Nginx failed to start on read-only filesystem (HTTP ${HTTP_STATUS})" >&2
  exit 1
fi
echo "[+] Nginx is running and serving traffic (HTTP 200)."

echo "[*] Step 4: Testing immutability enforcement..."
set +e
WRITE_ATTEMPT=$(docker exec "${CONTAINER_NAME}" sh -c 'echo "patch" > /usr/share/nginx/html/userdata.html' 2>&1)
EXIT_CODE=$?
set -e

if [ ${EXIT_CODE} -ne 0 ] && [[ "${WRITE_ATTEMPT}" == *"Read-only file system"* ]]; then
  echo "[+] SUCCESS: Write attempt was blocked by host kernel."
  echo "    Kernel response: ${WRITE_ATTEMPT}"
else
  echo "[-] FAILURE: Write succeeded or failed with unexpected error: ${WRITE_ATTEMPT}" >&2
  exit 1
fi