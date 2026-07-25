[CmdletBinding()]
param([switch]$WriteReport)

$ErrorActionPreference = "SilentlyContinue"
$Root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)

function Command-State([string]$Name, [string[]]$VersionArgs = @("--version")) {
    $command = Get-Command $Name -ErrorAction SilentlyContinue
    if (-not $command) { return [ordered]@{ found = $false; version = $null } }
    $version = $null
    try { $version = ((& $Name @VersionArgs 2>$null) | Select-Object -First 1).ToString().Trim() } catch {}
    return [ordered]@{ found = $true; version = $version }
}

function Child-Directory-Names([string]$Path) {
    if (-not (Test-Path $Path)) { return @() }
    return @(Get-ChildItem $Path -Directory -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Name | Sort-Object)
}

$wslDistros = @()
if (Get-Command wsl.exe -ErrorAction SilentlyContinue) {
    try {
        $rawWslDistros = @(& cmd.exe /d /c "wsl.exe --list --quiet 2>nul")
        if ($LASTEXITCODE -eq 0) {
            $wslDistros = @($rawWslDistros | ForEach-Object { ($_ -replace "`0", "").Trim() } | Where-Object { $_ })
        }
    } catch {}
}

$report = [ordered]@{
    schema_version = "1.0"
    generated_at = (Get-Date).ToUniversalTime().ToString("o")
    purpose = "Read-only capability inventory; no credentials or file contents collected"
    commands = [ordered]@{
        git = Command-State "git"
        claude = Command-State "claude"
        node = Command-State "node"
        npm = Command-State "npm"
        python = Command-State "python"
        pi = Command-State "pi"
    }
    wsl = [ordered]@{
        command_available = [bool](Get-Command wsl.exe -ErrorAction SilentlyContinue)
        distributions = $wslDistros
    }
    existing_configuration = [ordered]@{
        claude_directory_exists = Test-Path (Join-Path $HOME ".claude")
        claude_skill_names = Child-Directory-Names (Join-Path $HOME ".claude\skills")
        claude_plugin_names = Child-Directory-Names (Join-Path $HOME ".claude\plugins")
        pi_directory_exists = Test-Path (Join-Path $HOME ".pi")
        pi_skill_names = Child-Directory-Names (Join-Path $HOME ".pi\agent\skills")
    }
    rules = @(
        "Preserve existing Claude settings, skills, plugins, connectors, and browser integration.",
        "Do not overwrite provider authentication or copy credentials.",
        "Install only missing operator-stack components after exact approval."
    )
}

$json = $report | ConvertTo-Json -Depth 10
Write-Output $json
if ($WriteReport) {
    $reportDir = Join-Path $Root "state\reports"
    New-Item -ItemType Directory -Force -Path $reportDir | Out-Null
    Set-Content (Join-Path $reportDir "EXISTING_AI_INVENTORY.json") $json -Encoding UTF8
}
exit 0
