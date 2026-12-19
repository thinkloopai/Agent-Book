# Agent Book installer (Windows PowerShell)
# Usage:
#   powershell -ExecutionPolicy Bypass -File install.ps1                      (asks which roles)
#   powershell -ExecutionPolicy Bypass -File install.ps1 -Roles developer,tester
param([string[]]$Roles)
$ErrorActionPreference = "Stop"
# "-File install.ps1 -Roles a,b" passes "a,b" as ONE string: split it.
if ($Roles) { $Roles = @($Roles | ForEach-Object { $_ -split "," } | ForEach-Object { $_.Trim() } | Where-Object { $_ }) }

# ---- Edit these when you add packs (keep in sync with .claude-plugin/marketplace.json) ----
$Repo        = "thinkloopai/Agent-Book"
$Marketplace = "agent-book"
$Mandatory   = @("core", "ponytail", "caveman", "token-optimizer", "open-code-review", "graphify", "archify", "archify-pr")
$DeveloperSkills = @("composition-patterns", "deploy-to-vercel", "react-best-practices", "react-native-skills", "react-view-transitions", "vercel-optimize", "writing-guidelines")   # third-party, one plugin per skill
$MandatoryTools = @("rtk")   # programs, not plugins: installed below
$Optional    = [ordered]@{
    "designer"  = "UI review, UI UX Pro Max, accessibility, design handoff"
    "developer" = "Code review, library docs connector, React / Vercel skills"
    "tester"    = "Test plans, bug reports"
    "security"  = "Secure code review, authorized pen testing"
}
# -------------------------------------------------------------------------------------------

if (-not (Get-Command claude -ErrorAction SilentlyContinue)) {
    Write-Host "Claude Code is not installed. Install it first: https://claude.com/claude-code" -ForegroundColor Red
    exit 1
}

Write-Host "Adding the company Agent Book ($Repo)..."
claude plugin marketplace add $Repo
claude plugin marketplace update $Marketplace

# Updates are offered, not forced: the core pack asks the employee once a day ("Update your skills now?").
# Background auto-update is therefore turned OFF, so nothing updates without their yes.
$SettingsPath = Join-Path $HOME ".claude\settings.json"
$settings = if (Test-Path $SettingsPath) { Get-Content $SettingsPath -Raw | ConvertFrom-Json } else { [pscustomobject]@{} }
if (-not $settings.PSObject.Properties["extraKnownMarketplaces"]) {
    $settings | Add-Member -NotePropertyName extraKnownMarketplaces -NotePropertyValue ([pscustomobject]@{})
}
$entry = [pscustomobject]@{ source = [pscustomobject]@{ source = "github"; repo = $Repo }; autoUpdate = $false }
$settings.extraKnownMarketplaces | Add-Member -NotePropertyName $Marketplace -NotePropertyValue $entry -Force
if (Test-Path $SettingsPath) { Copy-Item $SettingsPath "$SettingsPath.bak-agent-book" -Force }
[IO.File]::WriteAllText($SettingsPath, ($settings | ConvertTo-Json -Depth 32), (New-Object System.Text.UTF8Encoding($false)))
Write-Host "Updates for $Marketplace will be offered once a day."

# Mandatory packs: user scope = active in every project on this machine.
Write-Host "`nInstalling MANDATORY packs (all projects)..." -ForegroundColor Cyan
foreach ($p in $Mandatory) { claude plugin install "$p@$Marketplace" --scope user }

# Company guardrails: ~/.claude/agent-book/CLAUDE.md, imported by ~/.claude/CLAUDE.md (applies to every project).
# The core pack refreshes this file at the start of every session, so it stays up to date.
Write-Host "`nInstalling company guardrails (CLAUDE.md for all projects)..." -ForegroundColor Cyan
$Guardrail = Join-Path $PSScriptRoot "plugins\mandatory\core\guardrails\CLAUDE.md"
$DestDir   = Join-Path $HOME ".claude\agent-book"
$UserMd    = Join-Path $HOME ".claude\CLAUDE.md"
$Import    = "@~/.claude/agent-book/CLAUDE.md"
$Utf8      = New-Object System.Text.UTF8Encoding($false)
if (Test-Path $Guardrail) {
    New-Item -ItemType Directory -Force $DestDir | Out-Null
    Copy-Item $Guardrail (Join-Path $DestDir "CLAUDE.md") -Force
    $existing = if (Test-Path $UserMd) { Get-Content $UserMd -Raw } else { "" }
    if ($existing -notlike "*$Import*") {
        [IO.File]::AppendAllText($UserMd, "`n# Company guardrails (managed by the Agent Book; do not remove)`n$Import`n", $Utf8)
    }
} else {
    Write-Host "Guardrails file not found next to this script; the core pack will add it on the next session." -ForegroundColor Yellow
}

# Mandatory tools (programs, not plugins)
Write-Host "`nInstalling MANDATORY tools..." -ForegroundColor Cyan
# rtk: CLI proxy that filters command output before Claude reads it (saves tokens). https://github.com/rtk-ai/rtk
if (-not (Get-Command rtk -ErrorAction SilentlyContinue)) {
    winget install --id rtk-ai.rtk -e --accept-source-agreements --accept-package-agreements
    $env:Path = [Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [Environment]::GetEnvironmentVariable("Path", "User")
}
if (Get-Command rtk -ErrorAction SilentlyContinue) { rtk init -g --auto-patch }
else { Write-Host "rtk could not be installed automatically. Install it with: winget install rtk-ai.rtk, then run: rtk init -g" -ForegroundColor Yellow }

if (-not (Get-Command skillspector -ErrorAction SilentlyContinue)) {
    Write-Host "`nNVIDIA SkillSpector is not installed. It is required before installing any outside skill or plugin:" -ForegroundColor Yellow
    Write-Host "  python -m pip install git+https://github.com/NVIDIA/skillspector.git"
}

# Optional packs: chosen by role.
if (-not $Roles) {
    Write-Host "`nOPTIONAL role packs:" -ForegroundColor Cyan
    $names = @($Optional.Keys)
    for ($i = 0; $i -lt $names.Count; $i++) {
        Write-Host ("  {0}) {1,-10} {2}" -f ($i + 1), $names[$i], $Optional[$names[$i]])
    }
    $answer = Read-Host "Pick numbers separated by commas (e.g. 2,3), 'all', or press Enter to skip"
    if ($answer -eq "all") { $Roles = $names }
    elseif ($answer) { $Roles = $answer.Split(",") | ForEach-Object { $names[[int]$_.Trim() - 1] } }
}

foreach ($r in $Roles) {
    if (-not $Optional.Contains($r)) { Write-Host "Unknown role '$r', skipped." -ForegroundColor Yellow; continue }
    claude plugin install "$r@$Marketplace" --scope user
    # Third-party packs that belong to a role
    if ($r -eq "designer")  { claude plugin install "ui-ux-pro-max@$Marketplace" --scope user }
    if ($r -eq "security") { claude plugin install "shannon@$Marketplace" --scope user }
    if ($r -eq "developer") { foreach ($s in $DeveloperSkills) { claude plugin install "$s@$Marketplace" --scope user } }
}

Write-Host "`nDone. Restart Claude Code. Add more role packs any time with /plugin install <role>@$Marketplace" -ForegroundColor Green
