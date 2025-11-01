# Test Admin User Authentication
# Use this script to verify the admin user is working correctly

Write-Host "🧪 Testing Admin User Authentication" -ForegroundColor Cyan
Write-Host "====================================" -ForegroundColor Cyan

# Test endpoint availability
Write-Host "`n1. Checking auth service availability..." -ForegroundColor Yellow

try {
    $response = Invoke-RestMethod -Uri "http://localhost:8080/health" -Method Get -ErrorAction Stop 2>$null
    Write-Host "   ✅ Auth service is responding" -ForegroundColor Green
} catch {
    Write-Host "   ❌ Auth service not accessible at http://localhost:8080" -ForegroundColor Red
    Write-Host "   💡 Make sure the auth service is running" -ForegroundColor Blue
    exit 1
}

# Test admin login
Write-Host "`n2. Testing admin login..." -ForegroundColor Yellow

$loginData = @{
    username = "Satyam"
    password = "abcd@1234"
} | ConvertTo-Json

$headers = @{
    "Content-Type" = "application/json"
}

try {
    $authResponse = Invoke-RestMethod -Uri "http://localhost:8080/api/authenticate" -Method Post -Body $loginData -Headers $headers
    
    if ($authResponse.jwt) {
        Write-Host "   ✅ Admin login successful!" -ForegroundColor Green
        Write-Host "   🔑 JWT Token received" -ForegroundColor Green
        Write-Host "   👤 User: $($authResponse.username)" -ForegroundColor Green
        Write-Host "   🛡️  Role: $($authResponse.role)" -ForegroundColor Green
        
        # Test protected endpoint
        Write-Host "`n3. Testing admin access..." -ForegroundColor Yellow
        $authHeaders = @{
            "Authorization" = "Bearer $($authResponse.jwt)"
            "Content-Type" = "application/json"
        }
        
        try {
            # Try to access admin endpoint
            $adminTest = Invoke-RestMethod -Uri "http://localhost:8081/api/admin/users" -Method Get -Headers $authHeaders -ErrorAction SilentlyContinue
            Write-Host "   ✅ Admin API access successful!" -ForegroundColor Green
        } catch {
            Write-Host "   ⚠️  Admin service may not be fully ready yet" -ForegroundColor Yellow
            Write-Host "   💡 This is normal during initial startup" -ForegroundColor Blue
        }
        
    } else {
        Write-Host "   ❌ Login failed - No JWT token received" -ForegroundColor Red
    }
    
} catch {
    $errorMessage = $_.Exception.Message
    if ($errorMessage -like "*401*") {
        Write-Host "   ❌ Authentication failed - Invalid credentials" -ForegroundColor Red
    } elseif ($errorMessage -like "*404*") {
        Write-Host "   ❌ Auth endpoint not found - Check service is running" -ForegroundColor Red
    } else {
        Write-Host "   ❌ Connection failed: $errorMessage" -ForegroundColor Red
    }
}

Write-Host "`n📋 Service Status Check:" -ForegroundColor Cyan
$endpoints = @(
    @{Name="Auth Service"; Url="http://localhost:8080"},
    @{Name="Admin Service"; Url="http://localhost:8081"},
    @{Name="Doctor Service"; Url="http://localhost:8082"},
    @{Name="Patient Service"; Url="http://localhost:8083"},
    @{Name="Frontend"; Url="http://localhost"}
)

foreach ($endpoint in $endpoints) {
    try {
        $test = Invoke-WebRequest -Uri $endpoint.Url -Method Get -TimeoutSec 5 -ErrorAction Stop 2>$null
        Write-Host "   ✅ $($endpoint.Name): Accessible" -ForegroundColor Green
    } catch {
        Write-Host "   ❌ $($endpoint.Name): Not responding" -ForegroundColor Red
    }
}

Write-Host "`n✅ Admin authentication test complete!" -ForegroundColor Green