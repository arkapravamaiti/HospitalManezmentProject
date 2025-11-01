# Step 1: Define variables
$MavenVersion = "3.9.4"
$DownloadUrl = "https://dlcdn.apache.org/maven/maven-3/$MavenVersion/binaries/apache-maven-$MavenVersion-bin.zip"
$DownloadPath = "$env:USERPROFILE\Downloads\apache-maven-$MavenVersion-bin.zip"
$ExtractPath = "$env:USERPROFILE\Downloads\apache-maven-$MavenVersion"

# Step 2: Download Maven zip
Write-Host "Downloading Apache Maven $MavenVersion..."
Invoke-WebRequest -Uri $DownloadUrl -OutFile $DownloadPath

# Step 3: Extract the zip
Write-Host "Extracting Maven..."
Expand-Archive -Path $DownloadPath -DestinationPath "$env:USERPROFILE\Downloads" -Force

# Step 4: Add Maven to the system PATH permanently
Write-Host "Adding Maven to Windows PATH..."
$MavenBin = "$ExtractPath\bin"
# Get current PATH from system environment variables
$CurrentPath = [Environment]::GetEnvironmentVariable("Path", [EnvironmentVariableTarget]::Machine)

if ($CurrentPath -notlike "*$MavenBin*") {
    [Environment]::SetEnvironmentVariable("Path", "$CurrentPath;$MavenBin", [EnvironmentVariableTarget]::Machine)
    Write-Host "Maven path added successfully. You may need to restart PowerShell or CMD."
} else {
    Write-Host "Maven path is already in PATH."
}

# Step 5: Verify installation (after restarting terminal)
Write-Host "Verify Maven installation after restarting terminal:"
Write-Host "Run: mvn -v"
# End of script