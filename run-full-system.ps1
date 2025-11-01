# Hospital Management System - Full Startup
Write-Host "Hospital Management System - Starting All Services" -ForegroundColor Green
Write-Host "=================================================" -ForegroundColor Green

# Stop existing services
Write-Host "Stopping existing services..." -ForegroundColor Yellow
Get-Process java -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep 3

# Build all services
Write-Host "Building all services..." -ForegroundColor Yellow
$services = @("auth-service", "admin-service", "doctor-service", "patient-service")

foreach($service in $services) {
    Write-Host "Building $service..." -ForegroundColor Cyan
    Push-Location "HospitalMgmt\HospitalMgmt\$service"
    mvn clean package -DskipTests -q
    Pop-Location
    Write-Host "$service build complete" -ForegroundColor Green
}

# Start services
Write-Host "Starting all services..." -ForegroundColor Yellow

Write-Host "Starting auth-service on port 8080..." -ForegroundColor Cyan
Start-Process -FilePath "java" -ArgumentList "-jar", "HospitalMgmt\HospitalMgmt\auth-service\target\auth-service-0.0.1-SNAPSHOT.jar", "--spring.profiles.active=standalone" -WindowStyle Normal
Start-Sleep 8

Write-Host "Starting admin-service on port 8081..." -ForegroundColor Cyan
Start-Process -FilePath "java" -ArgumentList "-jar", "HospitalMgmt\HospitalMgmt\admin-service\target\admin-service-0.0.1-SNAPSHOT.jar", "--spring.profiles.active=standalone", "--server.port=8081" -WindowStyle Normal
Start-Sleep 3

Write-Host "Starting doctor-service on port 8082..." -ForegroundColor Cyan
Start-Process -FilePath "java" -ArgumentList "-jar", "HospitalMgmt\HospitalMgmt\doctor-service\target\doctor-service-0.0.1-SNAPSHOT.jar", "--spring.profiles.active=standalone", "--server.port=8082" -WindowStyle Normal
Start-Sleep 3

Write-Host "Starting patient-service on port 8083..." -ForegroundColor Cyan
Start-Process -FilePath "java" -ArgumentList "-jar", "HospitalMgmt\HospitalMgmt\patient-service\target\patient-service-0.0.1-SNAPSHOT.jar", "--spring.profiles.active=standalone", "--server.port=8083" -WindowStyle Normal

Write-Host "Waiting for services to start..." -ForegroundColor Yellow
Start-Sleep 25

# Test all services
Write-Host "Testing all services..." -ForegroundColor Green

$ports = @(8080, 8081, 8082, 8083)
$names = @("auth-service", "admin-service", "doctor-service", "patient-service")
$running = 0

for($i = 0; $i -lt $ports.Length; $i++) {
    try {
        Invoke-RestMethod -Uri "http://localhost:$($ports[$i])/ping" -Method GET -TimeoutSec 5 | Out-Null
        Write-Host "SUCCESS: $($names[$i]) running on port $($ports[$i])" -ForegroundColor Green
        $running++
    } catch {
        Write-Host "FAILED: $($names[$i]) not responding on port $($ports[$i])" -ForegroundColor Red
    }
}

# Test admin user
Write-Host "Testing admin user..." -ForegroundColor Yellow
try {
    $loginData = @{ username = "Satyam"; password = "abcd@1234" } | ConvertTo-Json
    $response = Invoke-RestMethod -Uri "http://localhost:8080/api/authenticate" -Method POST -Body $loginData -ContentType "application/json"
    Write-Host "SUCCESS: Admin login works! Role: $($response.role)" -ForegroundColor Green
} catch {
    Write-Host "FAILED: Admin login failed" -ForegroundColor Red
}

Write-Host "`nSYSTEM STATUS:" -ForegroundColor Blue
Write-Host "Services running: $running/4" -ForegroundColor $(if($running -eq 4){"Green"}else{"Yellow"})
Write-Host "`nService URLs:" -ForegroundColor Cyan
Write-Host "Auth API: http://localhost:8080" -ForegroundColor White
Write-Host "Admin API: http://localhost:8081" -ForegroundColor White
Write-Host "Doctor API: http://localhost:8082" -ForegroundColor White
Write-Host "Patient API: http://localhost:8083" -ForegroundColor White
Write-Host "`nAdmin Credentials:" -ForegroundColor Cyan
Write-Host "Username: Satyam" -ForegroundColor White
Write-Host "Password: abcd@1234" -ForegroundColor White
Write-Host "Role: ADMIN" -ForegroundColor White

if($running -eq 4) {
    Write-Host "`nAll systems ready! Hospital Management System is operational!" -ForegroundColor Green
} else {
    Write-Host "`nSome services may still be starting. Wait and try again." -ForegroundColor Yellow
}