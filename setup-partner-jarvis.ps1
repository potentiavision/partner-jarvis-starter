[CmdletBinding()]
param(
    [switch]$NonInteractive,
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $Root

function Write-Step([string]$Message) { Write-Host "`n==> $Message" -ForegroundColor Cyan }
function Get-Required([string]$Prompt, [string]$Default = "") {
    if ($NonInteractive) { return $Default }
    do { $value = Read-Host $Prompt } while ([string]::IsNullOrWhiteSpace($value))
    return $value.Trim()
}

Write-Host "Partner Jarvis Starter" -ForegroundColor Green
Write-Host "Local setup only. No messages, credentials, production access, or autonomous external actions."

Write-Step "Preflight"
$git = Get-Command git -ErrorAction SilentlyContinue
$claude = Get-Command claude -ErrorAction SilentlyContinue
Write-Host ("Git: " + $(if ($git) { "found" } else { "not found (install manually before using Git workflows)" }))
Write-Host ("Claude: " + $(if ($claude) { "found" } else { "not found (install manually from Anthropic documentation)" }))
if ($DryRun) {
    Write-Host "Dry run complete; no files changed." -ForegroundColor Yellow
    exit 0
}

$profilePath = Join-Path $Root "config/operator_profile.json"
if (-not (Test-Path $profilePath)) {
    Write-Step "Create operator profile"
    if ($NonInteractive) {
        Copy-Item "config/operator_profile.template.json" $profilePath
        Write-Host "Created template profile. Fill REQUIRED fields before operational use."
    } else {
        $name = Get-Required "Your name"
        $business = Get-Required "Business name"
        $role = Get-Required "Your role"
        $longGoal = Get-Required "What should this system ultimately help you accomplish?"
        $priority = Get-Required "What is your most important priority right now?"
        $done = Get-Required "What would make this setup useful in the next 30 days?"
        $profile = Get-Content "config/operator_profile.template.json" -Raw | ConvertFrom-Json
        $profile.operator.name = $name
        $profile.operator.business_name = $business
        $profile.operator.role = $role
        $profile.goals.long_term_goal = $longGoal
        $profile.goals.current_priority = $priority
        $profile.goals.definition_of_done = $done
        $profile.onboarding.completed = $true
        $profile.onboarding.updated_at = (Get-Date).ToUniversalTime().ToString("o")
        $profile | ConvertTo-Json -Depth 10 | Set-Content $profilePath -Encoding UTF8
    }
} else {
    Write-Host "Existing operator profile preserved."
}

Write-Step "Initialize continuity"
$timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss K"
$stateFiles = @{
    "state/SESSION_STATE.md" = @"
# Session State

- Active goal: Read from `config/operator_profile.json`
- Current focus: Complete onboarding and choose the first real workflow
- Current blocker: None recorded
- Exact next action: Start Claude here and ask it to run the project-bootstrap skill
- Last verified: $(Get-Date -Format "yyyy-MM-dd HH:mm:ss K")
"@
    "state/DECISIONS.md" = "# Decisions`n`nDurable architectural and operating decisions only.`n"
    "state/ACTION_LOG.md" = "# Action Log`n`n- $timestamp - Local starter initialized; no external actions performed.`n"
}
foreach ($item in $stateFiles.GetEnumerator()) {
    $path = Join-Path $Root $item.Key
    if (-not (Test-Path $path)) { Set-Content $path $item.Value -Encoding UTF8 }
}

Write-Step "Verify setup"
& (Join-Path $Root "scripts/verify-setup.ps1")
if ($LASTEXITCODE -ne 0) { throw "Verification failed. Review state/reports/SETUP_REPORT.json." }

Write-Host "`nSetup complete." -ForegroundColor Green
Write-Host "Next: run 'claude' here, then say: Read CLAUDE.md and run the project-bootstrap skill."
