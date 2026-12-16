# Win11-Rice: installs the apps used by this setup via winget.
# Run with: powershell -ExecutionPolicy Bypass -File .\install.ps1

$packages = @(
    "glzr-io.glazewm"                # tiling window manager
    "AmN.yasb"                       # status bar
    "Microsoft.WindowsTerminal"      # terminal
    "Fastfetch-cli.Fastfetch"        # system info
    "aristocratos.btop4win"          # resource monitor
    "DEVCOM.JetBrainsMonoNerdFont"   # font with icons, change it if your configs use another one
)

if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    Write-Host "winget not found. Install 'App Installer' from the Microsoft Store." -ForegroundColor Red
    exit 1
}

$failed = @()

foreach ($id in $packages) {
    # Skip packages that are already installed
    winget list --id $id --exact --accept-source-agreements | Out-Null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "[skip] $id is already installed" -ForegroundColor DarkGray
        continue
    }

    # Ask before installing (default is No)
    $answer = Read-Host "Install $id? [y/N]"
    if ($answer -ne "y") {
        continue
    }

    Write-Host "[install] $id" -ForegroundColor Cyan
    winget install --id $id --exact --source winget --accept-package-agreements --accept-source-agreements
    if ($LASTEXITCODE -ne 0) {
        $failed += $id
    }
}

if ($failed.Count -gt 0) {
    Write-Host "`nFailed: $($failed -join ', ')" -ForegroundColor Red
    exit 1
}

Write-Host "`nAll done. Restart your terminal to refresh PATH." -ForegroundColor Green
