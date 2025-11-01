# PowerShell script to create admin user
Write-Host "Creating admin user 'Satyam'..." -ForegroundColor Green

$adminUser = @{
    username = "Satyam"
    password = "abcd@1234"
    role = "ADMIN"
} | ConvertTo-Json

try {
    # Try to authenticate with existing admin user first
    $loginData = @{ username = "Satyam"; password = "abcd@1234" } | ConvertTo-Json
    $loginResponse = Invoke-RestMethod -Uri "http://localhost:8080/api/authenticate" -Method POST -Body $loginData -ContentType "application/json"
    Write-Host "✅ Admin user already exists and login works!" -ForegroundColor Green
    Write-Host "JWT Token: $($loginResponse.token.Substring(0,50))..." -ForegroundColor Cyan
    Write-Host "Role: $($loginResponse.role)" -ForegroundColor Yellow
} catch {
    # If login fails, try to register
    try {
        $response = Invoke-RestMethod -Uri "http://localhost:8080/api/register" -Method POST -Body $adminUser -ContentType "application/json"
        Write-Host "✅ Admin user created successfully!" -ForegroundColor Green
        Write-Host "Response: $response" -ForegroundColor Yellow
    } catch {
        Write-Host "❌ Error creating admin user: $($_.Exception.Message)" -ForegroundColor Red
        Write-Host "Make sure the auth-service is running on port 8080" -ForegroundColor Yellow
    }
}

Read-Host "Press Enter to continue"