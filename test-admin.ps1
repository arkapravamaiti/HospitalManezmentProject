# Simple admin user test script
Write-Host "Testing admin user creation and login..." -ForegroundColor Green

# Start service in background and keep it running
Write-Host "Starting auth-service..." -ForegroundColor Yellow
$process = Start-Process -FilePath "java" -ArgumentList "-jar", "HospitalMgmt\HospitalMgmt\auth-service\target\auth-service-0.0.1-SNAPSHOT.jar", "--spring.profiles.active=standalone" -PassThru

# Wait for startup
Write-Host "Waiting for service to initialize..." -ForegroundColor Yellow
Start-Sleep 20

# Test service
try {
    $pingResult = Invoke-RestMethod -Uri "http://localhost:8080/ping" -Method GET -TimeoutSec 5
    Write-Host "✅ Service is running: $pingResult" -ForegroundColor Green
    
    # Try to login with admin user (the AdminUserInitializer should have created it)
    Write-Host "Testing admin login..." -ForegroundColor Yellow
    $loginData = @{
        username = "Satyam"
        password = "abcd@1234"
    } | ConvertTo-Json
    
    $loginResponse = Invoke-RestMethod -Uri "http://localhost:8080/auth/login" -Method POST -Body $loginData -ContentType "application/json"
    
    Write-Host "🎉 SUCCESS! Admin user login works!" -ForegroundColor Green
    Write-Host "JWT Token received (first 50 chars): $($loginResponse.token.Substring(0,50))..." -ForegroundColor Cyan
    Write-Host "" -ForegroundColor White
    Write-Host "🔑 Your Admin Credentials:" -ForegroundColor Green
    Write-Host "   Username: Satyam" -ForegroundColor White
    Write-Host "   Password: abcd@1234" -ForegroundColor White
    Write-Host "   Role: ADMIN" -ForegroundColor White
    Write-Host "" -ForegroundColor White
    Write-Host "🌐 Services available:" -ForegroundColor Green
    Write-Host "   Auth API: http://localhost:8080" -ForegroundColor White
    Write-Host "   H2 Console: http://localhost:8080/h2-console" -ForegroundColor White
    Write-Host "" -ForegroundColor White
    Write-Host "✨ Admin user creation completed successfully!" -ForegroundColor Green
    
} catch {
    Write-Host "⚠️  Service test failed: $($_.Exception.Message)" -ForegroundColor Yellow
    Write-Host "The service may still be starting up..." -ForegroundColor Cyan
}

Write-Host "" -ForegroundColor White
Write-Host "💡 To stop the service later, run: Get-Process java | Stop-Process" -ForegroundColor Cyan
Write-Host "Press any key to exit this script (service will keep running)..." -ForegroundColor Yellow
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")