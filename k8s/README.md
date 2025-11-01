# Kubernetes Hospital Management System

## Overview
This directory contains production-ready Kubernetes manifests for the Hospital Management System.

## Architecture
- **Namespace**: `hospital-system` - Isolated environment for all components
- **Database**: PostgreSQL with persistent storage
- **Backend Services**: Auth, Admin, Doctor, Patient services (Spring Boot)
- **Frontend**: React app served by Nginx with reverse proxy
- **Load Balancing**: Kubernetes Services with LoadBalancer/Ingress
- **Auto-scaling**: HPA for dynamic scaling based on CPU/Memory
- **High Availability**: Multiple replicas with PodDisruptionBudgets

## Files Description

### Core Infrastructure
- `namespace.yaml` - Creates isolated namespace
- `configmap-secret.yaml` - Configuration and secrets for database connection
- `postgres.yaml` - PostgreSQL database with persistent volume

### Services
- `auth-service.yaml` - Authentication service (2 replicas)
- `admin-service.yaml` - Admin management service (1 replica)
- `doctor-service.yaml` - Doctor management service (2 replicas)
- `patient-service.yaml` - Patient management service (2 replicas)
- `frontend.yaml` - React frontend with Nginx reverse proxy (2 replicas)

### Production Features
- `ingress.yaml` - Ingress controller for external access
- `hpa.yaml` - Horizontal Pod Autoscaler for automatic scaling
- `pdb.yaml` - Pod Disruption Budgets for high availability

### Deployment Scripts
- `deploy.sh` - Linux/Mac deployment script
- `deploy.ps1` - Windows PowerShell deployment script

## Prerequisites

1. **Kubernetes cluster** (local or cloud)
2. **kubectl** configured to access your cluster
3. **Container registry** (Docker Hub, AWS ECR, etc.)
4. **Ingress controller** (nginx-ingress recommended)

## Deployment Steps

### 1. Prepare Images
Update the image names in the YAML files to point to your registry:
```bash
# Replace 'your-registry/' with your actual registry
# Example: docker.io/yourusername/ or your-ecr-url/
```

### 2. Build and Push Images
```bash
# Build images
docker build -t your-registry/hospital-auth-service:latest ./HospitalMgmt/HospitalMgmt/auth-service
docker build -t your-registry/hospital-admin-service:latest ./HospitalMgmt/HospitalMgmt/admin-service
docker build -t your-registry/hospital-doctor-service:latest ./HospitalMgmt/HospitalMgmt/doctor-service
docker build -t your-registry/hospital-patient-service:latest ./HospitalMgmt/HospitalMgmt/patient-service
docker build -t your-registry/hospital-frontend:latest ./hospital-frontend/hospital-frontend

# Push to registry
docker push your-registry/hospital-auth-service:latest
docker push your-registry/hospital-admin-service:latest
docker push your-registry/hospital-doctor-service:latest
docker push your-registry/hospital-patient-service:latest
docker push your-registry/hospital-frontend:latest
```

### 3. Deploy to Kubernetes
```bash
# Using the deployment script
chmod +x k8s/deploy.sh
./k8s/deploy.sh

# Or manually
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
```

## Production Considerations

### Security
- Secrets are base64 encoded (change default passwords)
- Non-root containers with security contexts
- Network policies can be added for additional isolation

### Scaling
- HPA configured for CPU/Memory based scaling
- Auth service: 2-10 replicas
- Doctor/Patient services: 2-8 replicas
- Frontend: 2-5 replicas
- Admin service: 1 replica (adjust as needed)

### Storage
- PostgreSQL uses persistent volumes (10Gi default)
- Adjust storage class based on your cluster
- Consider backup strategies for production

### Monitoring
- Health checks configured for all services
- Liveness and readiness probes
- Resource requests and limits set

### Networking
- ClusterIP services for internal communication
- LoadBalancer for frontend (change to NodePort if needed)
- Ingress for external access with proper routing

## Customization

### Image Names
Update image names in all service YAML files:
```yaml
image: your-registry/hospital-auth-service:latest
```

### Domain Name
Update the ingress host:
```yaml
rules:
- host: your-domain.com  # Change from hospital.local
```

### Resource Limits
Adjust based on your cluster capacity:
```yaml
resources:
  requests:
    memory: "256Mi"
    cpu: "250m"
  limits:
    memory: "512Mi"
    cpu: "500m"
```

### Storage Class
Update based on your cluster's storage classes:
```yaml
storageClassName: standard  # Change to your storage class
```

## Monitoring and Troubleshooting

### Check Deployment Status
```bash
kubectl get pods -n hospital-system
kubectl get services -n hospital-system
kubectl get ingress -n hospital-system
```

### View Logs
```bash
kubectl logs -f deployment/auth-service -n hospital-system
kubectl logs -f deployment/postgres -n hospital-system
```

### Debug Issues
```bash
kubectl describe pod <pod-name> -n hospital-system
kubectl get events -n hospital-system --sort-by='.lastTimestamp'
```

### Access Services
```bash
# Port forward for testing
kubectl port-forward service/hospital-frontend 8080:80 -n hospital-system

# Check ingress
kubectl get ingress -n hospital-system
```

## Cleanup
```bash
kubectl delete namespace hospital-system
```

This will remove all resources in the hospital-system namespace.