# Simple Admin Test Script
Write-Host "Testing Admin Authentication..." -ForegroundColor Green

# Test login
$loginData = @{
    username = "Satyam"
    password = "abcd@1234"
} | ConvertTo-Json

$headers = @{
    "Content-Type" = "application/json"
}

try {
    Write-Host "Attempting login..." -ForegroundColor Yellow
    $response = Invoke-RestMethod -Uri "http://localhost:8080/api/authenticate" -Method Post -Body $loginData -Headers $headers
    
    if ($response.token) {
        Write-Host "SUCCESS: Admin login working!" -ForegroundColor Green
        Write-Host "Role: $($response.role)" -ForegroundColor Green
        Write-Host "JWT Token received: YES" -ForegroundColor Green
        Write-Host "Token: $($response.token.Substring(0,50))..." -ForegroundColor Green
    } else {
        Write-Host "FAILED: No JWT token received" -ForegroundColor Red
        Write-Host "Response: $($response | ConvertTo-Json)" -ForegroundColor Yellow
    }
} catch {
    Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "Check if auth-service is running on port 8080" -ForegroundColor Yellow
}

Write-Host "Test complete." -ForegroundColor Blue