# Hospital Management System - Full Docker Deployment
# Run this script AFTER Docker Engine CE is installed and working

Write-Host "🏥 Hospital Management System - Docker Deployment" -ForegroundColor Cyan
Write-Host "=================================================" -ForegroundColor Cyan

# Check if Docker is accessible
Write-Host "`n1. Checking Docker availability..." -ForegroundColor Yellow
try {
    $dockerVersion = docker --version 2>$null
    if ($dockerVersion) {
        Write-Host "   ✅ Docker found: $dockerVersion" -ForegroundColor Green
    } else {
        Write-Host "   ❌ Docker not accessible. Please install Docker Engine CE first." -ForegroundColor Red
        Write-Host "   📋 Run: .\docker-setup-guide.ps1 for installation instructions" -ForegroundColor Blue
        exit 1
    }
} catch {
    Write-Host "   ❌ Docker not accessible. Please install Docker Engine CE first." -ForegroundColor Red
    Write-Host "   📋 Run: .\docker-setup-guide.ps1 for installation instructions" -ForegroundColor Blue
    exit 1
}

# Check if post.env exists
Write-Host "`n2. Checking environment configuration..." -ForegroundColor Yellow
if (Test-Path "post.env") {
    Write-Host "   ✅ Environment file found" -ForegroundColor Green
} else {
    Write-Host "   ❌ post.env file not found. Creating default..." -ForegroundColor Red
    @"
POSTGRES_DB=hospital_db
POSTGRES_USER=postgres
POSTGRES_PASSWORD=postgres123
SPRING_DATASOURCE_URL=jdbc:postgresql://postgres:5432/hospital_db
SPRING_DATASOURCE_USERNAME=postgres
SPRING_DATASOURCE_PASSWORD=postgres123
"@ | Out-File -FilePath "post.env" -Encoding UTF8
    Write-Host "   ✅ Created default post.env" -ForegroundColor Green
}

# Build and run the system
Write-Host "`n3. Starting Docker Compose deployment..." -ForegroundColor Yellow
Write-Host "   📦 This will build all services and start the system" -ForegroundColor Blue
Write-Host "   ⏱️  Initial build may take 5-10 minutes..." -ForegroundColor Blue

docker compose down 2>$null  # Clean up any existing containers
docker compose up -d --build

# Wait for services to start
Write-Host "`n4. Waiting for services to initialize..." -ForegroundColor Yellow
Start-Sleep -Seconds 30

# Check service status
Write-Host "`n5. Checking service status..." -ForegroundColor Yellow
$services = @("postgres_db", "auth-service", "admin-service", "doctor-service", "patient-service", "hospital-frontend")

foreach ($service in $services) {
    $status = docker ps --filter "name=$service" --format "table {{.Names}}\t{{.Status}}" 2>$null
    if ($status -and $status -notmatch "NAMES") {
        Write-Host "   ✅ ${service}: Running" -ForegroundColor Green
    } else {
        Write-Host "   ❌ ${service}: Not running" -ForegroundColor Red
    }
}

Write-Host "`n🎯 System Access Points:" -ForegroundColor Cyan
Write-Host "   🌐 Frontend: http://localhost" -ForegroundColor Green
Write-Host "   🔐 Auth API: http://localhost:8080" -ForegroundColor Green
Write-Host "   👨‍💼 Admin API: http://localhost:8081" -ForegroundColor Green
Write-Host "   👨‍⚕️ Doctor API: http://localhost:8082" -ForegroundColor Green
Write-Host "   🏥 Patient API: http://localhost:8083" -ForegroundColor Green

Write-Host "`n👤 Default Admin User:" -ForegroundColor Cyan
Write-Host "   Username: Satyam" -ForegroundColor Green
Write-Host "   Password: abcd@1234" -ForegroundColor Green
Write-Host "   Role: ADMIN" -ForegroundColor Green

Write-Host "`n🔧 Management Commands:" -ForegroundColor Cyan
Write-Host "   View logs: docker compose logs -f [service-name]" -ForegroundColor Blue
Write-Host "   Stop system: docker compose down" -ForegroundColor Blue
Write-Host "   Restart: docker compose restart [service-name]" -ForegroundColor Blue

Write-Host "`n✅ Docker deployment complete!" -ForegroundColor Green