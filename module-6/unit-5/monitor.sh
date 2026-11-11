#!/usr/bin/env bash

MINIKUBE_IP=$(minikube ip)
PORT=30080

echo "Sending continuous traffic to http://${MINIKUBE_IP}:${PORT}..."
echo "Press Ctrl+C to stop."

while true; do
  STATUS=$(curl --connect-timeout 2 -s -o /dev/null -w "%{http_code}" http://${MINIKUBE_IP}:${PORT})
  if [ "${STATUS}" -eq 200 ]; then
    echo "$(date '+%H:%M:%S') - SUCCESS: Received HTTP ${STATUS}"
  else
    echo "$(date '+%H:%M:%S') - FAILURE: Service returned HTTP ${STATUS}"
  fi
  sleep 1
done
