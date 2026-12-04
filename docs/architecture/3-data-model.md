# Data model (P1)
Neighbours: [index](../ARCHITECTURE.md) | [previous](2-environments.md) | [next](4-auth.md)

Rules: D1 (SQLite). Migrations in `server/migrations/NNNN_name.sql`, append-only once deployed. Timestamps are integer Unix ms (UTC). Draft tables (finalised in task 05):

- `accounts` (id, tool, external_id, email, plan, first_seen, last_seen). Unique (tool, external_id).
- `people` (id, display_name, created_at).
- `users` (id, username UNIQUE, password_hash (PBKDF2-SHA256 via WebCrypto, ≥ 100k iterations + salt), role 'admin'|'member', person_id NULL, created_at, disabled_at NULL).
- `invites` (token_hash PK, role, person_id, expires_at, used_at).
- `logins` (device_id, os_user, person_id NULL). PK (device_id, os_user). Maps who is behind each OS login.
- `settings` (k, v): visibility_mode 'private'|'transparent', show_titles, plan budgets.
- `devices` (id, name, token_hash UNIQUE, os, agent_version, account_id NULL, settings_json, created_at, last_seen_at, revoked_at NULL).
- `pairing_codes` (code_hash PK, expires_at, used_at NULL).
- `usage_events` (dedupe_key PK = device_id + tool + source event id, device_id, os_user, person_id (resolved at ingest: whoami override > logins map > device owner), account_id, tool, model_provider, model, project, session_id, session_title, ts, input_tokens, output_tokens, cache_read_tokens, cache_write_tokens, reasoning_tokens, cost_usd NULL, cost_source 'log'|'litellm'|'none'). Index (ts), (device_id, ts).
- `presence` (device_id + tool PK, state 'active'|'idle', project, session_title, last_activity_at).
- `limit_snapshots` (id, account_id, ts, source 'endpoint'|'estimate'|'codex_log', window '5h'|'weekly'|..., used_pct, resets_at, plan). Keep the latest per window plus history for charts.
- `prices` (model_key PK, input_per_mtok, output_per_mtok, cache_read_per_mtok, cache_write_per_mtok, fetched_at) + `meta` (k, v) for the last good fetch.
- `widget_keys` (id, key_hash UNIQUE, label, created_at, revoked_at NULL).
- Login sessions: stateless HMAC cookie carrying user id + role + issue time; `users.disabled_at` and a per-user `session_epoch` revoke them (see 4-auth).

Volume: ~1 row per assistant message. A heavy household is well under the 5 GB D1 free limit for years. No retention job in P1.
