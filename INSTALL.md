# AIM Instagram Suite — install helpers

Automates installation of the [fsbtactic-code/aim-instagram-suite](https://github.com/fsbtactic-code/aim-instagram-suite) MCP server into Claude Code.

## Prerequisites

- **Node.js 18+** (`node --version`)
- **git**
- **Claude Code CLI** (`claude --version`) — https://claude.com/code
- **C++ toolchain + CMake** (for `nodejs-whisper` native build):
  - macOS: `xcode-select --install`, `brew install cmake`
  - Linux: `apt install build-essential cmake` (or distro equivalent)
  - Windows: Visual Studio Build Tools + CMake
- **yt-dlp** on `PATH` (`pip install yt-dlp` / `brew install yt-dlp` / `winget install yt-dlp`)

## Usage

### macOS / Linux

```bash
bash install-aim.sh
```

Override the target directory if `~/Desktop` doesn't exist (e.g. headless Linux):

```bash
AIM_TARGET_DIR=~/src/aim-instagram-suite bash install-aim.sh
```

### Windows (PowerShell)

```powershell
.\install-aim.ps1
# or with a custom path:
.\install-aim.ps1 -TargetDir "D:\tools\aim-instagram-suite"
```

## What the script does

1. Verifies `git`, `node` (>=18), `npm`, `claude`.
2. Clones (or `git pull`s) the repo to the target directory.
3. Runs `node scripts/setup.js` — builds TypeScript, compiles `nodejs-whisper`, downloads the Whisper `ggml-base.bin` model (~142 MB).
4. Registers the MCP server: `claude mcp add aim-instagram-suite -- node <path>/dist/index.js`.
5. Copies `.claude/commands/aim-*.md` into `~/.claude/commands/`.

After the script finishes, **restart Claude Code** and run `/mcp` — you should see `aim-instagram-suite` listed as connected.

## The 14 `aim_*` tools exposed by the server

Sourced from [`src/index.ts`](https://github.com/fsbtactic-code/aim-instagram-suite/blob/main/src/index.ts).

### Video (5)
| Tool | Purpose |
| --- | --- |
| `aim_evaluate_video` | Score a single video on retention/hook/pacing metrics |
| `aim_analyze_viral_reels` | Batch-analyse reference reels, produce a `.md` report |
| `aim_generate_script` | Adapt a viral structure from a report to a new topic |
| `aim_analyze_hook` | Deep-dive on the first 3 seconds of a video |
| `aim_extract_pacing` | Detect scene-change timings without saving frames |

### Carousel (4)
| Tool | Purpose |
| --- | --- |
| `aim_draft_carousel_structure` | Draft slide-by-slide structure from a topic |
| `aim_render_premium_carousel` | Render final PNG/JPEG slides via Handlebars + Sharp |
| `aim_auto_brand_colors` | Extract brand palette → CSS overlay |
| `aim_create_style` | 5-step interactive style builder, saves to `~/.aim_styles/` |

### Intel (5)
| Tool | Purpose |
| --- | --- |
| `aim_score_virality` | Virality score for a single video |
| `aim_score_carousel_virality` | Virality score for a carousel |
| `aim_analyze_carousel` | Deconstruct an existing carousel's structure |
| `aim_localize_carousel` | Translate/adapt carousel copy to another language |
| `aim_viral_structure` | Return a reusable viral template by id |

## Troubleshooting

- **`whisper-cli missing. Rebuilding...`** — setup.js will clone `whisper.cpp` and invoke `cmake`. Ensure CMake + a C++ compiler are on `PATH`.
- **Windows: `nmake` not found** — install "Desktop development with C++" workload in Visual Studio Build Tools; setup.js auto-patches PATH.
- **MCP server doesn't appear after restart** — run `claude mcp list` to confirm registration; check `claude mcp get aim-instagram-suite` for the stored path.
