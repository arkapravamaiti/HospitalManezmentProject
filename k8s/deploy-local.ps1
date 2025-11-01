# Step-by-Step Kubernetes Deployment Guide

Write-Host "=== Hospital Management System - Kubernetes Deployment ===" -ForegroundColor Green
Write-Host ""

# Step 1: Check if Docker images exist
Write-Host "Step 1: Checking existing Docker images..." -ForegroundColor Yellow
$images = @(
    "completeproject-auth-service:latest",
    "completeproject-admin-service:latest", 
    "completeproject-doctor-service:latest",
    "completeproject-patient-service:latest",
    "completeproject-hospital-frontend:latest"
)

foreach ($image in $images) {
    $exists = docker images -q $image
    if ($exists) {
        Write-Host "✓ Found: $image" -ForegroundColor Green
    } else {
        Write-Host "✗ Missing: $image" -ForegroundColor Red
        Write-Host "  Run: docker compose build to create missing images" -ForegroundColor Yellow
    }
}

Write-Host ""

# Step 2: Check Kubernetes cluster
Write-Host "Step 2: Checking Kubernetes cluster connection..." -ForegroundColor Yellow
try {
    $nodes = kubectl get nodes --no-headers 2>$null
    if ($nodes) {
        Write-Host "✓ Kubernetes cluster is accessible" -ForegroundColor Green
        Write-Host "Nodes:" -ForegroundColor Cyan
        kubectl get nodes
    } else {
        Write-Host "✗ Cannot connect to Kubernetes cluster" -ForegroundColor Red
        Write-Host "  Make sure kubectl is configured and cluster is running" -ForegroundColor Yellow
        exit 1
    }
} catch {
    Write-Host "✗ kubectl not found or cluster not accessible" -ForegroundColor Red
    Write-Host "  Install kubectl and configure cluster access" -ForegroundColor Yellow
    exit 1
}

Write-Host ""

# Step 3: Deploy to Kubernetes
Write-Host "Step 3: Deploying to Kubernetes..." -ForegroundColor Yellow

Write-Host "Creating namespace..." -ForegroundColor Cyan
kubectl apply -f k8s/namespace.yaml

Write-Host "Creating ConfigMaps and Secrets..." -ForegroundColor Cyan
kubectl apply -f k8s/configmap-secret.yaml

Write-Host "Deploying PostgreSQL..." -ForegroundColor Cyan
kubectl apply -f k8s/postgres.yaml

Write-Host "Waiting for PostgreSQL to be ready..." -ForegroundColor Cyan
kubectl wait --for=condition=available --timeout=120s deployment/postgres -n hospital-system

Write-Host "Deploying Auth Service..." -ForegroundColor Cyan
kubectl apply -f k8s/auth-service.yaml

Write-Host "Deploying Admin Service..." -ForegroundColor Cyan
kubectl apply -f k8s/admin-service.yaml

Write-Host "Deploying Doctor Service..." -ForegroundColor Cyan
kubectl apply -f k8s/doctor-service.yaml

Write-Host "Deploying Patient Service..." -ForegroundColor Cyan
kubectl apply -f k8s/patient-service.yaml

Write-Host "Deploying Frontend..." -ForegroundColor Cyan
kubectl apply -f k8s/frontend.yaml

Write-Host "Creating Ingress..." -ForegroundColor Cyan
kubectl apply -f k8s/ingress.yaml

Write-Host "Setting up Pod Disruption Budgets..." -ForegroundColor Cyan
kubectl apply -f k8s/pdb.yaml

Write-Host "Setting up Horizontal Pod Autoscaler..." -ForegroundColor Cyan
kubectl apply -f k8s/hpa.yaml

Write-Host ""

# Step 4: Wait for deployments
Write-Host "Step 4: Waiting for all deployments to be ready..." -ForegroundColor Yellow
Write-Host "This may take a few minutes..." -ForegroundColor Cyan

try {
    kubectl wait --for=condition=available --timeout=300s deployment --all -n hospital-system
    Write-Host "✓ All deployments are ready!" -ForegroundColor Green
} catch {
    Write-Host "⚠ Some deployments may still be starting. Check status manually." -ForegroundColor Yellow
}

Write-Host ""

# Step 5: Display status
Write-Host "Step 5: Deployment Status" -ForegroundColor Yellow
Write-Host "Pods:" -ForegroundColor Cyan
kubectl get pods -n hospital-system

Write-Host ""
Write-Host "Services:" -ForegroundColor Cyan
kubectl get services -n hospital-system

Write-Host ""
Write-Host "Ingress:" -ForegroundColor Cyan
kubectl get ingress -n hospital-system

Write-Host ""

# Step 6: Access instructions
Write-Host "Step 6: How to Access Your Application" -ForegroundColor Yellow
Write-Host ""

$frontend_service = kubectl get service hospital-frontend -n hospital-system -o jsonpath='{.spec.type}' 2>$null

if ($frontend_service -eq "LoadBalancer") {
    Write-Host "Frontend is exposed via LoadBalancer:" -ForegroundColor Green
    $external_ip = kubectl get service hospital-frontend -n hospital-system -o jsonpath='{.status.loadBalancer.ingress[0].ip}' 2>$null
    if ($external_ip) {
        Write-Host "Access your application at: http://$external_ip" -ForegroundColor Cyan
    } else {
        Write-Host "External IP is being assigned. Check with:" -ForegroundColor Cyan
        Write-Host "kubectl get service hospital-frontend -n hospital-system" -ForegroundColor White
    }
} else {
    Write-Host "Use port-forwarding to access the application:" -ForegroundColor Green
    Write-Host "kubectl port-forward service/hospital-frontend 8080:80 -n hospital-system" -ForegroundColor Cyan
    Write-Host "Then access: http://localhost:8080" -ForegroundColor Cyan
}

Write-Host ""
Write-Host "=== Useful Commands ===" -ForegroundColor Yellow
Write-Host "Check pod status:     kubectl get pods -n hospital-system" -ForegroundColor White
Write-Host "View pod logs:        kubectl logs -f deployment/auth-service -n hospital-system" -ForegroundColor White
Write-Host "Describe pod:         kubectl describe pod <pod-name> -n hospital-system" -ForegroundColor White
Write-Host "Scale deployment:     kubectl scale deployment auth-service --replicas=3 -n hospital-system" -ForegroundColor White
Write-Host "Delete everything:    kubectl delete namespace hospital-system" -ForegroundColor White

Write-Host ""
Write-Host "=== Deployment Complete! ===" -ForegroundColor Green