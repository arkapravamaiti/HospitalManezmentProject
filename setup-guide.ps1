# Hospital Management System - Complete Setup Guide
# This script provides a complete deployment guide for your Hospital Management System

Write-Host "🏥 Hospital Management System - Complete Setup Guide" -ForegroundColor Cyan
Write-Host "======================================================" -ForegroundColor Cyan

Write-Host "`nThis system includes:" -ForegroundColor Yellow
Write-Host "  • 4 Java Spring Boot microservices (Auth, Admin, Doctor, Patient)" -ForegroundColor White
Write-Host "  • React frontend with Nginx proxy" -ForegroundColor White
Write-Host "  • PostgreSQL database (Docker) or H2 database (Standalone)" -ForegroundColor White
Write-Host "  • Pre-configured admin user: Username=Satyam, Password=abcd@1234" -ForegroundColor White

Write-Host "`n🚀 DEPLOYMENT OPTIONS:" -ForegroundColor Cyan

Write-Host "`n1️⃣  DOCKER ENGINE CE DEPLOYMENT (Recommended)" -ForegroundColor Green
Write-Host "   Pros: Full orchestration, production-like, PostgreSQL database" -ForegroundColor White
Write-Host "   Prerequisites: Docker Engine CE installation" -ForegroundColor White
Write-Host "`n   Steps:" -ForegroundColor Yellow
Write-Host "   a) Install Docker Engine CE:" -ForegroundColor White
Write-Host "      .\docker-setup-guide.ps1" -ForegroundColor Blue
Write-Host "   b) Deploy system:" -ForegroundColor White  
Write-Host "      .\run-docker-system.ps1" -ForegroundColor Blue
Write-Host "   c) Test admin user:" -ForegroundColor White
Write-Host "      .\test-admin-authentication.ps1" -ForegroundColor Blue

Write-Host "`n2️⃣  STANDALONE DEPLOYMENT (Quick Start)" -ForegroundColor Green
Write-Host "   Pros: No Docker required, faster startup, H2 in-memory database" -ForegroundColor White
Write-Host "   Cons: Manual service management, development-only database" -ForegroundColor White
Write-Host "`n   Steps:" -ForegroundColor Yellow
Write-Host "   a) Start all services:" -ForegroundColor White
Write-Host "      .\start-all-services.ps1" -ForegroundColor Blue
Write-Host "   b) Test admin user:" -ForegroundColor White
Write-Host "      .\test-admin-authentication.ps1" -ForegroundColor Blue

Write-Host "`n🔧 UTILITY SCRIPTS:" -ForegroundColor Cyan
Write-Host "   📊 system-status.ps1        - Check all services status" -ForegroundColor Blue
Write-Host "   🐳 docker-setup-guide.ps1   - Docker Engine CE installation guide" -ForegroundColor Blue
Write-Host "   🚀 run-docker-system.ps1    - Deploy with Docker Compose" -ForegroundColor Blue
Write-Host "   🏃 start-all-services.ps1   - Start services in standalone mode" -ForegroundColor Blue
Write-Host "   🧪 test-admin-authentication.ps1 - Test admin user login" -ForegroundColor Blue
Write-Host "   👤 create_admin_user.ps1    - Create admin user manually" -ForegroundColor Blue

Write-Host "`n🌐 ACCESS POINTS (Once Running):" -ForegroundColor Cyan
Write-Host "   Frontend:      http://localhost" -ForegroundColor Green
Write-Host "   Auth API:      http://localhost:8080" -ForegroundColor Green  
Write-Host "   Admin API:     http://localhost:8081" -ForegroundColor Green
Write-Host "   Doctor API:    http://localhost:8082" -ForegroundColor Green
Write-Host "   Patient API:   http://localhost:8083" -ForegroundColor Green
Write-Host "   H2 Console:    http://localhost:8080/h2-console (Standalone mode)" -ForegroundColor Green

Write-Host "`n👤 DEFAULT ADMIN CREDENTIALS:" -ForegroundColor Cyan
Write-Host "   Username: Satyam" -ForegroundColor Green
Write-Host "   Password: abcd@1234" -ForegroundColor Green
Write-Host "   Role: ADMIN" -ForegroundColor Green

Write-Host "`n🔍 TROUBLESHOOTING:" -ForegroundColor Cyan
Write-Host "   • Run .\system-status.ps1 to check service status" -ForegroundColor White
Write-Host "   • Port conflicts: Check if ports 8080-8083, 80, 5432 are free" -ForegroundColor White
Write-Host "   • Authentication issues: Ensure auth-service is running first" -ForegroundColor White
Write-Host "   • Database issues: H2 console at /h2-console (standalone mode)" -ForegroundColor White
Write-Host "   • Docker issues: Check Docker Engine CE installation" -ForegroundColor White

Write-Host "`n🎯 QUICK START RECOMMENDATION:" -ForegroundColor Cyan
if (Get-Command docker -ErrorAction SilentlyContinue) {
    Write-Host "   ✅ Docker detected - Run: .\run-docker-system.ps1" -ForegroundColor Green
} else {
    Write-Host "   🏃 No Docker detected - Run: .\start-all-services.ps1" -ForegroundColor Green
    Write-Host "   💡 Or install Docker first: .\docker-setup-guide.ps1" -ForegroundColor Blue
}

Write-Host "`n📋 What would you like to do?" -ForegroundColor Yellow
Write-Host "   1. Check current system status" -ForegroundColor White
Write-Host "   2. Start standalone system" -ForegroundColor White
Write-Host "   3. Install Docker Engine CE" -ForegroundColor White
Write-Host "   4. Deploy with Docker" -ForegroundColor White
Write-Host "   5. Test admin authentication" -ForegroundColor White

$choice = Read-Host "`nEnter your choice (1-5)"

switch ($choice) {
    "1" { 
        Write-Host "`n🔍 Running system status check..." -ForegroundColor Yellow
        .\system-status.ps1 
    }
    "2" { 
        Write-Host "`n🏃 Starting standalone system..." -ForegroundColor Yellow
        .\start-all-services.ps1 
    }
    "3" { 
        Write-Host "`n🐳 Opening Docker installation guide..." -ForegroundColor Yellow
        .\docker-setup-guide.ps1 
    }
    "4" { 
        Write-Host "`n🚀 Deploying with Docker..." -ForegroundColor Yellow
        .\run-docker-system.ps1 
    }
    "5" { 
        Write-Host "`n🧪 Testing admin authentication..." -ForegroundColor Yellow
        .\test-admin-authentication.ps1 
    }
    default { 
        Write-Host "`n💡 Run any script directly: .\[script-name].ps1" -ForegroundColor Blue
    }
}

Write-Host "`n✅ Setup guide complete!" -ForegroundColor Green