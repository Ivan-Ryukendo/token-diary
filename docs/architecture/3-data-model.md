# Data model (P1)
Neighbours: [index](../ARCHITECTURE.md) | [previous](2-environments.md) | [next](4-auth.md)

Rules: D1 (SQLite). Migrations in `server/migrations/NNNN_name.sql`, append-only once deployed. Timestamps are integer Unix ms (UTC). Draft tables (finalised in task 05):

- `accounts` (id, tool, external_id, email, plan, first_seen, last_seen). Unique (tool, external_id).
- `devices` (id, name, token_hash UNIQUE, os, agent_version, account_id NULL, settings_json, created_at, last_seen_at, revoked_at NULL).
- `pairing_codes` (code_hash PK, expires_at, used_at NULL).
- `usage_events` (dedupe_key PK = device_id + tool + source event id, device_id, tool, model_provider, model, project, session_id, session_title, ts, input_tokens, output_tokens, cache_read_tokens, cache_write_tokens, reasoning_tokens, cost_usd NULL, cost_source 'log'|'litellm'|'none'). Index (ts), (device_id, ts).
- `presence` (device_id + tool PK, state 'active'|'idle', project, session_title, last_activity_at).
- `limit_snapshots` (id, account_id, ts, source 'endpoint'|'estimate'|'codex_log', window '5h'|'weekly'|..., used_pct, resets_at, plan). Keep the latest per window plus history for charts.
- `prices` (model_key PK, input_per_mtok, output_per_mtok, cache_read_per_mtok, cache_write_per_mtok, fetched_at) + `meta` (k, v) for the last good fetch.
- `widget_keys` (id, key_hash UNIQUE, label, created_at, revoked_at NULL).
- `sessions` is not needed: the session cookie is a stateless HMAC (see 4-auth).

Volume: ~1 row per assistant message. A heavy household is well under the 5 GB D1 free limit for years. No retention job in P1.
