#!/usr/bin/env bash
#
# Claude SEO — installer for macOS / Linux.
# Clones AgriciDaniel/claude-seo and runs its own install.sh, which copies
# the 25 sub-skills + 18 sub-agents into ~/.claude/skills and ~/.claude/agents
# and provisions an isolated Python runtime for the skill's scripts.
#
# Prefer the plugin path instead when you're on Claude Code 1.0.33+:
#   /plugin marketplace add AgriciDaniel/claude-seo
#   /plugin install claude-seo@agricidaniel-claude-seo
#   /seo setup

set -euo pipefail

REPO_URL="https://github.com/AgriciDaniel/claude-seo.git"
TARGET_DIR="${CLAUDE_SEO_TARGET_DIR:-$HOME/Desktop/claude-seo}"

log()  { printf '\033[1;34m[claude-seo]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[claude-seo]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[claude-seo]\033[0m %s\n' "$*" >&2; exit 1; }

command -v git >/dev/null || die "git not found — install it first."
command -v python3 >/dev/null || warn "python3 not on PATH — the skill's setup step needs it to build its runtime."

# Clone or update
if [ -d "$TARGET_DIR/.git" ]; then
  log "Repo exists at $TARGET_DIR — pulling latest."
  git -C "$TARGET_DIR" pull --ff-only
else
  log "Cloning $REPO_URL into $TARGET_DIR"
  mkdir -p "$(dirname "$TARGET_DIR")"
  git clone --depth 1 "$REPO_URL" "$TARGET_DIR"
fi

# Delegate to upstream's own installer — it copies skills/agents into
# ~/.claude and provisions the sandboxed Python runtime (see install.sh
# in the cloned repo for exactly what it touches).
log "Running upstream install.sh"
bash "$TARGET_DIR/install.sh"

cat <<'EOF'

Done. Restart Claude Code, then run:

  /seo audit https://example.com

to confirm the skill is available. Run '/seo doctor' to check the runtime.
EOF
