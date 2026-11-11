#!/usr/bin/env bash

# Ensure this is correct with 'kubectl get nodes'
# (N.B. the 'minikube' node is always the control plane)
PATCH_NODE="minikube-m02"

echo "Cordoning ${PATCH_NODE} to prevent new workloads from being scheduled..."
kubectl <REPLACE_ME> ${PATCH_NODE} | sed 's/^/  | /'
echo

echo "Verifying node status (look for SchedulingDisabled)..."
kubectl get nodes | sed 's/^/  | /'
echo

echo "Draining ${PATCH_NODE} to safely evict running Pods..."
kubectl <REPLACE_ME> ${PATCH_NODE} --ignore-daemonsets --force 2> /dev/null | sed 's/^/  | /'
echo

echo "Waiting for replacment Pods to be scheduled and Running..."
kubectl wait --for=condition=ready pod -l app=nginx-web --namespace web-app --timeout=60s | sed 's/^/  | /'

echo "All pods have been migrated to other Worker nodes."
echo "You may now perform OS patches on ${PATCH_NODE}."
echo

echo "Node status:"
kubectl get nodes | sed 's/^/  | /'
echo

echo "Pod status:"
kubectl get pods -o wide --namespace web-app | sed 's/^/  | /'
echo

echo "Press ENTER the patches are applied to ${PATCH_NODE}... "
read
echo "Continuing..."

echo "Returning the patched node to active service..."
kubectl <REPLACE_ME> ${PATCH_NODE} | sed 's/^/  | /'
echo

echo "Node maintenance complete! Verify node is Ready and schedulable:"
kubectl get nodes | sed 's/^/  | /'
echo

echo "Current pod status:"
kubectl get pods -o wide --namespace web-app | sed 's/^/  | /'