# AIM Instagram Suite — installer for Windows (PowerShell 5.1+ / 7+).
# Clones the repo, runs setup.js, registers the MCP server with Claude Code,
# and copies the 14 aim-* slash commands into $HOME\.claude\commands\.

[CmdletBinding()]
param(
    [string]$TargetDir = "$HOME\Desktop\aim-instagram-suite",
    [string]$RepoUrl   = "https://github.com/fsbtactic-code/aim-instagram-suite.git",
    [string]$McpName   = "aim-instagram-suite"
)

$ErrorActionPreference = "Stop"

function Info($msg) { Write-Host "[aim] $msg" -ForegroundColor Cyan }
function Warn($msg) { Write-Host "[aim] $msg" -ForegroundColor Yellow }
function Die($msg)  { Write-Host "[aim] $msg" -ForegroundColor Red; exit 1 }

foreach ($tool in 'git','node','npm','claude') {
    if (-not (Get-Command $tool -ErrorAction SilentlyContinue)) {
        Die "$tool not found on PATH."
    }
}

$nodeMajor = [int](node -p 'process.versions.node.split(".")[0]')
if ($nodeMajor -lt 18) { Die "Node.js 18+ required, got $(node --version)." }

# Warn (don't block) on missing C++ Build Tools / cmake — setup.js auto-patches PATH.
if (-not (Get-Command cmake -ErrorAction SilentlyContinue)) {
    Warn "cmake not on PATH — install 'Visual Studio Build Tools' + CMake if nodejs-whisper fails to build."
}
if (-not (Get-Command yt-dlp -ErrorAction SilentlyContinue)) {
    Warn "yt-dlp not on PATH — install via 'winget install yt-dlp' or 'pip install yt-dlp'."
}

# Clone or update
if (Test-Path (Join-Path $TargetDir '.git')) {
    Info "Repo exists at $TargetDir — pulling latest."
    git -C $TargetDir pull --ff-only
} else {
    Info "Cloning $RepoUrl into $TargetDir"
    New-Item -ItemType Directory -Force -Path (Split-Path $TargetDir -Parent) | Out-Null
    git clone $RepoUrl $TargetDir
}

# Run upstream setup
Info "Running node scripts/setup.js"
Push-Location $TargetDir
try { node scripts/setup.js } finally { Pop-Location }

$distEntry = Join-Path $TargetDir 'dist\index.js'
if (-not (Test-Path $distEntry)) { Die "Build artifact missing at $distEntry — check setup.js output." }

Info "Registering MCP server '$McpName' with Claude Code"
claude mcp remove $McpName 2>$null | Out-Null
claude mcp add $McpName -- node $distEntry

$cmdSrc = Join-Path $TargetDir '.claude\commands'
$cmdDst = Join-Path $HOME    '.claude\commands'
New-Item -ItemType Directory -Force -Path $cmdDst | Out-Null
Info "Copying aim-* slash commands into $cmdDst"
Copy-Item -Path (Join-Path $cmdSrc 'aim-*.md') -Destination $cmdDst -Force

@"

Done. Restart Claude Code, then run '/mcp' to confirm '$McpName' is connected.

The server exposes 14 tools:

  Video (5):    aim_evaluate_video, aim_analyze_viral_reels, aim_generate_script,
                aim_analyze_hook, aim_extract_pacing
  Carousel (4): aim_draft_carousel_structure, aim_render_premium_carousel,
                aim_auto_brand_colors, aim_create_style
  Intel (5):    aim_score_virality, aim_score_carousel_virality,
                aim_analyze_carousel, aim_localize_carousel, aim_viral_structure
"@ | Write-Host
