[CmdletBinding()]
param([switch]$Apply)

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $Root
$PiVersion = "0.82.0"

Write-Host "Partner Operator - Native Windows Pi Path" -ForegroundColor Green
Write-Host "This path does not enable WSL, change Windows features, or require a planned restart."
Write-Host "Focusa remains pending because native Windows Focusa parity is not verified."

& (Join-Path $Root "scripts/inventory-existing-ai.ps1") -WriteReport | Write-Output

$node = Get-Command node -ErrorAction SilentlyContinue
$npm = Get-Command npm -ErrorAction SilentlyContinue
if (-not $node -or -not $npm) {
    Write-Host "Node and npm are required. No installation was attempted." -ForegroundColor Red
    if ($Apply) { exit 2 }
    exit 0
}
$nodeVersion = (& node -p "process.versions.node").Trim()
$parts = $nodeVersion.Split(".")
$nodeSupported = ([int]$parts[0] -gt 22) -or ([int]$parts[0] -eq 22 -and [int]$parts[1] -ge 19)
if (-not $nodeSupported) {
    Write-Host "Node $nodeVersion is below Pi's minimum 22.19.0. No installation was attempted." -ForegroundColor Red
    if ($Apply) { exit 2 }
    exit 0
}

Write-Host "`nPlanned changes:"
Write-Host "- Install @earendil-works/pi-coding-agent@$PiVersion globally with npm"
Write-Host "- Create ~/.pi/agent if missing"
Write-Host "- Install generic global AGENTS.md, backing up a different existing copy"
Write-Host "- Initialize only missing repository-local state files"
Write-Host "- Run heartbeat and runtime verification"
Write-Host "No credentials, provider login, external action, WSL feature, or Focusa installation."

if (-not $Apply) {
    Write-Host "`nPreview complete. Run with -Apply only after operator approval." -ForegroundColor Yellow
    exit 0
}

& npm install --global "@earendil-works/pi-coding-agent@$PiVersion"
if ($LASTEXITCODE -ne 0) { throw "Pi npm installation failed." }

$piAgentDir = Join-Path $HOME ".pi\agent"
New-Item -ItemType Directory -Force -Path $piAgentDir | Out-Null
$sourceAgents = Join-Path $Root "AGENTS.md"
$targetAgents = Join-Path $piAgentDir "AGENTS.md"
if (Test-Path $targetAgents) {
    $same = (Get-FileHash $sourceAgents).Hash -eq (Get-FileHash $targetAgents).Hash
    if (-not $same) {
        $backup = "$targetAgents.backup.$(Get-Date -Format 'yyyyMMdd-HHmmss')"
        Copy-Item $targetAgents $backup
        Copy-Item $sourceAgents $targetAgents -Force
        Write-Host "Existing global AGENTS.md backed up to $backup"
    }
} else {
    Copy-Item $sourceAgents $targetAgents
}

& python (Join-Path $Root "scripts/initialize-state.py")
if ($LASTEXITCODE -ne 0) { throw "State initialization failed." }
& python (Join-Path $Root "scripts/operator_heartbeat.py") | Out-Null
if ($LASTEXITCODE -ne 0) { throw "Heartbeat failed." }
& python (Join-Path $Root "scripts/verify-full-stack.py")
if ($LASTEXITCODE -ne 0) { throw "Runtime verification failed." }

Write-Host "`nNative Pi setup complete without WSL or a planned restart." -ForegroundColor Green
Write-Host "Next: .\scripts\start-native-operator.ps1"
