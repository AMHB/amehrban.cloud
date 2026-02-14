# Run this once. You will be prompted for the VPS password: Sullivan198766@ho
# Then the VPS will be configured (nginx, deploy key, site).
$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot
$script = Get-Content -Raw "deploy\vps-setup-with-key.sh"
Write-Host "Connecting to VPS 187.77.96.113 - enter password when prompted." -ForegroundColor Cyan
$script | ssh -o StrictHostKeyChecking=no root@187.77.96.113 "bash -s"
Write-Host "VPS setup finished." -ForegroundColor Green
