<div align="center">

# token-diary

**See who is using your shared AI coding subscriptions right now, and how much limit is left.**

A free, self-hosted tracker for Claude Code, Codex, OpenCode, Kilo Code and Pi, across every PC, person and account in your household or small team.

[![CI](https://github.com/Ivan-Ryukendo/token-diary/actions/workflows/ci.yml/badge.svg)](https://github.com/Ivan-Ryukendo/token-diary/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
![Status: in development](https://img.shields.io/badge/status-in%20development-orange.svg)
![Runs on Cloudflare free tier](https://img.shields.io/badge/Cloudflare-free%20tier-f38020.svg)

<img src="docs/assets/overview-dark.png" alt="token-diary overview: active devices, who is on them, and the Claude 5-hour and weekly limits" width="900">

<sub>Design preview from the approved mockup. All people, devices and numbers are made up.</sub>

</div>

> [!NOTE]
> token-diary is **in active development** and not ready to install yet. The design is locked and the foundations are built. Watch or star the repo to hear when v1 ships.

## Why

One Claude or ChatGPT plan, several people, several PCs. Nobody can see who is burning the 5-hour window, or why the weekly limit ran out on Tuesday. token-diary answers two questions at a glance:

- **Who is using it right now?** Live device cards show which tool, project and session are active.
- **How much limit is left?** 5-hour and weekly gauges per account, with reset times and each person's share.

## Features (v1)

| | |
|---|---|
| 🟢 **Live presence** | Active / idle per device, with tool, project and session title. Updates every 15 s. |
| 📊 **Limits** | Claude 5-hour and weekly % with reset countdowns. Codex limits from its logs. Falls back to an estimate. |
| 💸 **Usage and cost** | Tokens and API-equivalent cost per day, by tool × model provider × model, device, person or account. |
| 👥 **People and accounts** | Admin and member roles, invite links, private or transparent mode. Flags a device signed in to a different account. |
| 🔎 **Filters** | Harness, provider, model, device, person, account and 7/30/90-day range. Every filter lives in the URL. |
| 🖥️ **Widgets** | A compact `/widget` page and a Rainmeter skin for your desktop. |
| 📱 **Any screen** | Dark by default, light toggle, works on phones. |

<table>
<tr>
<td><img src="docs/assets/usage.png" alt="Usage screen: stacked daily token chart by harness, with cost and cache-hit totals"></td>
<td><img src="docs/assets/people.png" alt="People screen: tokens, cost, sessions and limit-window share per person"></td>
</tr>
<tr>
<td align="center"><sub>Usage by day, grouped by tool, provider, model, device, person or account</sub></td>
<td align="center"><sub>People: tokens, cost, sessions and each person's share of the limit windows</sub></td>
</tr>
</table>

## How it works

```mermaid
flowchart LR
  subgraph PC["Each PC (one agent per OS login)"]
    L["AI tool logs<br/>Claude Code · Codex · OpenCode<br/>Kilo Code · Pi"] --> A["token-diary agent<br/>(tiny Rust app)"]
  end
  A -- "usage, presence, limits<br/>(HTTPS, device token)" --> W["Your Cloudflare Worker<br/>+ D1 database"]
  W --> D["Dashboard<br/>(browser, phone)"]
  W --> R["Widgets<br/>(/widget, Rainmeter)"]
```

1. **You deploy your own server** to Cloudflare (free tier) with one button. There is no central server: your data stays in your account.
2. **A tiny Rust agent runs on each PC.** It reads the AI tools' local log files. It adds no hooks or plugins to any tool.
3. **The agent sends only usage numbers**: token counts, model names, timestamps and a short session title. Re-sending is harmless because every event has a dedupe key.
4. **The dashboard** shows live presence, limits and usage for everyone you invite.

## Privacy by design

- **Never leaves your PC:** OAuth tokens, API keys and prompt or response text.
- **No telemetry**, ever. The project never sees your data. Only your own deployment does.
- **Only your people can see your data.** Logins are enforced on the server. In private mode, members see only their own usage.
- **Polite to providers:** the Claude usage endpoint is polled at most every 5 minutes.
- **Tests run on fake fixture logs**, never on real user data.

Full rules: [docs/SECURITY.md](docs/SECURITY.md).

## Supported tools

| Tool | Usage | Live presence | Limits |
|---|:-:|:-:|:-:|
| Claude Code | ✅ | ✅ | ✅ 5-hour + weekly |
| Codex | ✅ | ✅ | ✅ from logs |
| OpenCode | ✅ | ✅ | via the account it uses |
| Kilo Code (VS Code + CLI) | ✅ | ✅ | via the account it uses |
| Pi | ✅ | ✅ | via the account it uses |

Usage through third-party providers, API keys or local models is recorded too, as tool × model provider × model.

## Quick start (when v1 ships)

```sh
# 1. Deploy your server: click "Deploy to Cloudflare", then set your admin password.
# 2. Install the agent on each PC (prebuilt binaries for Windows, macOS and Linux).
# 3. In the dashboard, open Devices → Pair, and run the command it shows:
token-diary setup --server https://your-worker.example.workers.dev --code 123456 --name "PC1"
```

The agent then starts with your PC and runs quietly in the background. Run `token-diary status` to check it.

## Roadmap

**v1: household and small-team tracker**

- [x] **Wave 0: Foundations.** Dashboard design locked, log formats for all 5 tools verified, repo scaffold and CI.
- [ ] **Wave 1: Server.** Database schema, logins and device pairing, ingest and summary API, live model prices.
- [ ] **Wave 2: Agent.** Background app, collectors for all 5 tools, limits and account detection.
- [ ] **Wave 3: Dashboard.** All screens, the `/widget` page and the Rainmeter skin.
- [ ] **Wave 4: Release.** Prebuilt binaries, Deploy to Cloudflare button, security audit.

**Later**

- claude.ai web usage through a browser extension
- Read-only viewer logins
- Übersicht (macOS) and KDE widgets
- More AI coding tools
- Signed binaries

Details: [docs/ROADMAP.md](docs/ROADMAP.md).

## Development

You need [Node.js](https://nodejs.org) with [pnpm](https://pnpm.io) and [Rust](https://rustup.rs) (the version is pinned in `agent/rust-toolchain.toml`).

```sh
# Server + dashboard (Cloudflare Worker, Hono, React)
cd server
pnpm install
pnpm dev          # local Worker + dashboard
pnpm test         # Vitest in the Workers runtime

# Agent (Rust)
cd agent
cargo run -- status
cargo test
```

| Folder | What's inside |
|---|---|
| `server/` | Cloudflare Worker (Hono API), D1 migrations and the dashboard (`web/`) |
| `agent/` | Rust background agent: collectors, sync, setup |
| `widgets/` | Rainmeter skin (coming in wave 3) |
| `docs/` | Product, architecture, design and security docs |

Start with [AGENTS.md](AGENTS.md) for the architecture rules, and [docs/DESIGN.md](docs/DESIGN.md) before any UI work.

## Contributing

Contributions are welcome. Read [CONTRIBUTING.md](CONTRIBUTING.md) first. It covers setup, the checks to run and the privacy rules every change must keep.

Found a security problem? Please don't open a public issue. See [the security policy](.github/SECURITY.md).

## License

[MIT](LICENSE) © token-diary contributors

token-diary is an independent community project. It is not affiliated with or endorsed by Anthropic, OpenAI or any other tool or provider it supports.
