# Team

Read before dispatching any agent. Personal overrides go in `docs/TEAM.local.md` (gitignored), which wins over this file.

## Roles (Claude-only preset, user 2026-12-04)
| Role | Provider | Model ID | Effort | How dispatched (working command) |
|---|---|---|---|---|
| Orchestrator | Anthropic | claude-opus-5-5 (Setup ran on claude-sonnet-5-5; switch with `/model`) | high | this session |
| Backend | Anthropic | claude-sonnet-5-5 | medium | Claude Code `Agent` tool, `model: "sonnet"`, `run_in_background: false` |
| Frontend | Anthropic | claude-sonnet-5-5 | medium | Claude Code `Agent` tool, `model: "sonnet"`; prompt starts with "stop ponytail" |
| Researcher | Anthropic | claude-haiku-5-5 | low | Claude Code `Agent` tool, `model: "haiku"` (web reads via host fetch + `gh api`) |
| Checker | Anthropic | claude-haiku-5-5 | low | Claude Code `Agent` tool, `model: "haiku"` |
| Reviewer | Anthropic | claude-opus-5-5 | high | Claude Code `Agent` tool, `model: "opus"`, fresh context |

## Sides
| Side | Paths | Discipline | Skills |
|---|---|---|---|
| Backend | `server/src/`, `server/migrations/`, `server/test/`, `agent/`, `widgets/`, `.github/` | Minimal: smallest complete change | ponytail (auto-on) |
| Frontend | `server/web/`, `docs/design/` | Design-led: follow DESIGN.md | design-taste-frontend, astryx, emil-design-eng, choreograph, prototype, break-ui, review-animations |

ponytail auto-starts every session: frontend lane prompts begin with "stop ponytail".

## Checks (Checker runs these once per gate, in order)
- typecheck: `pnpm -C server typecheck`
- lint: `pnpm -C server lint` and `cargo fmt --manifest-path agent/Cargo.toml --check && cargo clippy --manifest-path agent/Cargo.toml -- -D warnings`
- test: `pnpm -C server test` and `cargo test --manifest-path agent/Cargo.toml`
- build: `pnpm -C server build` and `cargo build --manifest-path agent/Cargo.toml`
- secret scan: psgs pattern search on changed files (keys, tokens, `.dev.vars` content); gitleaks if installed later
- dependency audit (when a lock file changed): `pnpm -C server audit --audit-level high` and `cargo audit` if installed; never a fix/force flag
(Exact scripts are created in task 01; until then only the commands that exist are run.)

Security: rules and sensitive paths in `docs/SECURITY.md`; pre-release `psgs audit` required.

## Token mode
strict (user, 2026-12-04). Web reads with oc: no (user, 2026-12-04, Q43: its helpers download native binaries). Use the host fetch for pages and `gh api` for GitHub source files.

## Design
- Base: Astryx (theme picked with the mockup)
- Add-ons allowed: NumberFlow, clsx, Recharts
- Decorative (opt-in per screen): none
- Tools: Emil's `prototype`, `break-ui`, `review-animations`, `emil-design-eng` (+ `choreograph`), installed in `.agents/skills/`, pinned in `skills-lock.json` to commit 64eb3de (user, 2026-12-04, Q42).
- The astryx skill tells agents to `npm i -g @astryxdesign/cli` when it is missing. That is an install, so ask the user first.
- Mockups: asked for every task with a frontend lane.

## Git
- Branch model: `feat/*` → `main` (user, 2026-12-04)
- Commit locally at each passing gate. Ask before push or PR. Never merge. Never push to `main`.

## Project hard stops
- No personal data on GitHub (user, 2026-12-04): commits use the noreply address `107222682+Ivan-Ryukendo@users.noreply.github.com` (set in this repo's git config); never commit real emails, names, family details, account or login details, or local paths with the OS username. Personal notes live in gitignored `docs/private/`. Scan before every push.
- Nothing is installed on the C: drive (user, 2026-12-04). Rust: `RUSTUP_HOME`/`CARGO_HOME` = `<repo>/.tools/rustup|cargo`. pnpm: `store-dir`/`cache-dir` in `.npmrc` inside the repo. wrangler: `XDG_CONFIG_HOME`, `WRANGLER_LOG_PATH` in `<repo>/.tools/`, metrics off. Worktrees under `<repo>/.worktrees/`. All gitignored.
- Local Windows Rust builds use the `x86_64-pc-windows-gnu` toolchain + portable w64devkit 2.11.0 (GCC 16.2, sha256 54c2bb99…, unpacked with 7-Zip into `.tools/w64devkit`), because MSVC Build Tools would install on C: (user, 2026-12-04, Q45). Every lane runs `. "<repo>/.tools/env.sh"` first (sets RUSTUP_HOME, CARGO_HOME, PATH, wrangler vars). CI and release builds still use MSVC on GitHub runners.
- The agent never sends OAuth tokens, API keys or full prompt text off the PC.
- Tests use fixture logs only; never read a real `~/.claude`, `~/.codex`, OpenCode/Kilo/Pi dirs in tests or lanes.
- The Claude usage endpoint is polled at most every 5 min.
- Cloudflare free tier only; no paid features.
- No telemetry to the project, ever.
- Any deploy to the owner's Cloudflare account or any remote D1 migration: ask first, show the SQL + local dry-run.
