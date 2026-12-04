# token-diary

A free, self-hosted tracker that lets a household or small team see who is using its shared AI coding subscriptions right now, how much of each account's 5-hour and weekly limit is left, and which person and device used what. It covers Claude Code, Codex, OpenCode, Kilo Code and Pi. Each household or team deploys its own Cloudflare Worker + D1 with one button and runs a tiny Rust agent on each PC (one per OS login). It is a public, MIT community project. First release: v1 (P1), with no deadline.

**Every session:** read `docs/ARCHITECTURE-ESSENTIALS.md` (rules), then `docs/PROGRESS.md` (status). Update PROGRESS before you finish. Team, models, checks and workflow: `docs/TEAM.md`. To plan or build: run the `psgs` skill.

## Stack
TypeScript · Hono · Cloudflare Workers + D1 (plain SQL, wrangler migrations) · React + Vite · Astryx (StyleX) · Recharts · Vitest + Workers pool · Rust agent (ureq, serde_json, clap, notify, rusqlite bundled) · cargo-dist · GitHub Actions · pnpm

## Architecture
- Agent → Worker is the only data path. The agent reads local logs, sends batches to `POST /api/ingest`, and never sends OAuth tokens, API keys or prompt text.
- One deployment = one household or team. There is no shared central server and no telemetry to the project, ever.
- The Worker enforces all auth: a device token (hashed in D1) for ingest, a signed session cookie (one shared dashboard password) for the dashboard, and a read-only widget key for widgets.
- Usage is recorded as tool × model provider × model per message. It is idempotent: each event has a dedupe key, so re-sending is harmless.
- Limits are stored per account. Claude limits come from the undocumented OAuth usage endpoint, polled at most every 5 min, with a token-based estimate as fallback. Codex limits come from its logs.
- Presence ("active now") comes from the agent seeing log files being written. The dashboard polls every 15 s.
- Details: `docs/ARCHITECTURE.md`.

## Build and run
- Server + dashboard: `cd server && pnpm install && pnpm dev` (wrangler dev + Vite). Migrations: `pnpm db:migrate:local`.
- Agent: `cd agent && cargo build` / `cargo run -- status`.
- Checks: see `docs/TEAM.md` §Checks (typecheck, lint, test, build, cargo clippy/test, secret scan).

## Sides (critical)
- **Backend** (minimal, ponytail on): `server/src/`, `server/migrations/`, `agent/`, `widgets/`
- **Frontend** (design-led, ponytail off): `server/web/`, `docs/design/`

## Repo
```
server/        Cloudflare Worker (Hono API) + D1 migrations + dashboard (web/)
agent/         Rust background agent (collectors, sync, setup)
widgets/       Rainmeter skin (later: Übersicht, KDE)
docs/          psgs docs; README assets in docs/assets/
.github/       CI + release workflows
```

## Doc map
| File | Read when |
|---|---|
| `docs/ARCHITECTURE-ESSENTIALS.md` | Every session, first |
| `docs/PROGRESS.md` | Every session, second; update at the end |
| `docs/TEAM.md` | Before dispatching any agent |
| `docs/PRD.md` + `docs/prd/` | Scope; read only the relevant area |
| `docs/ARCHITECTURE.md` + `docs/architecture/` | How; read only the relevant area |
| `docs/DESIGN.md` | Before any frontend work |
| `docs/SECURITY.md` | Before touching auth, data, ingest, secrets or config; before release (`psgs audit`) |
| `docs/DEPLOY.md` | Before any deploy or release step |
| `docs/FILE-STRUCTURE.md` | Before creating files or folders |
| `docs/ROADMAP.md` | Phase planning |
| `docs/TASKS.md` + `docs/tasks/` | Task cards |
| `docs/reference/` | provider-research.md. The idea and grill log are personal and kept locally in gitignored `docs/private/` |
