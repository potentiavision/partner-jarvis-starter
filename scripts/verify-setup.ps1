[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$required = @(
    "README.md",
    "CLAUDE.md",
    "config/operator_profile.json",
    "state/SESSION_STATE.md",
    "state/DECISIONS.md",
    "state/ACTION_LOG.md",
    ".claude/skills/safe-operator/SKILL.md",
    ".claude/skills/session-continuity/SKILL.md",
    ".claude/skills/project-bootstrap/SKILL.md"
)

$checks = @()
foreach ($relative in $required) {
    $exists = Test-Path (Join-Path $Root $relative)
    $checks += [ordered]@{ path = $relative; exists = $exists }
}

$profileValid = $false
$profileComplete = $false
try {
    $profile = Get-Content (Join-Path $Root "config/operator_profile.json") -Raw | ConvertFrom-Json
    $profileValid = $null -ne $profile.authority -and $profile.authority.external_actions_require_approval -eq $true
    $profileComplete = $profile.onboarding.completed -eq $true
} catch {}

$ok = ($checks | Where-Object { -not $_.exists }).Count -eq 0 -and $profileValid
$report = [ordered]@{
    schema_version = "1.0"
    generated_at = (Get-Date).ToUniversalTime().ToString("o")
    setup_ok = $ok
    onboarding_complete = $profileComplete
    safety_policy_valid = $profileValid
    checks = $checks
    limitations = @(
        "No autonomous external actions are configured.",
        "Windows execution must be tested on the partner laptop.",
        "Business-specific workflows require operator onboarding."
    )
}
$reportPath = Join-Path $Root "state/reports/SETUP_REPORT.json"
$report | ConvertTo-Json -Depth 10 | Set-Content $reportPath -Encoding UTF8

if ($ok) {
    Write-Host "PASS: starter structure and approval policy verified." -ForegroundColor Green
    if (-not $profileComplete) { Write-Host "NOTICE: onboarding profile still contains placeholders." -ForegroundColor Yellow }
    exit 0
}
Write-Host "FAIL: setup is incomplete. See $reportPath" -ForegroundColor Red
exit 1
