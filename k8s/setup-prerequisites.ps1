# Prerequisites Setup Guide for Kubernetes Deployment

Write-Host "=== Setting Up Prerequisites for Kubernetes Deployment ===" -ForegroundColor Green
Write-Host ""

# Check current status
Write-Host "Checking current setup..." -ForegroundColor Yellow

# Check Docker
$dockerCommand = Get-Command docker -ErrorAction SilentlyContinue
if ($dockerCommand) {
    Write-Host "✓ Docker is installed" -ForegroundColor Green
} else {
    Write-Host "✗ Docker is not installed or not in PATH" -ForegroundColor Red
}

# Check kubectl
$kubectlCommand = Get-Command kubectl -ErrorAction SilentlyContinue
if ($kubectlCommand) {
    Write-Host "✓ kubectl is installed" -ForegroundColor Green
} else {
    Write-Host "✗ kubectl is not installed or not in PATH" -ForegroundColor Red
}

Write-Host ""
Write-Host "=== Installation Guide ===" -ForegroundColor Yellow

Write-Host ""
Write-Host "1. INSTALL DOCKER DESKTOP" -ForegroundColor Cyan
Write-Host "   Download from: https://www.docker.com/products/docker-desktop/" -ForegroundColor White
Write-Host "   - Install Docker Desktop for Windows" -ForegroundColor White
Write-Host "   - Enable Kubernetes in Docker Desktop settings" -ForegroundColor White
Write-Host "   - Restart your computer after installation" -ForegroundColor White

Write-Host ""
Write-Host "2. ALTERNATIVE: Install kubectl separately" -ForegroundColor Cyan
Write-Host "   Using Chocolatey:" -ForegroundColor White
Write-Host "   choco install kubernetes-cli" -ForegroundColor Gray
Write-Host ""
Write-Host "   Using PowerShell:" -ForegroundColor White
Write-Host "   curl.exe -LO `"https://dl.k8s.io/release/v1.28.0/bin/windows/amd64/kubectl.exe`"" -ForegroundColor Gray
Write-Host ""
Write-Host "   Using winget:" -ForegroundColor White
Write-Host "   winget install -e --id Kubernetes.kubectl" -ForegroundColor Gray

Write-Host ""
Write-Host "3. ENABLE KUBERNETES IN DOCKER DESKTOP" -ForegroundColor Cyan
Write-Host "   - Open Docker Desktop" -ForegroundColor White
Write-Host "   - Go to Settings > Kubernetes" -ForegroundColor White
Write-Host "   - Check 'Enable Kubernetes'" -ForegroundColor White
Write-Host "   - Click 'Apply & Restart'" -ForegroundColor White

Write-Host ""
Write-Host "4. VERIFY INSTALLATION" -ForegroundColor Cyan
Write-Host "   After installation, run these commands:" -ForegroundColor White
Write-Host "   docker --version" -ForegroundColor Gray
Write-Host "   kubectl version --client" -ForegroundColor Gray
Write-Host "   kubectl get nodes" -ForegroundColor Gray

Write-Host ""
Write-Host "=== Quick Setup Options ===" -ForegroundColor Yellow

Write-Host ""
Write-Host "OPTION A: Docker Desktop (Recommended)" -ForegroundColor Green
Write-Host "- Includes Docker + Kubernetes" -ForegroundColor White
Write-Host "- Easy single installation" -ForegroundColor White
Write-Host "- Built-in cluster management" -ForegroundColor White

Write-Host ""
Write-Host "OPTION B: Minikube (Alternative)" -ForegroundColor Green
Write-Host "- Lightweight Kubernetes" -ForegroundColor White
Write-Host "- Good for learning/development" -ForegroundColor White
Write-Host "- Install: choco install minikube" -ForegroundColor Gray
Write-Host "- Start: minikube start" -ForegroundColor Gray

Write-Host ""
Write-Host "OPTION C: Kind (Kubernetes in Docker)" -ForegroundColor Green
Write-Host "- Runs Kubernetes in Docker containers" -ForegroundColor White
Write-Host "- Very lightweight" -ForegroundColor White
Write-Host "- Install: choco install kind" -ForegroundColor Gray
Write-Host "- Start: kind create cluster" -ForegroundColor Gray

Write-Host ""
Write-Host "=== Next Steps After Installation ===" -ForegroundColor Yellow
Write-Host "1. Restart PowerShell/Terminal" -ForegroundColor White
Write-Host "2. Run: .\k8s\setup-check.ps1 (to verify installation)" -ForegroundColor White
Write-Host "3. Run: .\k8s\deploy-local.ps1 (to deploy the application)" -ForegroundColor White

Write-Host ""
Write-Host "=== Troubleshooting ===" -ForegroundColor Yellow
Write-Host "If Docker/kubectl commands not found after installation:" -ForegroundColor White
Write-Host "1. Restart PowerShell" -ForegroundColor White
Write-Host "2. Check PATH environment variable" -ForegroundColor White
Write-Host "3. Try running as Administrator" -ForegroundColor White

Write-Host ""
Write-Host "Need help? Check the k8s/README.md file for detailed instructions!" -ForegroundColor Cyan