[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
Set-Location $Root

if (-not (Get-Command pi -ErrorAction SilentlyContinue)) {
    Write-Host "Pi is missing. Run setup-native-pi.ps1 -Apply after approval." -ForegroundColor Red
    exit 1
}

& python (Join-Path $Root "scripts/operator_heartbeat.py") | Out-Null
if ($LASTEXITCODE -ne 0) { throw "Heartbeat failed." }

Write-Host "Starting Pi natively on Windows in $Root"
Write-Host "Authenticate only with the partner's own provider through Pi's /login flow."
& pi
exit $LASTEXITCODE
