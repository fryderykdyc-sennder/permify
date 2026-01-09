#!/bin/bash

# Script to deploy Permify in distributed mode on local kind cluster
# This script creates all necessary resources in the correct order

set -e

echo "🚀 Deploying Permify in distributed mode on kind cluster..."
echo ""

# Verify that the kind cluster is running
echo "📋 Verifying kind cluster..."
if ! kind get clusters 2>/dev/null | grep -q "^permify-local$"; then
    echo "❌ Error: kind-permify-local cluster does not exist"
    echo "💡 Create it first with: kind create cluster --name permify-local --config kind-config.yaml"
    exit 1
fi

if ! timeout 5 kubectl cluster-info --context kind-permify-local > /dev/null 2>&1; then
    echo "❌ Error: kind-permify-local cluster is not responding"
    echo "💡 Try: kind delete cluster --name permify-local && kind create cluster --name permify-local --config kind-config.yaml"
    exit 1
fi
echo "✅ Cluster kind-permify-local is active"
echo ""

# Create namespace
echo "📦 Creating permify namespace..."
kubectl apply -f namespace.yaml
echo ""

# Deploy PostgreSQL
echo "🐘 Deploying PostgreSQL..."
kubectl apply -f postgres.yaml
echo "⏳ Waiting for PostgreSQL to be ready..."
sleep 2
kubectl wait --for=condition=ready pod -l app=postgres -n permify-service --timeout=120s
echo "✅ PostgreSQL is ready"
echo ""

# Create Permify ConfigMap
echo "⚙️  Creating Permify ConfigMap..."
kubectl apply -f configmap.yaml
echo ""

# Create RBAC resources
echo "🔐 Creating RBAC resources..."
kubectl apply -f rbac.yaml
echo ""

# Deploy Permify
echo "🚀 Deploying Permify in distributed mode (3 replicas)..."
kubectl apply -f permify-deployment.yaml
echo "⏳ Waiting for Permify pods to be ready..."
sleep 2
kubectl wait --for=condition=ready pod -l app=permify-service -n permify-service --timeout=180s
echo "✅ Permify is deployed and ready"
echo ""

# Show deployment status
echo "📊 Deployment status:"
echo ""
kubectl get all -n permify-service
echo ""

echo "✅ Deployment completed!"
echo ""
echo "📝 Useful information:"
echo "   - HTTP API: http://localhost:3476"
echo "   - gRPC API: localhost:3478"
echo "   - Namespace: permify-service"
echo "   - Replicas: 3 pods in distributed mode"
echo ""
echo "🔍 Useful commands:"
echo "   kubectl get pods -n permify-service"
echo "   kubectl logs -f deployment/permify-service -n permify-service"
echo "   kubectl port-forward -n permify-service service/permify-service-lb 3476:3476"
echo "   kubectl exec -it deployment/permify-service -n permify-service -- /bin/sh"
echo ""
