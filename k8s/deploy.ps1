# Build and push images to your registry
# Replace 'your-registry/' with your actual registry URL

Write-Host "Building Docker images..." -ForegroundColor Green

# Build all services
docker build -t your-registry/hospital-auth-service:latest ./HospitalMgmt/HospitalMgmt/auth-service
docker build -t your-registry/hospital-admin-service:latest ./HospitalMgmt/HospitalMgmt/admin-service
docker build -t your-registry/hospital-doctor-service:latest ./HospitalMgmt/HospitalMgmt/doctor-service
docker build -t your-registry/hospital-patient-service:latest ./HospitalMgmt/HospitalMgmt/patient-service
docker build -t your-registry/hospital-frontend:latest ./hospital-frontend/hospital-frontend

Write-Host "Pushing images to registry..." -ForegroundColor Green

# Push to registry
docker push your-registry/hospital-auth-service:latest
docker push your-registry/hospital-admin-service:latest
docker push your-registry/hospital-doctor-service:latest
docker push your-registry/hospital-patient-service:latest
docker push your-registry/hospital-frontend:latest

Write-Host "Images built and pushed successfully!" -ForegroundColor Green

# Deploy to Kubernetes
Write-Host "Deploying to Kubernetes..." -ForegroundColor Green

kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/configmap-secret.yaml
kubectl apply -f k8s/postgres.yaml
kubectl apply -f k8s/auth-service.yaml
kubectl apply -f k8s/admin-service.yaml
kubectl apply -f k8s/doctor-service.yaml
kubectl apply -f k8s/patient-service.yaml
kubectl apply -f k8s/frontend.yaml
kubectl apply -f k8s/ingress.yaml
kubectl apply -f k8s/pdb.yaml
kubectl apply -f k8s/hpa.yaml

Write-Host "Waiting for deployments to be ready..." -ForegroundColor Yellow
kubectl wait --for=condition=available --timeout=300s deployment --all -n hospital-system

Write-Host "Deployment complete!" -ForegroundColor Green
Write-Host "Check status with: kubectl get pods -n hospital-system" -ForegroundColor Cyan