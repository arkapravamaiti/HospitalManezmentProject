# Simple PowerShell script to start Hospital Management System without Docker
Write-Host "🏥 Hospital Management System - Standalone Startup" -ForegroundColor Green
Write-Host "=================================================" -ForegroundColor Green

# Step 1: Check Java
Write-Host "`n📋 Checking Java..." -ForegroundColor Yellow
try {
    $javaVersion = java -version 2>&1 | Select-String "version" | Select-Object -First 1
    Write-Host "✅ $javaVersion" -ForegroundColor Green
} catch {
    Write-Host "❌ Java not found. Please install Java 17+" -ForegroundColor Red
    exit 1
}

# Step 2: Add H2 dependency to POM if not present
Write-Host "`n🔧 Preparing auth-service..." -ForegroundColor Yellow
$pomPath = "HospitalMgmt\HospitalMgmt\auth-service\pom.xml"
$pomContent = Get-Content $pomPath -Raw

if ($pomContent -notlike "*h2*") {
    Write-Host "Adding H2 database dependency..." -ForegroundColor Yellow
    # Simple replacement - add H2 dependency before closing </dependencies>
    $h2Dep = "`t`t<dependency>`n`t`t`t<groupId>com.h2database</groupId>`n`t`t`t<artifactId>h2</artifactId>`n`t`t`t<scope>runtime</scope>`n`t`t</dependency>`n`t</dependencies>"
    $pomContent = $pomContent -replace "</dependencies>", $h2Dep
    $pomContent | Out-File $pomPath -Encoding UTF8
    Write-Host "✅ H2 dependency added" -ForegroundColor Green
} else {
    Write-Host "✅ H2 dependency already present" -ForegroundColor Green
}

# Step 3: Build the service
Write-Host "`n🔨 Building auth-service..." -ForegroundColor Yellow
Push-Location "HospitalMgmt\HospitalMgmt\auth-service"
& mvn clean package -DskipTests -q
$buildResult = $LASTEXITCODE
Pop-Location

if ($buildResult -ne 0) {
    Write-Host "❌ Build failed" -ForegroundColor Red
    exit 1
}

Write-Host "✅ Build successful" -ForegroundColor Green

# Step 4: Start the service
$jarPath = "HospitalMgmt\HospitalMgmt\auth-service\target\auth-service-0.0.1-SNAPSHOT.jar"

if (Test-Path $jarPath) {
    Write-Host "`n🚀 Starting auth-service..." -ForegroundColor Yellow
    Write-Host "Using H2 in-memory database (no PostgreSQL required)" -ForegroundColor Cyan
    
    # Start service in background
    $process = Start-Process -FilePath "java" -ArgumentList "-jar", $jarPath, "--spring.profiles.active=standalone" -PassThru -WindowStyle Normal
    
    Write-Host "⏳ Waiting for service to start..." -ForegroundColor Yellow
    Start-Sleep 25
    
    # Check if service is running
    try {
        Invoke-RestMethod -Uri "http://localhost:8080/ping" -Method GET -TimeoutSec 5 | Out-Null
        Write-Host "✅ Auth-service is running on http://localhost:8080" -ForegroundColor Green
        
        # Create admin user
        Write-Host "`n👤 Creating admin user..." -ForegroundColor Yellow
        $adminData = @{
            username = "Satyam"
            password = "abcd@1234"
            role = "ADMIN"
        }
        
        $jsonData = $adminData | ConvertTo-Json
        $response = Invoke-RestMethod -Uri "http://localhost:8080/auth/register" -Method POST -Body $jsonData -ContentType "application/json"
        
        Write-Host "✅ Admin user created successfully!" -ForegroundColor Green
        Write-Host "`n🔑 Admin Login Credentials:" -ForegroundColor Cyan
        Write-Host "   Username: Satyam" -ForegroundColor White
        Write-Host "   Password: abcd@1234" -ForegroundColor White
        Write-Host "   Role: ADMIN" -ForegroundColor White
        Write-Host "`n🌐 Service URL: http://localhost:8080" -ForegroundColor Cyan
        
    } catch {
        Write-Host "⚠️  Service may be starting slowly. Error: $($_.Exception.Message)" -ForegroundColor Yellow
        Write-Host "`n💡 Manual commands to try:" -ForegroundColor Cyan
        Write-Host "   1. Test service: Invoke-RestMethod http://localhost:8080/ping" -ForegroundColor White
        Write-Host "   2. Create admin: .\create_admin_user.ps1" -ForegroundColor White
    }
} else {
    Write-Host "❌ JAR file not found: $jarPath" -ForegroundColor Red
}

Write-Host "`n✨ Startup complete! Press Ctrl+C to stop the service." -ForegroundColor Green