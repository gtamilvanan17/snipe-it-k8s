#!/bin/bash

# Snipe-IT Kubernetes Cleanup Script
# This script removes all Snipe-IT resources from the cluster

set -e

echo "🧹 Starting Snipe-IT Kubernetes Cleanup..."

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
    print_error "kubectl is not installed."
    exit 1
fi

# Check if kubectl can connect to cluster
if ! kubectl cluster-info &> /dev/null; then
    print_error "Cannot connect to Kubernetes cluster."
    exit 1
fi

print_status "Connected to Kubernetes cluster: $(kubectl config current-context)"

# Ask for confirmation
read -p "Are you sure you want to delete all Snipe-IT resources? This will delete all data! (y/N): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    print_warning "Cleanup cancelled."
    exit 0
fi

# Step 1: Delete ArgoCD Application
print_status "Step 1: Deleting ArgoCD Application..."
kubectl delete -f argocd-application.yaml --ignore-not-found=true

# Step 2: Delete Ingress
print_status "Step 2: Deleting Ingress..."
kubectl delete -f ingress.yaml --ignore-not-found=true

# Step 3: Delete Service
print_status "Step 3: Deleting Service..."
kubectl delete -f service.yaml --ignore-not-found=true

# Step 4: Delete Snipe-IT Deployment
print_status "Step 4: Deleting Snipe-IT Deployment..."
kubectl delete -f deployment.yaml --ignore-not-found=true

# Step 5: Delete MySQL Deployment and Service
print_status "Step 5: Deleting MySQL Deployment and Service..."
kubectl delete -f mysql-deployment.yaml --ignore-not-found=true

# Step 6: Delete Persistent Volume Claims
print_status "Step 6: Deleting Persistent Volume Claims..."
kubectl delete -f pvc.yaml --ignore-not-found=true

# Step 7: Delete Secret
print_status "Step 7: Deleting Secret..."
kubectl delete -f secret.yaml --ignore-not-found=true

# Step 8: Delete ConfigMap
print_status "Step 8: Deleting ConfigMap..."
kubectl delete -f configmap.yaml --ignore-not-found=true

# Step 9: Delete Namespace
print_status "Step 9: Deleting Namespace..."
kubectl delete -f namespace.yaml --ignore-not-found=true

# Wait for namespace deletion
print_status "Waiting for namespace deletion..."
kubectl wait --for=delete namespace/snipe-it --timeout=300s

print_status "✅ Cleanup completed successfully!"
print_warning "⚠️  Note: If you want to preserve data, make sure to backup your PVCs before running this script."
