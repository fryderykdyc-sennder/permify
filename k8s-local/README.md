# Local Permify Deployment on Kubernetes (Kind)

This directory contains Kubernetes manifests to deploy Permify in distributed mode on a local Kind cluster.

## Architecture

The deployment includes:

- **PostgreSQL**: Database for persistence
- **Permify**: 3 replicas in distributed mode with:
  - HTTP API (port 3476)
  - gRPC API (port 3478)
  - Internal distributed port (port 5000)

## Prerequisites

- Docker or Podman installed and running
- Kind installed
- kubectl installed

### Setting up Podman on macOS (if applicable)

If you're using Podman instead of Docker on macOS, you need to configure it for rootful mode before creating the Kind cluster:

```bash
# Stop the Podman machine if running
podman machine stop

# Set rootful mode (required for Kind)
podman machine set --rootful

# Start the machine again
podman machine start
```

### Create Kind Cluster

```bash
kind create cluster --name permify-local --config kind-config.yaml
```

## Deployment

### Option 1: Automated Script (Recommended)

```bash
cd k8s-local
chmod +x deploy.sh
./deploy.sh
```

### Option 2: Manual

```bash
kubectl apply -f namespace.yaml
kubectl apply -f postgres.yaml
kubectl wait --for=condition=ready pod -l app=postgres -n permify-service --timeout=120s
kubectl apply -f configmap.yaml
kubectl apply -f rbac.yaml
kubectl apply -f permify-deployment.yaml
kubectl wait --for=condition=ready pod -l app=permify-service -n permify-service --timeout=180s
```

## Service Access

### Access via NodePort (automatically exposed)

- HTTP API: `http://localhost:3476`
- gRPC API: `localhost:3478`

### Access via Port Forward

```bash
# HTTP
kubectl port-forward -n permify-service service/permify-service-lb 3476:3476

# gRPC
kubectl port-forward -n permify-service service/permify-service-lb 3478:3478
```

### Verify Health

```bash
curl http://localhost:3476/healthz
```

## Useful Commands

### View pod status

```bash
kubectl get pods -n permify-service
```

### View logs

```bash
# All pods
kubectl logs -f deployment/permify-service -n permify-service

# Specific pod
kubectl logs -f <pod-name> -n permify-service
```

### View services

```bash
kubectl get svc -n permify-service
```

### Execute commands inside a pod

```bash
kubectl exec -it deployment/permify-service -n permify-service -- /bin/sh
```

### Scale replicas

```bash
kubectl scale deployment/permify-service -n permify-service --replicas=5
```

## Distributed Mode

The deployment is configured in distributed mode with:

- **3 replicas** of Permify running simultaneously
- **Headless service** for gRPC load balancing
- **Kubernetes DNS** for service discovery: `permify-service.permify-service.svc.cluster.local:5000`
- Each pod can communicate with others via gRPC

## Cleanup

### Stop the cluster (without deleting)

To stop the cluster and free resources while keeping the cluster data:

```bash
kind get clusters  # Verify the cluster exists
docker stop permify-local-control-plane  # Or: podman stop permify-local-control-plane
```

To start it again later:

```bash
docker start permify-local-control-plane  # Or: podman start permify-local-control-plane
```

### Option 1: Automated Script

```bash
chmod +x cleanup.sh
./cleanup.sh
```

### Option 2: Manual

```bash
kubectl delete -f permify-deployment.yaml
kubectl delete -f configmap.yaml
kubectl delete -f rbac.yaml
kubectl delete -f postgres.yaml
kubectl delete -f namespace.yaml
```

### Delete the entire cluster

```bash
kind delete cluster --name permify-local
```

## File Structure

- `namespace.yaml`: Kubernetes namespace
- `postgres.yaml`: PostgreSQL Deployment, Service and ConfigMap
- `configmap.yaml`: Permify configuration
- `rbac.yaml`: ServiceAccount, Role and RoleBinding for Kubernetes API access
- `permify-deployment.yaml`: Permify Deployment and Services
- `kind-config.yaml`: Kind cluster configuration with port mappings
- `deploy.sh`: Automated deployment script
- `cleanup.sh`: Cleanup script
- `README.md`: This documentation

## Configuration

Permify configuration is in `configmap.yaml`. Important parameters:

- **distributed.enabled**: `true` - Enables distributed mode
- **distributed.address**: Kubernetes DNS address for pod communication
- **database.uri**: PostgreSQL connection within the cluster
- **server.http.port**: HTTP port (3476)
- **server.grpc.port**: gRPC port (3478)

## Troubleshooting

### Pods won't start

```bash
kubectl describe pod -n permify-service <pod-name>
kubectl logs -n permify-service <pod-name>
```

### PostgreSQL is not ready

```bash
kubectl logs -n permify-service -l app=postgres
```

### Verify connectivity between pods

```bash
kubectl exec -it deployment/permify-service -n permify-service -- nslookup permify-service.permify-service.svc.cluster.local
```

### Permission errors (403) in logs

If you see errors like `invalid response code 403 for service permify-service`, ensure RBAC is properly configured:

```bash
kubectl apply -f rbac.yaml
kubectl rollout restart deployment/permify-service -n permify-service
```
