#!/usr/bin/env bash

SCRIPT_DIR=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )

echo "Cleaning up any existing deployments..."
kubectl delete deployment nginx-deployment --namespace web-app 2>&1 | sed 's/^/  | /'
echo

echo "Tainting the control plane node to prevent app deployment..."
kubectl taint nodes minikube node-role.kubernetes.io/control-plane:NoSchedule --overwrite=true | sed 's/^/  | /'
echo

echo "Creating the 'web-app' namespace..."
kubectl create namespace web-app --dry-run=client -o yaml | kubectl apply -f - | sed 's/^/  | /'
echo

echo "Applying the Nginx web deployment and service..."
kubectl apply -f ${SCRIPT_DIR}/nginx.yaml | sed 's/^/  | /'
sleep 2
echo

echo "Waiting for Pods to be scheduled and Running..."
kubectl wait --for=condition=ready pod -l app=nginx-web --namespace web-app --timeout=60s | sed 's/^/  | /'
echo

echo "Cluster initialisation complete!"
echo "Run 'kubectl get pods -o wide --namespace web-app' to verify placement."
