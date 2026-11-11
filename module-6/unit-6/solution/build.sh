#!/usr/bin/env bash

APP_NAME="checkout-service"
REGISTRY="localhost:5000"
IMAGE_TAG="v1.1.0"
REGISTRY_USER="doe-learner"
REGISTRY_PASS="m6u6-login!"


echo "Authenticating with container registry..."
echo "${REGISTRY_PASS}" | docker login "${REGISTRY}" -u "${REGISTRY_USER}" --password-stdin

echo "Building immutable image: ${REGISTRY}/${APP_NAME}:${IMAGE_TAG}..."
docker build -t ${REGISTRY}/${APP_NAME}:${IMAGE_TAG} .

echo "Pushing immutable image: ${REGISTRY}/${APP_NAME}:${IMAGE_TAG}..."
docker push ${REGISTRY}/${APP_NAME}:${IMAGE_TAG}
