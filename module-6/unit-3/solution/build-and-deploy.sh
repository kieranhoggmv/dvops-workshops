#!/usr/bin/env bash

SCRIPT_DIR=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )
APP_NAME="m6u3"

echo -n "Cleaning up any existing running instance..."
docker stop ${APP_NAME} > /dev/null 2>&1
docker rm ${APP_NAME} > /dev/null 2>&1
echo " done!"

echo

echo "(Re)Building the image..."
docker build -t ${APP_NAME}:latest ${SCRIPT_DIR}/.

[[ $? -ne 0 ]] && echo -e "\nBUILD FAILED (see output)!" && exit 1

echo

echo "(Re)Deploying the application container..."
docker run -d \
  --name ${APP_NAME} \
  --memory 256m \
  --memory-swap 256m \
  --restart unless-stopped \
  --user 1000 \
  ${APP_NAME}:latest

[[ $? -ne 0 ]] && echo -e "\nDEPLOYMENT FAILED (see output)!" && exit 1

echo

echo "Application deployment complete!"
echo "Check status with: 'docker ps -a'"
echo "Check logs with: 'docker logs -f ${APP_NAME}'"
echo "Check stats with: 'docker stats ${APP_NAME}'"
echo "Check run user with: 'docker exec -it ${APP_NAME} id -u'"
