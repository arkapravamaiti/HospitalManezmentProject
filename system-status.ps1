# Hospital Management System Status Checker
# Check the current status of all services and Docker containers

Write-Host "🏥 Hospital Management System - Status Check" -ForegroundColor Cyan
Write-Host "==============================================" -ForegroundColor Cyan

# Check if Docker is available
Write-Host "`n📦 Docker Status:" -ForegroundColor Yellow
try {
    $dockerVersion = docker --version 2>$null
    if ($dockerVersion) {
        Write-Host "   ✅ Docker: $dockerVersion" -ForegroundColor Green
        
        # Check running containers
        Write-Host "`n🐳 Running Containers:" -ForegroundColor Yellow
        $containers = docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}" 2>$null
        if ($containers) {
            $containers | ForEach-Object {
                if ($_ -notmatch "NAMES") {
                    Write-Host "   $($_)" -ForegroundColor Green
                }
            }
        } else {
            Write-Host "   ❌ No containers running" -ForegroundColor Red
        }
        
    } else {
        Write-Host "   ❌ Docker not accessible" -ForegroundColor Red
    }
} catch {
    Write-Host "   ❌ Docker not installed or accessible" -ForegroundColor Red
}

# Check Java services (standalone mode)
Write-Host "`n☕ Java Services (Standalone):" -ForegroundColor Yellow
$javaPorts = @(8080, 8081, 8082, 8083)
$serviceNames = @("Auth Service", "Admin Service", "Doctor Service", "Patient Service")

for ($i = 0; $i -lt $javaPorts.Length; $i++) {
    $port = $javaPorts[$i]
    $serviceName = $serviceNames[$i]
    
    try {
        $connection = Test-NetConnection -ComputerName localhost -Port $port -WarningAction SilentlyContinue
        if ($connection.TcpTestSucceeded) {
            Write-Host "   ✅ ${serviceName}: Running on port $port" -ForegroundColor Green
        } else {
            Write-Host "   ❌ ${serviceName}: Not responding on port $port" -ForegroundColor Red
        }
    } catch {
        Write-Host "   ❌ ${serviceName}: Not accessible on port $port" -ForegroundColor Red
    }
}

# Check frontend
Write-Host "`n🌐 Frontend Status:" -ForegroundColor Yellow
try {
    $frontendTest = Test-NetConnection -ComputerName localhost -Port 80 -WarningAction SilentlyContinue
    if ($frontendTest.TcpTestSucceeded) {
        Write-Host "   ✅ Frontend: Accessible on http://localhost" -ForegroundColor Green
    } else {
        Write-Host "   ❌ Frontend: Not accessible on port 80" -ForegroundColor Red
    }
} catch {
    Write-Host "   ❌ Frontend: Connection failed" -ForegroundColor Red
}

# Check database connections
Write-Host "`n🗄️  Database Status:" -ForegroundColor Yellow

# Check PostgreSQL (Docker mode)
try {
    $postgresTest = Test-NetConnection -ComputerName localhost -Port 5432 -WarningAction SilentlyContinue
    if ($postgresTest.TcpTestSucceeded) {
        Write-Host "   ✅ PostgreSQL: Running on port 5432" -ForegroundColor Green
    } else {
        Write-Host "   ❌ PostgreSQL: Not accessible (using H2 in-memory)" -ForegroundColor Yellow
    }
} catch {
    Write-Host "   ❌ PostgreSQL: Not running (using H2 in-memory)" -ForegroundColor Yellow
}

# Admin user status
Write-Host "`n👤 Admin User Status:" -ForegroundColor Yellow
try {
    # Quick test of auth endpoint
    $loginTest = @{
        username = "Satyam"
        password = "abcd@1234"
    } | ConvertTo-Json
    
    $headers = @{ "Content-Type" = "application/json" }
    $authResponse = Invoke-RestMethod -Uri "http://localhost:8080/api/authenticate" -Method Post -Body $loginTest -Headers $headers -TimeoutSec 10
    
    if ($authResponse.jwt) {
        Write-Host "   ✅ Admin user 'Satyam' authentication: Working" -ForegroundColor Green
        Write-Host "   🛡️  Role: $($authResponse.role)" -ForegroundColor Green
    }
} catch {
    Write-Host "   ❌ Admin authentication: Failed or service not ready" -ForegroundColor Red
}

# System recommendations
Write-Host "`n💡 System Recommendations:" -ForegroundColor Cyan

$authRunning = (Test-NetConnection -ComputerName localhost -Port 8080 -WarningAction SilentlyContinue).TcpTestSucceeded
$dockerAvailable = $false
try { $dockerAvailable = $null -ne (docker --version 2>$null) } catch { }

if (-not $dockerAvailable -and -not $authRunning) {
    Write-Host "   🚀 To start the system:" -ForegroundColor Blue
    Write-Host "      Option 1 (Standalone): .\start-all-services.ps1" -ForegroundColor Blue
    Write-Host "      Option 2 (Docker): Install Docker Engine CE first" -ForegroundColor Blue
} elseif ($dockerAvailable -and -not $authRunning) {
    Write-Host "   🐳 Docker is available - run: .\run-docker-system.ps1" -ForegroundColor Blue
} elseif ($authRunning) {
    Write-Host "   ✅ System is running! Test with: .\test-admin-authentication.ps1" -ForegroundColor Blue
}

Write-Host "`n📋 Quick Actions:" -ForegroundColor Cyan
Write-Host "   🔧 Install Docker: .\docker-setup-guide.ps1" -ForegroundColor Blue
Write-Host "   🏃 Start services: .\start-all-services.ps1" -ForegroundColor Blue
Write-Host "   🐳 Run Docker: .\run-docker-system.ps1" -ForegroundColor Blue
Write-Host "   🧪 Test admin: .\test-admin-authentication.ps1" -ForegroundColor Blue

Write-Host "`n✅ Status check complete!" -ForegroundColor Green