# Limits and prices (P1)
Neighbours: [index](../ARCHITECTURE.md) | [previous](6-agent.md)

**Claude limits**
- Primary: the undocumented OAuth usage endpoint that Claude Code's `/usage` uses. The agent reads the local OAuth access token in memory only, calls at most every 5 min (only one device per account needs to; any device may), and sends {window, used_pct, resets_at, plan} with `source=endpoint`. On non-200 or a shape change: log locally, back off, and use the estimate.
- Fallback estimate (Worker): sum of this account's Claude tokens in the rolling 5 h / 7 d windows ÷ a per-plan budget the user can edit in settings. Always labelled "estimate".
- Per-device share = the device's tokens in the current window ÷ all devices' tokens in that window.

**Codex limits:** from rate-limit fields in its session logs (`source=codex_log`).

**Prices:** cron fetches LiteLLM's public model price JSON, validates each entry (finite non-negative numbers) and upserts `prices`. On failure it keeps the last good copy. Cost per event: cost from the log if present (`cost_source=log`), else tokens × price (`litellm`), else NULL (`none`). Local models → 0.
