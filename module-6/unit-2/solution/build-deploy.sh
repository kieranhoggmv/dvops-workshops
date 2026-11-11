#!/usr/bin/env bash

SCRIPT_DIR=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )

echo "Building and deploying the Python Worker..."

echo -n "Cleaning up any previously running instance..."
docker stop m6u2 > /dev/null 2>&1
docker rm m6u2 > /dev/null 2>&1
echo " done!"

# Build the image
echo "Building the m6u2:latest image..."
docker build -t m6u2:latest .

# Verify successful build
[[ $? -ne 0 ]] && echo -e "\nBUILD FAILED (see output)!" && exit 1

# Deploy the container including the settings and increased memory limit
docker run -d \
  --name m6u2 \
  -m 128m \
  --memory-swap 128m \
  -v ${SCRIPT_DIR}/settings.json:/app/config/settings.json \
  m6u2:latest

# Verify successful deployment exec
[[ $? -ne 0 ]] && echo -e "\nDEPLOYMENT FAILED (see output)!" && exit 1

echo -e "\nPython Worker built and deployed!\n"
echo "Check status with: docker ps -a"
echo "Check logs with: docker logs -f m6u2"
echo "Check stats with: docker stats m6u2"
echo "Check configuration with: docker inspect m6u2"
