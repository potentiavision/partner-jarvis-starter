[CmdletBinding()]
param(
    [switch]$Apply,
    [switch]$InstallWsl,
    [switch]$IncludeFocusaEvaluation
)

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $Root

Write-Host "Partner Full Operator Setup" -ForegroundColor Green
Write-Host "Architecture: Windows host + WSL2 Ubuntu + Pi + optional Focusa evaluation"
Write-Host "This script never copies Joshua data, authenticates accounts, or enables outbound actions."

Write-Host "`nInspecting existing AI tools without reading credentials or file contents..."
& (Join-Path $Root "scripts/inventory-existing-ai.ps1") -WriteReport | Write-Output

$wsl = Get-Command wsl.exe -ErrorAction SilentlyContinue
if (-not $wsl) {
    Write-Host "wsl.exe is unavailable on this Windows installation." -ForegroundColor Yellow
    Write-Host "Update to a supported Windows 10/11 release and follow Microsoft's official WSL installation instructions."
    Write-Host "Do not run copied DISM commands or third-party installers without operator review."
    if ($Apply) { exit 2 }
    exit 0
}

# Route native stderr through cmd.exe so Windows PowerShell 5.1 does not convert
# "WSL is not installed" into a terminating NativeCommandError under Stop mode.
$rawDistros = @(& cmd.exe /d /c "wsl.exe --list --quiet 2>nul")
$wslListExit = $LASTEXITCODE
$distros = @($rawDistros | ForEach-Object { ($_ -replace "`0", "").Trim() } | Where-Object { $_ })
$ubuntuDistro = $distros | Where-Object { $_ -eq "Ubuntu" -or $_ -like "Ubuntu-*" } | Select-Object -First 1
if ($wslListExit -ne 0 -or -not $ubuntuDistro) {
    Write-Host "Ubuntu WSL distribution was not found." -ForegroundColor Yellow
    if ($Apply -and $InstallWsl) {
        & cmd.exe /d /c "wsl.exe --install -d Ubuntu"
        if ($LASTEXITCODE -ne 0) { throw "Windows did not complete the WSL/Ubuntu installation command." }
        Write-Host "Complete Ubuntu's first-launch user setup, then rerun this script."
        exit 0
    }
    Write-Host "After approval, rerun with -Apply -InstallWsl."
    exit 0
}

$wslRoot = (& wsl.exe -d $ubuntuDistro -- wslpath -a "$Root").Trim()
if ([string]::IsNullOrWhiteSpace($wslRoot)) { throw "Could not resolve repository path inside WSL." }

$args = @("--dry-run")
if ($Apply) { $args = @("--apply") }
if ($IncludeFocusaEvaluation) { $args += "--with-focusa-eval" }
$argLine = $args -join " "
$command = "cd '$wslRoot' && bash scripts/bootstrap-wsl.sh $argLine"

Write-Host "`nWSL repository: $wslRoot"
Write-Host "Running bootstrap mode: $argLine"
& wsl.exe -d $ubuntuDistro -- bash -lc $command
if ($LASTEXITCODE -ne 0) { throw "WSL bootstrap failed with exit code $LASTEXITCODE." }

if (-not $Apply) {
    Write-Host "`nPreview complete. No installation was requested." -ForegroundColor Yellow
    Write-Host "After reviewing licensing and installation changes, run:"
    Write-Host ".\setup-full-operator.ps1 -Apply -IncludeFocusaEvaluation"
    exit 0
}

Write-Host "`nBase installation complete." -ForegroundColor Green
Write-Host "Next: open Ubuntu and run: cd '$wslRoot' && ./scripts/start-operator.sh"
Write-Host "Authenticate Pi/Claude only with the partner's own provider account when prompted."
