# First-release scope (P1)
Neighbours: [index](../PRD.md) | [previous](2-users.md) | [next](4-acceptance.md)

**Server (Cloudflare Worker + D1)**
- Deploy to Cloudflare button: creates the Worker + D1, runs migrations, and asks for the dashboard password secret. P1 (user, 2026-12-04)
- Admin account set at deploy. Members are invited via one-time link and set their own password. Roles admin/member; deployment mode private | transparent. P1 (user, 2026-12-04, Q35–Q37)
- People: person ↔ devices / (device + OS user) mapping; `whoami` override on shared logins. P1 (user, Q36)
- Pairing: dashboard shows a 6-digit code (10 min, single use) → agent exchanges it for a device token. Devices can be renamed and revoked. P1 (user, 2026-12-04)
- Ingest API: usage events, presence, limit snapshots, account info. Idempotent. P1
- Live LiteLLM prices, fetched by cron, validated and cached in D1, with the last good copy as fallback. P1 (user, 2026-12-04)
- Read-only widget key + JSON summary endpoint + compact `/widget` page. P1 (user, 2026-12-04)

**Dashboard** (style A, dark default; user 2026-12-04)
- Account switcher; Accounts screen (per-account plan, gauges, devices/people). P1
- Global filters: harness, model provider, model, device, person, account, range (in URL). P1
- People screen: tokens, cost, sessions, active hours, cache-hit %, cost/session, share of each account's windows; person detail. P1
- Session detail (title only, never prompt text). Settings (mode, members, widget keys, plan budgets, titles toggle). P1
- Live device cards: 🟢 active / ⚪ idle, tool, project, session title, last activity. P1 (user, 2026-12-04)
- Limits: Claude 5-hour % + reset time, weekly % + reset, plan, "last updated", and source (endpoint or estimate). Codex limits from its logs. Each device's share of the current window. P1 (user, 2026-12-04)
- Usage: tokens and cost per day, by device, by tool × model provider × model, by project/session title. P1 (user, 2026-12-04)
- Accounts: devices grouped by account; ⚠️ badge for a device on a different account. P1 (user, 2026-12-04)
- Works on phone screens. P1

**Agent (Rust, Win/macOS/Linux)**
- `token-diary setup --server URL --code NNNNNN --name "PC1"`: pairs and registers autostart (Task Scheduler / launchd / systemd user). `status`, `uninstall`. P1 (user, 2026-12-04)
- Background app: watches log folders, sends presence instantly, batches usage, polls limits every 5 min or less often. No hooks in any AI tool. P1 (user, 2026-12-04)
- Collectors: Claude Code, Codex, OpenCode, Kilo Code (VS Code + CLI), Pi. P1 (user, 2026-12-04)
- Third-party / API-key / local-model usage recorded as tool × model provider × model. Per-device opt-out of tools and model providers. P1 (user, 2026-12-04)
- Claude limits from the undocumented usage endpoint (local token, never sent), with a token-based estimate fallback. Plan detection. P1 (user, 2026-12-04)

**Widget and docs**
- Rainmeter skin (Windows) showing active devices + limit %. P1 (user, 2026-12-04)
- Visual README: diagram, screenshots/GIF, step-by-step deploy + install + pair. P1 (user, 2026-12-04)
- Prebuilt binaries on GitHub Releases via cargo-dist. P1 (user, 2026-12-04)
