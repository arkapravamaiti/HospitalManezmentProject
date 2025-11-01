# Hospital Management System - Start All Services (No Docker)
Write-Host "🏥 Starting Hospital Management System" -ForegroundColor Green
Write-Host "====================================" -ForegroundColor Green

Write-Host "`n📋 Starting services manually..." -ForegroundColor Yellow

# Build all services
Write-Host "`n🔨 Building all services..." -ForegroundColor Yellow

$services = @("auth-service", "admin-service", "doctor-service", "patient-service")
$buildSuccess = $true

foreach($service in $services) {
    Write-Host "Building $service..." -ForegroundColor Cyan
    Push-Location "HospitalMgmt\HospitalMgmt\$service"
    $result = & mvn clean package -DskipTests -q
    if($LASTEXITCODE -ne 0) {
        Write-Host "❌ Build failed for $service" -ForegroundColor Red
        $buildSuccess = $false
    } else {
        Write-Host "✅ $service built successfully" -ForegroundColor Green
    }
    Pop-Location
}

if(-not $buildSuccess) {
    Write-Host "`n❌ Some builds failed. Fix errors and try again." -ForegroundColor Red
    exit 1
}

# Start services
Write-Host "`n🚀 Starting services..." -ForegroundColor Yellow

Write-Host "Starting auth-service on port 8080..." -ForegroundColor Cyan
Start-Process -FilePath "java" -ArgumentList "-jar", "HospitalMgmt\HospitalMgmt\auth-service\target\auth-service-0.0.1-SNAPSHOT.jar", "--spring.profiles.active=standalone", "--server.port=8080" -WindowStyle Normal

Start-Sleep 3

Write-Host "Starting admin-service on port 8081..." -ForegroundColor Cyan  
Start-Process -FilePath "java" -ArgumentList "-jar", "HospitalMgmt\HospitalMgmt\admin-service\target\admin-service-0.0.1-SNAPSHOT.jar", "--spring.profiles.active=standalone", "--server.port=8081" -WindowStyle Normal

Start-Sleep 3

Write-Host "Starting doctor-service on port 8082..." -ForegroundColor Cyan
Start-Process -FilePath "java" -ArgumentList "-jar", "HospitalMgmt\HospitalMgmt\doctor-service\target\doctor-service-0.0.1-SNAPSHOT.jar", "--spring.profiles.active=standalone", "--server.port=8082" -WindowStyle Normal

Start-Sleep 3

Write-Host "Starting patient-service on port 8083..." -ForegroundColor Cyan
Start-Process -FilePath "java" -ArgumentList "-jar", "HospitalMgmt\HospitalMgmt\patient-service\target\patient-service-0.0.1-SNAPSHOT.jar", "--spring.profiles.active=standalone", "--server.port=8083" -WindowStyle Normal

Write-Host "`n⏳ Waiting for all services to start..." -ForegroundColor Yellow
Start-Sleep 30

# Test services
Write-Host "`n🧪 Testing services..." -ForegroundColor Yellow
$ports = @(8080, 8081, 8082, 8083)
$serviceNames = @("auth-service", "admin-service", "doctor-service", "patient-service")

for($i = 0; $i -lt $ports.Length; $i++) {
    try {
        Invoke-RestMethod -Uri "http://localhost:$($ports[$i])/ping" -Method GET -TimeoutSec 5 | Out-Null
        Write-Host "✅ $($serviceNames[$i]) running on port $($ports[$i])" -ForegroundColor Green
    } catch {
        Write-Host "❌ $($serviceNames[$i]) not responding on port $($ports[$i])" -ForegroundColor Red
    }
}

# Test admin user
Write-Host "`n👤 Testing admin user..." -ForegroundColor Yellow
try {
    $loginData = @{ username = "Satyam"; password = "abcd@1234" } | ConvertTo-Json
    $response = Invoke-RestMethod -Uri "http://localhost:8080/api/authenticate" -Method POST -Body $loginData -ContentType "application/json"
    Write-Host "✅ Admin login successful!" -ForegroundColor Green
    Write-Host "Role: $($response.role)" -ForegroundColor Cyan
} catch {
    Write-Host "❌ Admin login failed: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n🎉 System startup complete!" -ForegroundColor Green
Write-Host "`n📊 Service Status:" -ForegroundColor Cyan
Write-Host "• Auth Service: http://localhost:8080" -ForegroundColor White
Write-Host "• Admin Service: http://localhost:8081" -ForegroundColor White  
Write-Host "• Doctor Service: http://localhost:8082" -ForegroundColor White
Write-Host "• Patient Service: http://localhost:8083" -ForegroundColor White
Write-Host "`n🔑 Admin Credentials:" -ForegroundColor Cyan
Write-Host "• Username: Satyam" -ForegroundColor White
Write-Host "• Password: abcd@1234" -ForegroundColor White
Write-Host "• Role: ADMIN" -ForegroundColor White

Write-Host "`n💡 To stop services: Get-Process java | Stop-Process" -ForegroundColor Yellow