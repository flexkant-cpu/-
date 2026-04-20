#!/usr/bin/env bash
#
# AIM Instagram Suite — installer for macOS / Linux.
# Clones the repo, runs its setup.js, registers the MCP server with Claude Code,
# and copies the 14 aim-* slash commands into ~/.claude/commands/.

set -euo pipefail

REPO_URL="https://github.com/fsbtactic-code/aim-instagram-suite.git"
TARGET_DIR="${AIM_TARGET_DIR:-$HOME/Desktop/aim-instagram-suite}"
MCP_NAME="aim-instagram-suite"

log()  { printf '\033[1;34m[aim]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[aim]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[aim]\033[0m %s\n' "$*" >&2; exit 1; }

command -v git    >/dev/null || die "git not found — install Xcode CLT (macOS) or 'apt/dnf install git' (Linux)."
command -v node   >/dev/null || die "node not found — install Node.js 18+ from https://nodejs.org/"
command -v npm    >/dev/null || die "npm not found — ships with Node.js."
command -v claude >/dev/null || die "claude CLI not found — install Claude Code first: https://claude.com/code"

node_major=$(node -p 'process.versions.node.split(".")[0]')
[ "$node_major" -ge 18 ] || die "Node.js 18+ required, got $(node --version)."

# Platform-specific build deps
case "$(uname -s)" in
  Darwin)
    xcode-select -p >/dev/null 2>&1 || {
      warn "Xcode Command Line Tools missing — launching installer. Re-run this script when it finishes."
      xcode-select --install || true
      exit 1
    }
    command -v cmake >/dev/null || warn "cmake missing — 'brew install cmake' recommended for nodejs-whisper."
    ;;
  Linux)
    command -v cmake >/dev/null || warn "cmake missing — install via your package manager (apt/dnf/pacman)."
    command -v cc    >/dev/null || warn "C++ toolchain missing — install build-essential or equivalent."
    ;;
esac

command -v yt-dlp >/dev/null || warn "yt-dlp not on PATH — install via 'pip install yt-dlp' or 'brew install yt-dlp'."

# Clone or update
if [ -d "$TARGET_DIR/.git" ]; then
  log "Repo exists at $TARGET_DIR — pulling latest."
  git -C "$TARGET_DIR" pull --ff-only
else
  log "Cloning $REPO_URL into $TARGET_DIR"
  mkdir -p "$(dirname "$TARGET_DIR")"
  git clone "$REPO_URL" "$TARGET_DIR"
fi

# Run upstream setup
log "Running node scripts/setup.js"
( cd "$TARGET_DIR" && node scripts/setup.js )

# Register MCP server (idempotent: remove then add)
DIST_ENTRY="$TARGET_DIR/dist/index.js"
[ -f "$DIST_ENTRY" ] || die "Build artifact missing at $DIST_ENTRY — check setup.js output."

log "Registering MCP server '$MCP_NAME' with Claude Code"
claude mcp remove "$MCP_NAME" >/dev/null 2>&1 || true
claude mcp add "$MCP_NAME" -- node "$DIST_ENTRY"

# Copy slash commands
CMD_SRC="$TARGET_DIR/.claude/commands"
CMD_DST="$HOME/.claude/commands"
mkdir -p "$CMD_DST"
log "Copying aim-* slash commands into $CMD_DST"
cp "$CMD_SRC"/aim-*.md "$CMD_DST"/

cat <<EOF

Done. Restart Claude Code, then run '/mcp' to confirm '$MCP_NAME' is connected.

The server exposes 14 tools:

  Video (5):    aim_evaluate_video, aim_analyze_viral_reels, aim_generate_script,
                aim_analyze_hook, aim_extract_pacing
  Carousel (4): aim_draft_carousel_structure, aim_render_premium_carousel,
                aim_auto_brand_colors, aim_create_style
  Intel (5):    aim_score_virality, aim_score_carousel_virality,
                aim_analyze_carousel, aim_localize_carousel, aim_viral_structure
EOF
