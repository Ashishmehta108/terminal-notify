# Uninstallation script for PowerShell profile hook

$profilePath = $PROFILE.CurrentUserAllHosts

Write-Host "`n=== Terminal Notify Hook Uninstaller ===" -ForegroundColor Cyan

if (!(Test-Path $profilePath)) {
    Write-Host "No PowerShell profile found. Nothing to uninstall." -ForegroundColor Yellow
    exit
}

$profileContent = Get-Content $profilePath -Raw

if ($profileContent -notlike "*Terminal Notify Hook*") {
    Write-Host "Terminal Notify hook not found in profile." -ForegroundColor Yellow
    exit
}

Write-Host "Found Terminal Notify hook in: $profilePath" -ForegroundColor Gray

$response = Read-Host "Are you sure you want to uninstall? (y/N)"

if ($response -ne 'y' -and $response -ne 'Y') {
    Write-Host "Uninstallation cancelled." -ForegroundColor Gray
    exit
}

# Remove hook
Write-Host "Removing hook..." -ForegroundColor Yellow
$profileContent = $profileContent -replace '(?s)# ============================================\s*# Terminal Notify Hook.*?Write-Host "✅ Terminal Notify loaded" -ForegroundColor Green\s*', ''

Set-Content -Path $profilePath -Value $profileContent.TrimEnd()

Write-Host "✅ Terminal Notify hook uninstalled successfully!" -ForegroundColor Green
Write-Host "Restart your terminal for changes to take effect." -ForegroundColor Cyan