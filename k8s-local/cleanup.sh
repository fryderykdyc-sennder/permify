#!/bin/bash

# Script to delete Permify deployment from local kind cluster

set -e

echo "🗑️  Deleting Permify deployment..."
echo ""

# Delete in reverse order
echo "Deleting Permify deployment and services..."
kubectl delete -f permify-deployment.yaml --ignore-not-found=true

echo "Deleting ConfigMap..."
kubectl delete -f configmap.yaml --ignore-not-found=true

echo "Deleting RBAC..."
kubectl delete -f rbac.yaml --ignore-not-found=true

echo "Deleting PostgreSQL..."
kubectl delete -f postgres.yaml --ignore-not-found=true

echo "Deleting namespace..."
kubectl delete -f namespace.yaml --ignore-not-found=true

echo ""
echo "✅ Deployment completely deleted"
