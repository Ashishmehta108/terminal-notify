# Installation script for PowerShell profile hook

$profilePath = $PROFILE.CurrentUserAllHosts

# Header
Write-Host ""
Write-Host "  +-----------------------------------------+" -ForegroundColor Cyan
Write-Host "  |     Terminal Notify Hook Installer      |" -ForegroundColor Cyan
Write-Host "  +-----------------------------------------+" -ForegroundColor Cyan
Write-Host ""
Write-Host "  Profile: " -ForegroundColor DarkGray -NoNewline
Write-Host "$profilePath" -ForegroundColor White
Write-Host ""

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

Write-Host "[Terminal Notify] " -ForegroundColor Cyan -NoNewline
Write-Host "Hook loaded" -ForegroundColor Green

'@


# Check if profile exists
if (!(Test-Path $profilePath)) {
    Write-Host "  [*] Creating new PowerShell profile..." -ForegroundColor Yellow
    New-Item -Path $profilePath -ItemType File -Force | Out-Null
    Write-Host "  [+] Profile created" -ForegroundColor Green
    Write-Host ""
}

# Check if hook already exists
$profileContent = Get-Content $profilePath -Raw -ErrorAction SilentlyContinue

if ($profileContent -like "*Terminal Notify Hook*") {
    Write-Host "  [!] Terminal Notify hook is already installed" -ForegroundColor Yellow
    Write-Host ""
    $response = Read-Host "      Reinstall? (y/N)"
    
    if ($response -ne 'y' -and $response -ne 'Y') {
        Write-Host ""
        Write-Host "  [x] Installation cancelled" -ForegroundColor DarkGray
        Write-Host ""
        exit
    }
    
    # Remove old hook
    Write-Host ""
    Write-Host "  [-] Removing existing hook..." -ForegroundColor Yellow
    $profileContent = $profileContent -replace '(?s)# ============================================\s*# Terminal Notify Hook.*?Write-Host "\[Terminal Notify\] " -ForegroundColor Cyan -NoNewline\s*Write-Host "Hook loaded" -ForegroundColor Green\s*', ''
    Set-Content -Path $profilePath -Value $profileContent.TrimEnd()
}

# Add hook to profile
Write-Host "  [*] Installing hook..." -ForegroundColor Cyan
Add-Content -Path $profilePath -Value "`n$hookCode"

Write-Host ""
Write-Host "  +-----------------------------------------+" -ForegroundColor Green
Write-Host "  |        Installation Complete            |" -ForegroundColor Green
Write-Host "  +-----------------------------------------+" -ForegroundColor Green
Write-Host ""
Write-Host "  Next Steps:" -ForegroundColor White
Write-Host "  -------------------------------------------" -ForegroundColor DarkGray
Write-Host "  1. Restart your terminal" -ForegroundColor Gray
Write-Host "     " -NoNewline
Write-Host "OR run: " -ForegroundColor DarkGray -NoNewline
Write-Host ". `$PROFILE" -ForegroundColor Cyan
Write-Host ""
Write-Host "  2. Test with any install command:" -ForegroundColor Gray
Write-Host "     " -NoNewline
Write-Host "npm install" -ForegroundColor Cyan -NoNewline
Write-Host " | " -ForegroundColor DarkGray -NoNewline
Write-Host "yarn install" -ForegroundColor Cyan -NoNewline
Write-Host " | " -ForegroundColor DarkGray -NoNewline
Write-Host "pnpm install" -ForegroundColor Cyan
Write-Host ""
Write-Host "  To uninstall: " -ForegroundColor DarkGray -NoNewline
Write-Host ".\hooks\uninstall.ps1" -ForegroundColor Gray
Write-Host ""