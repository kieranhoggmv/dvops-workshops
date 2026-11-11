#!/usr/bin/env bash

APP_NAME="checkout-service"
REGISTRY="localhost:5000"
IMAGE_TAG="v1.0.0"
REGISTRY_USER="doe-learner"
REGISTRY_PASS="m6u6-login!"


echo "Authenticating with container registry..."
# ADD THE LOGIN COMMAND HERE

echo "Building immutable image: ${REGISTRY}/${APP_NAME}:${IMAGE_TAG}..."
# ADD THE BUILD COMMAND HERE

echo "Pushing immutable image: ${REGISTRY}/${APP_NAME}:${IMAGE_TAG}..."
# ADD THE PUSH COMMAND HERE
