# Architecture: token-diary

How it is built. Index only; read the area file for the task's phase.

Each PC runs a Rust agent that watches AI-tool log folders and sends counts to the household's own Cloudflare Worker. The Worker (Hono) stores everything in D1 and serves the React dashboard as static assets, from the same origin. The dashboard and the Rainmeter widget read summary endpoints. External calls: agent → Anthropic usage endpoint (local token, ≤ 5 min), Worker cron → LiteLLM price JSON.

| # | Area | Phase | File |
|---|---|---|---|
| 1 | System overview + API | P1 | `architecture/1-overview.md` |
| 2 | Environments and deploy flow | P1 | `architecture/2-environments.md` |
| 3 | Data model | P1 | `architecture/3-data-model.md` |
| 4 | Auth and permissions | P1 | `architecture/4-auth.md` |
| 5 | Testing | P1 | `architecture/5-testing.md` |
| 6 | Agent: collectors, sync, autostart | P1 | `architecture/6-agent.md` |
| 7 | Limits and prices | P1 | `architecture/7-limits-prices.md` |
| 8 | Log formats per tool (from task 04) | P1 | `architecture/8-formats.md` |
