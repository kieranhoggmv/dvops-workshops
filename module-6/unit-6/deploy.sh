#!/usr/bin/env bash

set -euo pipefail

APP_NAME="checkout-service"
REGISTRY="localhost:5000"
IMAGE_TAG="v1.0.0"
CONTAINER_PORT=8000
HOST_PORT=80

echo "=== Starting deployment for ${APP_NAME} ==="
echo

echo "Pulling immutable image: ${REGISTRY}/${APP_NAME}:${IMAGE_TAG}..."
docker pull "${REGISTRY}/${APP_NAME}:${IMAGE_TAG}"
echo

echo "Stopping existing container: ${APP_NAME}..."
docker stop "${APP_NAME}" 2> /dev/null || true
docker rm "${APP_NAME}" 2> /dev/null || true
echo

echo "Provisioning container instance from tag ${IMAGE_TAG}..."
docker run -d \
  --name "${APP_NAME}" \
  --restart unless-stopped \
  -p "${HOST_PORT}:${CONTAINER_PORT}" \
  -e ENVIRONMENT=production \
  "${REGISTRY}/${APP_NAME}:${IMAGE_TAG}"
echo

echo "Updating running application container in-place..."
docker exec checkout-service pip install --no-cache-dir -r requirements.txt
docker exec checkout-service python app.py
echo

echo "=== Deployment script finished ==="
