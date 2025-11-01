# Docker Engine CE Installation Script for Windows
Write-Host "Docker Engine CE Setup for Hospital Management System" -ForegroundColor Blue
Write-Host "====================================================" -ForegroundColor Blue

Write-Host "`nOption 1: Install Docker Engine CE via Chocolatey" -ForegroundColor Green
Write-Host "Run these commands as Administrator:" -ForegroundColor Yellow
Write-Host "1. Install Chocolatey (if not installed):" -ForegroundColor Cyan
Write-Host '   Set-ExecutionPolicy Bypass -Scope Process -Force; [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072; iex ((New-Object System.Net.WebClient).DownloadString("https://community.chocolatey.org/install.ps1"))'
Write-Host "2. Install Docker Engine:" -ForegroundColor Cyan
Write-Host "   choco install docker-engine -y"
Write-Host "3. Start Docker service:" -ForegroundColor Cyan
Write-Host "   Start-Service docker"

Write-Host "`nOption 2: Manual Docker Engine Installation" -ForegroundColor Green
Write-Host "1. Download Docker Engine from: https://download.docker.com/win/static/stable/x86_64/" -ForegroundColor Yellow
Write-Host "2. Extract to C:\docker\" -ForegroundColor Yellow
Write-Host "3. Add C:\docker to your PATH environment variable" -ForegroundColor Yellow
Write-Host "4. Run: dockerd --register-service" -ForegroundColor Yellow
Write-Host "5. Start: Start-Service docker" -ForegroundColor Yellow

Write-Host "`nOption 3: Use WSL2 with Docker" -ForegroundColor Green
Write-Host "1. Install WSL2: wsl --install" -ForegroundColor Yellow
Write-Host "2. Install Docker in WSL2" -ForegroundColor Yellow
Write-Host "3. Access via: wsl docker ..." -ForegroundColor Yellow

Write-Host "`nOnce Docker is installed, run:" -ForegroundColor Magenta
Write-Host "docker compose up -d" -ForegroundColor White

Write-Host "`nCurrent Status: Docker not accessible" -ForegroundColor Red
Write-Host "Recommendation: Continue with standalone mode until Docker is setup" -ForegroundColor Cyan