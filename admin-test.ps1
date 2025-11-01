Write-Host "Testing Admin User Creation" -ForegroundColor Green
Write-Host "=============================" -ForegroundColor Green

# Start service
Write-Host "`nStarting auth-service..." -ForegroundColor Yellow
Start-Process -FilePath "java" -ArgumentList "-jar", "HospitalMgmt\HospitalMgmt\auth-service\target\auth-service-0.0.1-SNAPSHOT.jar", "--spring.profiles.active=standalone" -WindowStyle Normal

# Wait for startup
Write-Host "Waiting for service to start..." -ForegroundColor Yellow
Start-Sleep 20

# Test service
try {
    $ping = Invoke-RestMethod -Uri "http://localhost:8080/ping" -Method GET -TimeoutSec 5
    Write-Host "Service is running: $ping" -ForegroundColor Green
    
    # Test admin login
    $loginData = @{ username = "Satyam"; password = "abcd@1234" } | ConvertTo-Json
    $loginResponse = Invoke-RestMethod -Uri "http://localhost:8080/auth/login" -Method POST -Body $loginData -ContentType "application/json"
    
    Write-Host "`nSUCCESS! Admin user login works!" -ForegroundColor Green
    Write-Host "Token received: $($loginResponse.token.Substring(0,50))..." -ForegroundColor Cyan
    Write-Host "`nAdmin Credentials:" -ForegroundColor Green
    Write-Host "Username: Satyam" -ForegroundColor White
    Write-Host "Password: abcd@1234" -ForegroundColor White
    Write-Host "Role: ADMIN" -ForegroundColor White
    
} catch {
    Write-Host "Test failed: $($_.Exception.Message)" -ForegroundColor Yellow
}