# PowerShell script to start services manually without Docker
Write-Host "🏥 Starting Hospital Management Services (No Docker Required)" -ForegroundColor Green

Write-Host "📋 Checking system requirements..." -ForegroundColor Yellow

# Check Java
try {
    $javaVersion = java -version 2>&1 | Select-String "version" | Select-Object -First 1
    Write-Host "✅ Java found: $javaVersion" -ForegroundColor Green
} catch {
    Write-Host "❌ Java not found. Please install Java 17+" -ForegroundColor Red
    exit 1
}

# Create in-memory H2 setup - no PostgreSQL needed
Write-Host "🗄️  Using H2 in-memory database (no PostgreSQL installation required)" -ForegroundColor Green

# Add H2 dependency to auth-service POM
Write-Host "🔧 Adding H2 database dependency..." -ForegroundColor Yellow
$pomPath = "HospitalMgmt\HospitalMgmt\auth-service\pom.xml"
$pomContent = Get-Content $pomPath -Raw

if ($pomContent -notmatch "h2") {
    Write-Host "Adding H2 dependency to POM..." -ForegroundColor Yellow
    $h2Dependency = @"
		<dependency>
			<groupId>com.h2database</groupId>
			<artifactId>h2</artifactId>
			<scope>runtime</scope>
		</dependency>
"@
    $pomContent = $pomContent -replace "(\s*</dependencies>)", "`n$h2Dependency`n`$1"
    $pomContent | Set-Content $pomPath -Encoding UTF8
    Write-Host "✅ H2 dependency added" -ForegroundColor Green
}

# Build auth-service
Write-Host "🔨 Building auth-service..." -ForegroundColor Yellow
Set-Location "HospitalMgmt\HospitalMgmt\auth-service"
mvn clean package -DskipTests
Set-Location "..\..\..\"

$authServicePath = "HospitalMgmt\HospitalMgmt\auth-service\target\auth-service-0.0.1-SNAPSHOT.jar"

if (Test-Path $authServicePath) {
    # Start auth-service with H2 database
    Write-Host "🚀 Starting auth-service with H2 database..." -ForegroundColor Green
    
    $authProcess = Start-Process -FilePath "java" -ArgumentList @(
        "-jar", $authServicePath,
        "--spring.profiles.active=standalone",
        "--server.port=8080"
    ) -PassThru -WindowStyle Normal
    
    Write-Host "⏳ Waiting for auth-service to start (30 seconds)..." -ForegroundColor Yellow
    Start-Sleep 30
    
    # Test if service is running
    $maxRetries = 3
    $retryCount = 0
    $serviceRunning = $false
    
    while ($retryCount -lt $maxRetries -and -not $serviceRunning) {
        try {
            $null = Invoke-RestMethod -Uri "http://localhost:8080/ping" -Method GET -TimeoutSec 5
            Write-Host "✅ Auth-service is running on port 8080!" -ForegroundColor Green
            $serviceRunning = $true
            
            # Create admin user
            Start-Sleep 2
            Write-Host "👤 Creating admin user 'Satyam'..." -ForegroundColor Green
            $adminUser = @{
                username = "Satyam"
                password = "abcd@1234"
                role = "ADMIN"
            } | ConvertTo-Json
            
            try {
                $null = Invoke-RestMethod -Uri "http://localhost:8080/auth/register" -Method POST -Body $adminUser -ContentType "application/json"
                Write-Host "✅ Admin user 'Satyam' created successfully!" -ForegroundColor Green
                Write-Host "🔑 Login credentials:" -ForegroundColor Cyan
                Write-Host "   Username: Satyam" -ForegroundColor White
                Write-Host "   Password: abcd@1234" -ForegroundColor White
                Write-Host "   Role: ADMIN" -ForegroundColor White
            } catch {
                Write-Host "⚠️  Admin user creation failed: $($_.Exception.Message)" -ForegroundColor Yellow
                Write-Host "💡 You can create it manually using the SQL command shown earlier" -ForegroundColor Cyan
            }
            
        } catch {
            $retryCount++
            Write-Host "⏳ Service not ready yet, retrying... ($retryCount/$maxRetries)" -ForegroundColor Yellow
            Start-Sleep 10
        }
    }
    
    if (-not $serviceRunning) {
        Write-Host "❌ Auth-service failed to start. Check the console for errors." -ForegroundColor Red
        Write-Host "💡 Try running: java -jar $authServicePath --spring.profiles.active=standalone" -ForegroundColor Cyan
    }
} else {
    Write-Host "❌ Auth-service JAR not found after build." -ForegroundColor Red
}

Read-Host "Press Enter to continue"
