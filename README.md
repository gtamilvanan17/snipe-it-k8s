# Snipe-IT Kubernetes Deployment for Existing kubeadm Cluster

This repository contains Kubernetes manifests for deploying Snipe-IT on your existing kubeadm cluster running on Azure VM (2vCPU, 8GB RAM).

## Prerequisites

- **Existing Kubernetes Cluster**: kubeadm cluster (1.20+) on Azure VM
- **VM Specifications**: 2vCPU, 8GB RAM minimum
- **Storage**: Default storage class configured (local-path-provisioner recommended)
- **ArgoCD**: Installed and configured (optional)
- **NGINX Ingress Controller**: Installed (optional)
- **kubectl**: Configured to access your cluster

## Components

- **Namespace**: `snipe-it` - Isolated namespace for the application
- **ConfigMap**: `snipe-it-config` - Environment variables and configuration
- **Secret**: `snipe-it-secret` - Sensitive data (passwords, keys)
- **PVC**: Persistent storage for application data (5Gi) and MySQL (3Gi)
- **MySQL Deployment**: Database with optimized settings for small VM
- **Snipe-IT Deployment**: Main application with resource limits
- **Service**: NodePort service exposing the application on port 32600
- **Ingress**: External access configuration (optional)
- **ArgoCD Application**: GitOps deployment management (optional)

## Resource Allocation

### Optimized for 2vCPU 8GB VM:
- **Snipe-IT App**: 256Mi-1Gi RAM, 200m-800m CPU
- **MySQL**: 128Mi-512Mi RAM, 100m-500m CPU
- **Storage**: 5Gi for app, 3Gi for database
- **Total**: ~1.5Gi RAM, ~1.3 CPU cores maximum

## Configuration

### 1. Update Secrets

Before deploying, update the `secret.yaml` file with your actual values:

```bash
# Generate a new Laravel app key
docker run --rm snipeit/snipe-it:latest php artisan key:generate --show

# Update the secret.yaml file with your values
```

### 2. Update ArgoCD Application (if using ArgoCD)

Edit `argocd-application.yaml` and update the `repoURL` to point to your Git repository.

### 3. Update Ingress Host (if using Ingress)

Edit `ingress.yaml` and change the host from `snipe-it.local` to your actual domain.

## Deployment

### Option 1: Using Deployment Script (Recommended)

1. Make the script executable:
```bash
chmod +x deploy.sh
```

2. Run the deployment:
```bash
./deploy.sh
```

### Option 2: Manual Deployment

```bash
# Apply all resources in order
kubectl apply -f namespace.yaml
kubectl apply -f configmap.yaml
kubectl apply -f secret.yaml
kubectl apply -f pvc.yaml
kubectl apply -f mysql-deployment.yaml
kubectl apply -f deployment.yaml
kubectl apply -f service.yaml
kubectl apply -f ingress.yaml
kubectl apply -f argocd-application.yaml
```

### Option 3: Using ArgoCD

1. Push this repository to your Git server
2. Create the ArgoCD application:
```bash
kubectl apply -f argocd-application.yaml
```

## Access

### NodePort Service
- Port: 32600
- Access via: `http://<azure-vm-ip>:32600`

### Ingress (if configured)
- Host: `snipe-it.local` (update to your domain)
- Access via: `http://snipe-it.local`

### Port Forward (for testing)
```bash
kubectl port-forward svc/snipe-it-service 8080:80 -n snipe-it
# Then access: http://localhost:8080
```

## Initial Setup

1. Access Snipe-IT via the service or ingress
2. Complete the initial setup wizard
3. Create your first admin user
4. Configure your organization settings

## Monitoring and Troubleshooting

### Check Resource Usage
```bash
kubectl top pods -n snipe-it
kubectl top nodes
```

### Check Pod Status
```bash
kubectl get pods -n snipe-it
kubectl describe pods -n snipe-it
```

### Check Logs
```bash
kubectl logs -f deployment/snipe-it -n snipe-it
kubectl logs -f deployment/snipe-it-mysql -n snipe-it
```

### Check Services
```bash
kubectl get svc -n snipe-it
```

### Check Storage
```bash
kubectl get pvc -n snipe-it
kubectl get pv
```

### Database Connection Issues
```bash
kubectl exec -it deployment/snipe-it-mysql -n snipe-it -- mysql -u snipeit -p
```

## Performance Optimization

### For Small VM:
- MySQL buffer pool limited to 256MB
- Reduced max connections to 100
- Optimized health check intervals
- Single replica deployment
- Local storage for better performance

### Scaling Considerations:
- Monitor resource usage with `kubectl top`
- Consider upgrading VM if consistently hitting limits
- Database performance may be the bottleneck

## Cleanup

### Using Cleanup Script
```bash
chmod +x cleanup.sh
./cleanup.sh
```

### Manual Cleanup
```bash
kubectl delete namespace snipe-it
kubectl delete -f argocd-application.yaml --ignore-not-found=true
```

## Security Notes

- Change default passwords in production
- Use proper SSL certificates for ingress
- Consider using external database for production
- Implement proper backup strategies
- Review and adjust resource limits based on usage
- Enable Azure VM backup for data protection

## Support

For Snipe-IT specific issues, refer to the [official documentation](https://snipe-it.readme.io/).

For kubeadm cluster issues, refer to the [official kubeadm documentation](https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/).
