# Setup Verification Script

Write-Host "=== Verifying Kubernetes Setup ===" -ForegroundColor Green
Write-Host ""

$allGood = $true

# Check Docker
Write-Host "Checking Docker..." -ForegroundColor Yellow
try {
    $dockerVersion = docker --version 2>$null
    if ($dockerVersion) {
        Write-Host "✓ Docker: $dockerVersion" -ForegroundColor Green
        
        # Check if Docker is running
        $dockerInfo = docker info 2>$null
        if ($dockerInfo) {
            Write-Host "✓ Docker daemon is running" -ForegroundColor Green
        } else {
            Write-Host "✗ Docker daemon is not running" -ForegroundColor Red
            Write-Host "  Start Docker Desktop" -ForegroundColor Yellow
            $allGood = $false
        }
    } else {
        Write-Host "✗ Docker not found" -ForegroundColor Red
        $allGood = $false
    }
} catch {
    Write-Host "✗ Docker not available" -ForegroundColor Red
    $allGood = $false
}

Write-Host ""

# Check kubectl
Write-Host "Checking kubectl..." -ForegroundColor Yellow
try {
    $kubectlVersion = kubectl version --client --short 2>$null
    if ($kubectlVersion) {
        Write-Host "✓ kubectl: $kubectlVersion" -ForegroundColor Green
    } else {
        Write-Host "✗ kubectl not found" -ForegroundColor Red
        $allGood = $false
    }
} catch {
    Write-Host "✗ kubectl not available" -ForegroundColor Red
    $allGood = $false
}

Write-Host ""

# Check Kubernetes cluster
Write-Host "Checking Kubernetes cluster..." -ForegroundColor Yellow
try {
    $nodes = kubectl get nodes --no-headers 2>$null
    if ($nodes) {
        Write-Host "✓ Kubernetes cluster is accessible" -ForegroundColor Green
        Write-Host "Available nodes:" -ForegroundColor Cyan
        kubectl get nodes
    } else {
        Write-Host "✗ Cannot connect to Kubernetes cluster" -ForegroundColor Red
        Write-Host "  Make sure Kubernetes is enabled in Docker Desktop" -ForegroundColor Yellow
        $allGood = $false
    }
} catch {
    Write-Host "✗ Kubernetes cluster not accessible" -ForegroundColor Red
    $allGood = $false
}

Write-Host ""

# Check Docker images
Write-Host "Checking Docker images..." -ForegroundColor Yellow
$requiredImages = @(
    "completeproject-auth-service:latest",
    "completeproject-admin-service:latest",
    "completeproject-doctor-service:latest", 
    "completeproject-patient-service:latest",
    "completeproject-hospital-frontend:latest"
)

$missingImages = @()
foreach ($image in $requiredImages) {
    try {
        $imageExists = docker images -q $image 2>$null
        if ($imageExists) {
            Write-Host "✓ Found: $image" -ForegroundColor Green
        } else {
            Write-Host "✗ Missing: $image" -ForegroundColor Red
            $missingImages += $image
        }
    } catch {
        Write-Host "✗ Cannot check: $image" -ForegroundColor Red
        $missingImages += $image
    }
}

Write-Host ""

# Summary
if ($allGood -and $missingImages.Count -eq 0) {
    Write-Host "=== ALL CHECKS PASSED! ===" -ForegroundColor Green
    Write-Host "You're ready to deploy to Kubernetes!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Next step: Run .\k8s\deploy-local.ps1" -ForegroundColor Cyan
} else {
    Write-Host "=== SETUP INCOMPLETE ===" -ForegroundColor Red
    Write-Host ""
    
    if (-not $allGood) {
        Write-Host "Missing prerequisites:" -ForegroundColor Yellow
        Write-Host "- Run .\k8s\setup-prerequisites.ps1 for installation guide" -ForegroundColor White
    }
    
    if ($missingImages.Count -gt 0) {
        Write-Host "Missing Docker images:" -ForegroundColor Yellow
        Write-Host "- Run: docker compose build" -ForegroundColor White
        Write-Host "- Or run: docker compose up -d --build" -ForegroundColor White
    }
}

Write-Host ""