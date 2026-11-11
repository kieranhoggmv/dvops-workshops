#!/usr/bin/env bash

set -euo pipefail

APP_NAME="checkout-service"
REGISTRY="localhost:5000"
IMAGE_TAG="v1.1.0"
CONTAINER_PORT=8000
HOST_PORT=80
REGISTRY_USER="doe-learner"
REGISTRY_PASS="m6u6-login!"

echo "=== Starting automated deployment for ${APP_NAME} ==="
echo

echo "Authenticating with container registry..."
echo "${REGISTRY_PASS}" | docker login "${REGISTRY}" -u "${REGISTRY_USER}" --password-stdin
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

echo "Executing automated health check..."
sleep 3
if curl -s -f "http://localhost:${HOST_PORT}/health" > /dev/null; then
    echo "=== Success: ${APP_NAME} deployed successfully and is healthy ==="
    exit 0
else
    echo "=== Error: Health check failed for ${APP_NAME}! Initiating pipeline failure ==="
    # In a production pipeline, an automated rollback step would execute here
    exit 1
fi
