#!/usr/bin/env bash

SCRIPT_DIR=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )

echo -en "Cleaning up any existing deployments...\n  > "
kubectl delete deployment nginx-web --namespace web-app

echo -en "Creating the 'web-app' namespace...\n  > "
kubectl create namespace web-app --dry-run=client -o yaml | kubectl apply -f -

echo -en "Deploying Nginx via the manifest file...\n  > "
kubectl apply -f ${SCRIPT_DIR}/nginx.yaml

echo -e "\nDeployment ready to inspect with kubectl!"
