# Installation script for PowerShell profile hook

$profilePath = $PROFILE.CurrentUserAllHosts

Write-Host "`n=== Terminal Notify Hook Installer ===" -ForegroundColor Cyan
Write-Host "Profile location: $profilePath`n" -ForegroundColor Gray
$hookCode = @'

# ============================================
# Terminal Notify Hook - Auto-play sound after commands
# ============================================

function Invoke-TerminalNotify {
    param(
        [string]$Command,
        [int]$ExitCode
    )

    # Only notify on success
    if ($ExitCode -ne 0) {
        return
    }

    $basePath  = "$env:USERPROFILE\terminal-notify"
    $soundPath = Join-Path $basePath "sounds\notification.mp3"
    $scriptPath = Join-Path $basePath "playSound.js"

    if (!(Test-Path $soundPath) -or !(Test-Path $scriptPath)) {
        return
    }

    # Fire-and-forget (NO terminal blocking)
    Start-Process `
        -WindowStyle Hidden `
        -FilePath "node" `
        -ArgumentList "`"$scriptPath`" `"$soundPath`"" `
        -ErrorAction SilentlyContinue
}

# ---- npm wrapper ----
function npm {
    $cmd = Get-Command npm.cmd -ErrorAction SilentlyContinue
    if (!$cmd) { return }

    & $cmd @args
    $code = $LASTEXITCODE

    if ($args.Count -gt 0 -and $args[0] -in @("install","i","ci")) {
        Invoke-TerminalNotify "npm install" $code
    }
}

# ---- yarn wrapper ----
function yarn {
    $cmd = Get-Command yarn.cmd -ErrorAction SilentlyContinue
    if (!$cmd) { return }

    & $cmd @args
    $code = $LASTEXITCODE

    if ($args.Count -gt 0 -and $args[0] -in @("install","add")) {
        Invoke-TerminalNotify "yarn install" $code
    }
}

# ---- pnpm wrapper ----
function pnpm {
    $cmd = Get-Command pnpm.cmd -ErrorAction SilentlyContinue
    if (!$cmd) { return }

    & $cmd @args
    $code = $LASTEXITCODE

    if ($args.Count -gt 0 -and $args[0] -in @("install","i","add")) {
        Invoke-TerminalNotify "pnpm install" $code
    }
}

Write-Host "Terminal Notify loaded" -ForegroundColor Green

'@


# Check if profile exists
if (!(Test-Path $profilePath)) {
    Write-Host "Creating new PowerShell profile..." -ForegroundColor Yellow
    New-Item -Path $profilePath -ItemType File -Force | Out-Null
    Write-Host "✅ Profile created at: $profilePath" -ForegroundColor Green
}

# Check if hook already exists
$profileContent = Get-Content $profilePath -Raw -ErrorAction SilentlyContinue

if ($profileContent -like "*Terminal Notify Hook*") {
    Write-Host "⚠️  Terminal Notify hook already installed!" -ForegroundColor Yellow
    $response = Read-Host "Do you want to reinstall it? (y/N)"
    
    if ($response -ne 'y' -and $response -ne 'Y') {
        Write-Host "Installation cancelled." -ForegroundColor Gray
        exit
    }
    
    # Remove old hook
    Write-Host "Removing old hook..." -ForegroundColor Yellow
    $profileContent = $profileContent -replace '(?s)# ============================================\s*# Terminal Notify Hook.*?Write-Host "✅ Terminal Notify loaded" -ForegroundColor Green\s*', ''
    Set-Content -Path $profilePath -Value $profileContent.TrimEnd()
}

# Add hook to profile
Write-Host "`nInstalling hook..." -ForegroundColor Cyan
Add-Content -Path $profilePath -Value "`n$hookCode"

Write-Host "`n✅ Terminal Notify hook installed successfully!" -ForegroundColor Green
Write-Host "`nNext steps:" -ForegroundColor Cyan
Write-Host "  1. Restart your terminal OR run: . `$PROFILE" -ForegroundColor White
Write-Host "  2. Test with: npm install (in any project directory)" -ForegroundColor White
Write-Host "`nTo uninstall, edit: $profilePath" -ForegroundColor Gray