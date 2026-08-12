# Claude SEO — install helpers

Automates installation of the [AgriciDaniel/claude-seo](https://github.com/AgriciDaniel/claude-seo) SEO skill into Claude Code: 25 sub-skills (technical SEO, content quality/E-E-A-T, schema markup, Core Web Vitals, local SEO, backlinks, AI/GEO, e-commerce, hreflang, SXO, clustering, drift monitoring) and 18 sub-agents that run in parallel for full-site audits.

## Recommended: plugin install (Claude Code 1.0.33+)

No script needed — run inside Claude Code:

```
/plugin marketplace add AgriciDaniel/claude-seo
/plugin install claude-seo@agricidaniel-claude-seo
/seo setup
```

`/seo setup` provisions an isolated Python environment (and Playwright
Chromium) inside Claude's own plugin data directory — no global Python
packages or PATH shims. Check status any time with `/seo doctor`.

## Alternative: manual install via this repo's scripts

Use this path if you're on an older Claude Code version or prefer a
filesystem install into `~/.claude/skills` and `~/.claude/agents`.

### Prerequisites

- **git**
- **python3** (the skill's setup step builds an isolated runtime from it;
  installs Playwright Chromium for rendering)
- **Claude Code CLI** (`claude --version`) — https://claude.com/code

### macOS / Linux

```bash
bash install-claude-seo.sh
```

Override the clone location if `~/Desktop` doesn't exist (e.g. headless
Linux):

```bash
CLAUDE_SEO_TARGET_DIR=~/src/claude-seo bash install-claude-seo.sh
```

### Windows (PowerShell)

```powershell
.\install-claude-seo.ps1
# or with a custom path:
.\install-claude-seo.ps1 -TargetDir "D:\tools\claude-seo"
```

## What the scripts do

1. Verify `git` (and warn if `python3`/`python` is missing).
2. Clone (or `git pull`) [AgriciDaniel/claude-seo](https://github.com/AgriciDaniel/claude-seo) to the target directory.
3. Delegate to the upstream repo's own `install.sh` / `install.ps1`, which:
   - copies the 25 skills into `~/.claude/skills/`
   - copies the 18 sub-agents into `~/.claude/agents/`
   - copies shared scripts, schema templates, and reference docs
   - builds an isolated Python runtime and runs `claude-seo setup`

After the script finishes, **restart Claude Code** and run:

```
/seo audit https://example.com
```

`/seo doctor` reports the runtime's health (Python venv, Chromium, deps).

## Commands

Sourced from the upstream [README](https://github.com/AgriciDaniel/claude-seo#commands) — the skill is invoked as `/seo <subcommand>`:

| Command | Purpose |
| --- | --- |
| `/seo audit <url>` | Full parallel site audit across all sub-skills, prioritized action plan |
| `/seo technical <url>` | Technical SEO only (crawlability, indexing, Core Web Vitals) |
| `/seo content <url>` | Content quality / E-E-A-T review |
| `/seo schema <url>` | Schema.org markup generation + validation |
| `/seo geo <url>` | AI search / GEO citability scoring |
| `/seo backlinks <domain>` | Backlink profile verification |
| `/seo setup` | Provision the isolated Python runtime |
| `/seo doctor` | Diagnose the runtime (venv, Chromium, deps) |

## Uninstall

```bash
curl -fsSL https://github.com/AgriciDaniel/claude-seo/raw/main/uninstall.sh | bash
```

Review the script before piping it to `bash` if you'd rather not trust the
one-liner.

## Notes

- The plugin's `PostToolUse` hook (`Edit|Write` matcher) runs a Python
  schema-linter (`hooks/validate-schema.py`) automatically on saved files
  when installed as a plugin. The manual/script install copies the hook
  files but does **not** wire up enforcement — that only activates through
  `/plugin install`, per upstream's own note in `install.sh`.
- 8 optional MCP extensions (DataForSEO, Firecrawl, Banana, Ahrefs, SE
  Ranking, Profound, Bing Webmaster, Unlighthouse) ship in `extensions/`
  upstream and are installed alongside the core skill; they only activate
  once you configure their respective API keys.
