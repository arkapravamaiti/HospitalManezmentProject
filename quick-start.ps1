# Hospital Management System Startup Script (No Docker Required)
Write-Host "Hospital Management System - Standalone Startup" -ForegroundColor Green
Write-Host "===============================================" -ForegroundColor Green

# Check Java
Write-Host "`nChecking Java..." -ForegroundColor Yellow
try {
    java -version 2>&1 | Out-Null
    Write-Host "Java OK" -ForegroundColor Green
} catch {
    Write-Host "Java not found. Please install Java 17+" -ForegroundColor Red
    exit 1
}

# Add H2 dependency if missing
Write-Host "`nPreparing auth-service..." -ForegroundColor Yellow
$pomPath = "HospitalMgmt\HospitalMgmt\auth-service\pom.xml"
$pomContent = Get-Content $pomPath -Raw

if ($pomContent -notlike "*h2*") {
    Write-Host "Adding H2 database dependency..." -ForegroundColor Yellow
    $h2Dep = "`t`t<dependency>`n`t`t`t<groupId>com.h2database</groupId>`n`t`t`t<artifactId>h2</artifactId>`n`t`t`t<scope>runtime</scope>`n`t`t</dependency>`n`t</dependencies>"
    $pomContent = $pomContent -replace "</dependencies>", $h2Dep
    $pomContent | Out-File $pomPath -Encoding UTF8
    Write-Host "H2 dependency added" -ForegroundColor Green
}

# Build
Write-Host "`nBuilding auth-service..." -ForegroundColor Yellow
Push-Location "HospitalMgmt\HospitalMgmt\auth-service"
mvn clean package -DskipTests -q
Pop-Location
Write-Host "Build complete" -ForegroundColor Green

# Start service
$jarPath = "HospitalMgmt\HospitalMgmt\auth-service\target\auth-service-0.0.1-SNAPSHOT.jar"
Write-Host "`nStarting auth-service..." -ForegroundColor Yellow

Start-Process -FilePath "java" -ArgumentList "-jar", $jarPath, "--spring.profiles.active=standalone" -WindowStyle Normal

Write-Host "Waiting for service to start..." -ForegroundColor Yellow
Start-Sleep 25

# Test and create admin user
try {
    Invoke-RestMethod -Uri "http://localhost:8080/ping" -Method GET -TimeoutSec 5 | Out-Null
    Write-Host "Auth-service is running!" -ForegroundColor Green
    
    # Create admin user
    $adminData = @{
        username = "Satyam"
        password = "abcd@1234"
        role = "ADMIN"
    } | ConvertTo-Json
    
    Invoke-RestMethod -Uri "http://localhost:8080/auth/register" -Method POST -Body $adminData -ContentType "application/json" | Out-Null
    
    Write-Host "`nADMIN USER CREATED SUCCESSFULLY!" -ForegroundColor Green
    Write-Host "Username: Satyam" -ForegroundColor White
    Write-Host "Password: abcd@1234" -ForegroundColor White
    Write-Host "Role: ADMIN" -ForegroundColor White
    Write-Host "`nService running at: http://localhost:8080" -ForegroundColor Cyan
    
} catch {
    Write-Host "Service not responding yet: $($_.Exception.Message)" -ForegroundColor Yellow
    Write-Host "Try running: .\create_admin_user.ps1 in a few minutes" -ForegroundColor Cyan
}

Write-Host "`nStartup complete! Press Ctrl+C to stop service." -ForegroundColor Green