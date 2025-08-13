#!/bin/bash

# Snipe-IT Kubernetes Deployment Script
# This script deploys Snipe-IT on your existing kubeadm cluster

set -e

echo "🚀 Starting Snipe-IT Kubernetes Deployment..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if kubectl is installed
if ! command -v kubectl &> /dev/null; then
    print_error "kubectl is not installed. Please install kubectl first."
    exit 1
fi

# Check if kubectl can connect to cluster
if ! kubectl cluster-info &> /dev/null; then
    print_error "Cannot connect to Kubernetes cluster. Please check your kubeconfig."
    exit 1
fi

print_status "Connected to Kubernetes cluster: $(kubectl config current-context)"

# Check if storage class is available
print_status "Checking storage classes..."
kubectl get storageclass

# Check cluster resources
print_status "Checking cluster resources..."
kubectl get nodes -o wide

# Step 1: Create namespace
print_status "Step 1: Creating namespace..."
kubectl apply -f namespace.yaml

# Step 2: Create ConfigMap
print_status "Step 2: Creating ConfigMap..."
kubectl apply -f configmap.yaml

# Step 3: Create Secret
print_status "Step 3: Creating Secret..."
kubectl apply -f secret.yaml

# Step 4: Create Persistent Volume Claims
print_status "Step 4: Creating Persistent Volume Claims..."
kubectl apply -f pvc.yaml

# Step 5: Deploy MySQL
print_status "Step 5: Deploying MySQL database..."
kubectl apply -f mysql-deployment.yaml

# Wait for MySQL to be ready
print_status "Waiting for MySQL to be ready..."
kubectl wait --for=condition=ready pod -l app=snipe-it-mysql -n snipe-it --timeout=300s

# Step 6: Deploy Snipe-IT Application
print_status "Step 6: Deploying Snipe-IT application..."
kubectl apply -f deployment.yaml

# Step 7: Create Service
print_status "Step 7: Creating NodePort service..."
kubectl apply -f service.yaml

# Step 8: Create Ingress (optional)
print_status "Step 8: Creating Ingress..."
kubectl apply -f ingress.yaml

# Step 9: Deploy ArgoCD Application (optional)
read -p "Do you want to deploy ArgoCD Application? (y/N): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    print_status "Step 9: Deploying ArgoCD Application..."
    kubectl apply -f argocd-application.yaml
else
    print_status "Skipping ArgoCD Application deployment."
fi

# Wait for Snipe-IT to be ready
print_status "Waiting for Snipe-IT to be ready..."
kubectl wait --for=condition=ready pod -l app=snipe-it -n snipe-it --timeout=600s

# Get service information
print_status "Getting service information..."
kubectl get svc -n snipe-it

# Get pod status
print_status "Getting pod status..."
kubectl get pods -n snipe-it

print_status "✅ Deployment completed successfully!"
print_status ""
print_status "📋 Access Information:"
print_status "   NodePort Service: http://<node-ip>:32600"
print_status "   Ingress: http://snipe-it.local (update host in ingress.yaml)"
print_status "   Port Forward: kubectl port-forward svc/snipe-it-service 8080:80 -n snipe-it"
print_status ""
print_status "🔍 Useful Commands:"
print_status "   Check pods: kubectl get pods -n snipe-it"
print_status "   Check services: kubectl get svc -n snipe-it"
print_status "   Check logs: kubectl logs -f deployment/snipe-it -n snipe-it"
print_status "   Check resources: kubectl top pods -n snipe-it"
print_status ""
print_warning "⚠️  Remember to:"
print_warning "   1. Update the APP_KEY in secret.yaml with a real Laravel key"
print_warning "   2. Update the repoURL in argocd-application.yaml (if using ArgoCD)"
print_warning "   3. Update the host in ingress.yaml to your domain"
print_warning "   4. Configure your DNS or hosts file for ingress access"
