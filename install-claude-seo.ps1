# Claude SEO — installer for Windows (PowerShell 5.1+ / 7+).
# Clones AgriciDaniel/claude-seo and runs its own install.ps1, which copies
# the 25 sub-skills + 18 sub-agents into $HOME\.claude\skills and
# $HOME\.claude\agents and provisions an isolated Python runtime.
#
# Prefer the plugin path instead when you're on Claude Code 1.0.33+:
#   /plugin marketplace add AgriciDaniel/claude-seo
#   /plugin install claude-seo@agricidaniel-claude-seo
#   /seo setup

[CmdletBinding()]
param(
    [string]$TargetDir = "$HOME\Desktop\claude-seo",
    [string]$RepoUrl   = "https://github.com/AgriciDaniel/claude-seo.git"
)

$ErrorActionPreference = "Stop"

function Info($msg) { Write-Host "[claude-seo] $msg" -ForegroundColor Cyan }
function Warn($msg) { Write-Host "[claude-seo] $msg" -ForegroundColor Yellow }
function Die($msg)  { Write-Host "[claude-seo] $msg" -ForegroundColor Red; exit 1 }

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Die "git not found on PATH."
}
if (-not (Get-Command python -ErrorAction SilentlyContinue) -and -not (Get-Command py -ErrorAction SilentlyContinue)) {
    Warn "python not on PATH — the skill's setup step needs it to build its runtime."
}

# Clone or update
if (Test-Path (Join-Path $TargetDir '.git')) {
    Info "Repo exists at $TargetDir — pulling latest."
    git -C $TargetDir pull --ff-only
} else {
    Info "Cloning $RepoUrl into $TargetDir"
    New-Item -ItemType Directory -Force -Path (Split-Path $TargetDir -Parent) | Out-Null
    git clone --depth 1 $RepoUrl $TargetDir
}

# Delegate to upstream's own installer — it copies skills/agents into
# $HOME\.claude and provisions the sandboxed Python runtime (see
# install.ps1 in the cloned repo for exactly what it touches).
Info "Running upstream install.ps1"
Push-Location $TargetDir
try { powershell -ExecutionPolicy Bypass -File install.ps1 } finally { Pop-Location }

Write-Host @"

Done. Restart Claude Code, then run:

  /seo audit https://example.com

to confirm the skill is available. Run '/seo doctor' to check the runtime.
"@
