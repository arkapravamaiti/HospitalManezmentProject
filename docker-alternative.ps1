# Complete Hospital Management System Startup (Docker Alternative)
Write-Host "🐳 Hospital Management System - Full Stack Startup" -ForegroundColor Blue
Write-Host "==================================================" -ForegroundColor Blue
Write-Host "(Running without Docker - Standalone Mode)" -ForegroundColor Cyan

# Stop any existing services
Write-Host "`n🛑 Stopping existing services..." -ForegroundColor Yellow
Get-Process java -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep 3

# Build all services 
Write-Host "`n🔨 Building all services..." -ForegroundColor Yellow
$services = @("auth-service", "admin-service", "doctor-service", "patient-service")

foreach($service in $services) {
    Write-Host "Building $service..." -ForegroundColor Cyan
    Push-Location "HospitalMgmt\HospitalMgmt\$service"
    & mvn clean package -DskipTests -q
    if($LASTEXITCODE -eq 0) {
        Write-Host "✅ $service" -ForegroundColor Green
    } else {
        Write-Host "❌ $service failed" -ForegroundColor Red
    }
    Pop-Location
}

# Start services with proper startup order
Write-Host "`n🚀 Starting services in order..." -ForegroundColor Yellow

# 1. Start auth-service first (other services depend on it)
Write-Host "Starting auth-service (port 8080)..." -ForegroundColor Cyan
Start-Process -FilePath "java" -ArgumentList "-jar", "HospitalMgmt\HospitalMgmt\auth-service\target\auth-service-0.0.1-SNAPSHOT.jar", "--spring.profiles.active=standalone" -WindowStyle Normal

Start-Sleep 8

# 2. Start other backend services
Write-Host "Starting admin-service (port 8081)..." -ForegroundColor Cyan
Start-Process -FilePath "java" -ArgumentList "-jar", "HospitalMgmt\HospitalMgmt\admin-service\target\admin-service-0.0.1-SNAPSHOT.jar", "--spring.profiles.active=standalone", "--server.port=8081" -WindowStyle Normal

Start-Sleep 3

Write-Host "Starting doctor-service (port 8082)..." -ForegroundColor Cyan  
Start-Process -FilePath "java" -ArgumentList "-jar", "HospitalMgmt\HospitalMgmt\doctor-service\target\doctor-service-0.0.1-SNAPSHOT.jar", "--spring.profiles.active=standalone", "--server.port=8082" -WindowStyle Normal

Start-Sleep 3

Write-Host "Starting patient-service (port 8083)..." -ForegroundColor Cyan
Start-Process -FilePath "java" -ArgumentList "-jar", "HospitalMgmt\HospitalMgmt\patient-service\target\patient-service-0.0.1-SNAPSHOT.jar", "--spring.profiles.active=standalone", "--server.port=8083" -WindowStyle Normal

# 3. Start frontend (if available)
if(Test-Path "hospital-frontend\build" -PathType Container) {
    Write-Host "Starting frontend server..." -ForegroundColor Cyan
    Push-Location "hospital-frontend"
    Start-Process -FilePath "npx" -ArgumentList "serve", "-s", "build", "-l", "3000" -WindowStyle Normal
    Pop-Location
} else {
    Write-Host "⚠️  Frontend build not found. Run 'npm run build' in hospital-frontend folder." -ForegroundColor Yellow
}

# Wait for services to fully start
Write-Host "`n⏳ Waiting for all services to initialize..." -ForegroundColor Yellow
Start-Sleep 25

# Health check all services
Write-Host "`n🏥 Health Check - Testing All Services..." -ForegroundColor Green
Write-Host "=" * 50 -ForegroundColor Green

$serviceTests = @(
    @{Name="Auth Service"; Port=8080; Path="/ping"}
    @{Name="Admin Service"; Port=8081; Path="/ping"} 
    @{Name="Doctor Service"; Port=8082; Path="/ping"}
    @{Name="Patient Service"; Port=8083; Path="/ping"}
)

$runningServices = 0

foreach($test in $serviceTests) {
    try {
        $response = Invoke-RestMethod -Uri "http://localhost:$($test.Port)$($test.Path)" -Method GET -TimeoutSec 5
        Write-Host "✅ $($test.Name) - Port $($test.Port)" -ForegroundColor Green
        $runningServices++
    } catch {
        Write-Host "❌ $($test.Name) - Port $($test.Port) - Not responding" -ForegroundColor Red
    }
}

# Test admin functionality
Write-Host "`n👑 Testing Admin User..." -ForegroundColor Magenta
try {
    $adminLogin = @{ username = "Satyam"; password = "abcd@1234" } | ConvertTo-Json
    $adminResponse = Invoke-RestMethod -Uri "http://localhost:8080/api/authenticate" -Method POST -Body $adminLogin -ContentType "application/json"
    Write-Host "✅ Admin Authentication Successful!" -ForegroundColor Green
    Write-Host "   Role: $($adminResponse.role)" -ForegroundColor Cyan
    Write-Host "   JWT Token: $($adminResponse.token.Substring(0,30))..." -ForegroundColor Gray
} catch {
    Write-Host "❌ Admin authentication failed: $($_.Exception.Message)" -ForegroundColor Red
}

# Final status report
Write-Host "`n🎉 HOSPITAL MANAGEMENT SYSTEM STATUS" -ForegroundColor Blue
Write-Host "=" * 50 -ForegroundColor Blue
Write-Host "Running Services: $runningServices/4" -ForegroundColor $(if($runningServices -eq 4){"Green"}else{"Yellow"})

Write-Host "`n🌐 Service URLs:" -ForegroundColor Cyan
Write-Host "• Authentication API: http://localhost:8080" -ForegroundColor White
Write-Host "• Admin API: http://localhost:8081" -ForegroundColor White
Write-Host "• Doctor API: http://localhost:8082" -ForegroundColor White  
Write-Host "• Patient API: http://localhost:8083" -ForegroundColor White
Write-Host "• H2 Database Console: http://localhost:8080/h2-console" -ForegroundColor White

Write-Host "`n🔐 Admin Credentials:" -ForegroundColor Cyan
Write-Host "• Username: Satyam" -ForegroundColor White
Write-Host "• Password: abcd@1234" -ForegroundColor White
Write-Host "• Role: ADMIN" -ForegroundColor White

Write-Host "`n💡 Management Commands:" -ForegroundColor Yellow
Write-Host "• Stop all services: Get-Process java | Stop-Process" -ForegroundColor Gray
Write-Host "• View running processes: Get-Process java" -ForegroundColor Gray
Write-Host "• Test admin login: .\create_admin_user.ps1" -ForegroundColor Gray

if($runningServices -eq 4) {
    Write-Host "`n🚀 All systems operational! Hospital Management System is ready!" -ForegroundColor Green
} else {
    Write-Host "`n⚠️  Some services may still be starting. Wait 30 seconds and test again." -ForegroundColor Yellow
}