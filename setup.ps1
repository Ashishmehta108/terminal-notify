# Terminal Notify - Quick Setup Script

Write-Host @"

==============================================
   Terminal Notify - Quick Setup
==============================================

"@ -ForegroundColor Cyan

# Check prerequisites
Write-Host "Checking prerequisites..." -ForegroundColor Yellow

# 1. Check Node.js
$nodeVersion = node --version 2>$null
if (!$nodeVersion) {
    Write-Host "❌ Node.js not found! Please install Node.js first." -ForegroundColor Red
    exit 1
}
Write-Host "✅ Node.js: $nodeVersion" -ForegroundColor Green

# 2. Check sound file
$soundPath = ".\sounds\notification.mp3"
if (!(Test-Path $soundPath)) {
    Write-Host "❌ Sound file not found: $soundPath" -ForegroundColor Red
    Write-Host "   Please add your OnePlus notification MP3 to the sounds folder." -ForegroundColor Yellow
    exit 1
}
Write-Host "✅ Sound file found" -ForegroundColor Green

# 3. Check playSound.js
if (!(Test-Path ".\playSound.js")) {
    Write-Host "❌ playSound.js not found!" -ForegroundColor Red
    exit 1
}
Write-Host "✅ playSound.js found" -ForegroundColor Green

# Test sound playback
Write-Host "`nTesting sound playback..." -ForegroundColor Cyan
node playSound.js --test

Start-Sleep -Seconds 2

$response = Read-Host "`nDid you hear the sound? (y/N)"

if ($response -ne 'y' -and $response -ne 'Y') {
    Write-Host "`n⚠️  Sound test failed. Please check:" -ForegroundColor Yellow
    Write-Host "   - System volume is not muted" -ForegroundColor White
    Write-Host "   - Audio drivers are working" -ForegroundColor White
    Write-Host "   - MP3 file is valid" -ForegroundColor White
    exit 1
}

# Install PowerShell hook
Write-Host "`n✅ Sound test passed!" -ForegroundColor Green
Write-Host "`nInstalling PowerShell hook..." -ForegroundColor Cyan

.\hooks\install-profile-hook.ps1

Write-Host "`n==============================================" -ForegroundColor Cyan
Write-Host "          Setup Complete! 🎉                " -ForegroundColor Cyan
Write-Host "==============================================" -ForegroundColor Cyan


Write-Host "`nNext steps:" -ForegroundColor Yellow
Write-Host "  1. Restart your terminal" -ForegroundColor White
Write-Host "  2. Run 'npm install' in any project" -ForegroundColor White
Write-Host "  3. Enjoy your notification sound! 🔔" -ForegroundColor White
```
