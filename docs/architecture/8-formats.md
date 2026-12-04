# Architecture 8: Provider log formats

Collector format spec (task 04; drafts R1a/R1b, verified by R1c 2026-12-04 against primary source via the GitHub API).

**Confirmed** = tool's own source or ccusage's current parser. **Suspected** = secondary or inferred. **CAN'T VERIFY** = not found. Tags like `[CX]` → `## Sources` (commit-pinned). No real home dir was read; examples are invented.

Event fields: tool, provider, model, tokens {input, output, cache_read, cache_write, reasoning}, cost_usd|null, session_id, project (folder name only), ts, dedupe key.

## Common rules (all tools)

- **Lenient, field-level parsing.** Read only the fields this spec names and ignore the rest. Never mirror a tool's full struct: required-but-unused fields (e.g. Codex `turn_context.approval_policy`) come and go. Skip unparseable lines and count them.
- **Dedupe key formats:** `claude:…`, `codex:…`, `opencode:<message id>`, `kilo:<message id>` / `kilo:<taskId>:<ts>`, `pi:<header id>:<entry id>`. The exact formats are given per tool below.
- **Ingest merge rule (one rule, enforced in the Worker's ingest SQL):** on a dedupe-key conflict, replace the stored row only if the incoming `input+output+cache_read+cache_write` is **larger**. On equal totals, fill a null `cost_usd`; otherwise ignore. This covers rows that grow (Claude multi-line responses, OpenCode/Kilo rows rewritten while streaming) and rows that never change (Codex, Pi). The agent may also keep the max per key inside one batch, but the Worker is the authority: the agent tails files and can send a partial row first.
- **Zero cost:** a logged cost of `0` is sent as `null`, so the server prices it from tokens, unless the provider is local (`ollama`, `lmstudio`, `llama.cpp`), where `0` is kept.
- **Paths:** only the last segment of any path (`cwd`, `directory`, `path.cwd`) is sent. Split on both `/` and `\`, and drop a trailing separator. See `## Privacy`.

## Claude Code

**Paths.** Confirmed [CC home.rs, paths.rs]:
- Default (all OS): `$XDG_CONFIG_HOME/claude` (else `~/.config/claude`) **and** `~/.claude`, each only if it has `projects/`. `CLAUDE_CONFIG_DIR` replaces both (ccusage's comma list is its own extension). Home on Windows: `HOME`, `USERPROFILE`, `HOMEDRIVE`+`HOMEPATH`.
- `projects/<project-dir>/<sessionId>.jsonl`; subagents in `projects/<project-dir>/<sessionId>/subagents/*.jsonl` (parent's session).
- Set-aside copies (`*.orphaned-*`, `*.jsonl.superseded-*`) exist; files are deleted after `cleanupPeriodDays` (default 30) [D1]. Suspected. Tolerate vanishing/copied files.
- `<project-dir>` is an encoded cwd; use the record's `cwd` instead.

**Record shape.** JSONL. Confirmed from ccusage's serde structs [CC record.rs, usage_wire.rs]:

| Key | Meaning |
|---|---|
| `timestamp` | ISO 8601 (required) |
| `sessionId`, `version`, `requestId`, `isSidechain`, `isApiErrorMessage`, `costUSD` | all optional/nullable |
| `message.id`, `message.model` | API message id and model id |
| `message.usage.input_tokens`, `output_tokens` | required |
| `message.usage.cache_creation_input_tokens`, `cache_read_input_tokens` | default 0 |
| `message.usage.cache_creation.{ephemeral_5m_input_tokens, ephemeral_1h_input_tokens}` | optional split of the cache write |
| `message.usage.speed` | `standard`/`fast`; fast is billed higher |
| `message.usage.iterations` | advisor turns; sum the per-message splits |
| `data.message.{timestamp, requestId, costUSD, isSidechain, message}` | AgentProgress envelope for subagent usage (#977) |

- Skip synthetic error/refusal/interrupt records (null fields, zero tokens).
- `type`, `cwd`, `uuid`/`parentUuid`, user prompt (`type:"user"`, `message.content` string or block array): Suspected (not read by ccusage).
- No reasoning field (Confirmed absent): reasoning=null.

```json
{"type":"assistant","timestamp":"2026-01-05T10:00:00.000Z","sessionId":"00000000-0000-4000-8000-000000000001","cwd":"/home/user/demo-app","version":"2.0.0","requestId":"req_EXAMPLE001","isSidechain":false,"message":{"id":"msg_EXAMPLE001","model":"claude-sonnet-x-example","usage":{"input_tokens":12,"output_tokens":340,"cache_creation_input_tokens":2048,"cache_read_input_tokens":8192,"speed":"standard"}}}
```

**Mapping.** tool=`claude_code`, provider=`anthropic`, model=`message.model`; input/output/cache_read/cache_write = `input_tokens`/`output_tokens`/`cache_read_input_tokens`/`cache_creation_input_tokens`; reasoning=null; cost_usd=`costUSD`|null; session_id=`sessionId` (else file stem); project=`cwd` last segment; ts=`timestamp`.

**Dedupe.** Confirmed [CC dedupe.rs]:
- Key `claude:<message.id>:<requestId>`, global across files and sessions (responses are copied between transcripts, #1765). Without `requestId` (gateways): `claude:<sessionId>:<message.id>:<timestamp>` (ccusage hashes the session in, #1799).
- **Updates in place?** No (append), but **one response is written as several lines whose usage grows** (one per content block or chunk). All of them share the key. The Common ingest merge rule (larger total wins, in the Worker) resolves them, so sending an early partial line is safe.
- Sidechain first: the agent drops an `isSidechain:true` record whose `message.id` it already saw as non-sidechain in the same session (`/btw` replays the parent with a new `requestId`, #913). This rule runs **before** the larger-total rule, as in ccusage.
- ccusage's further tie-breaks (`speed:"fast"`, has `cache_creation`, has `costUSD`) are not modelled. The event has no speed field.
- Attribution of exact copies: the first file in path order wins (ccusage `usage_file_order`). The agent backfills in path order, and the Worker ignores equal totals.
- Known overcount: a requestless response written as several block lines with different timestamps counts once per line. ccusage groups them via the `parentUuid` chain (#2255); we accept this for gateway-only traffic.
- **Cumulative?** No.

**Account.** `oauthAccount` in `$CLAUDE_CONFIG_DIR/.claude.json`, else `~/.claude.json`; a legacy `<config dir>/.config.json` wins if present [HUD auth.ts][CUM]. Suspected (two MIT clients agree).
- Fields: `accountUuid`, `emailAddress`, `displayName`, `organizationType` (e.g. `claude_max`), `organizationRateLimitTier` (e.g. `default_claude_max_20x`). Suspected [HUD][CUM]. `organizationUuid` is CAN'T VERIFY.
- `ANTHROPIC_API_KEY` in the env means API-key auth even if `oauthAccount` remains [HUD].
- OAuth token (never send/log; read only to call the endpoint):

| Where | Detail | Status |
|---|---|---|
| env | `CLAUDE_CODE_OAUTH_TOKEN` | Suspected [CUL] |
| macOS | Keychain generic password, service `Claude Code-credentials` | Suspected [CUL][CUM] |
| Linux | `secret-tool lookup service "Claude Code-credentials"` if a DBus session exists, else the file | Suspected [CUL] |
| Windows | Credential Manager (`PasswordVault`, resource `Claude Code-credentials`, user `claude`) tried first by one client, else the file | Suspected [CUL], one client only |
| file | `<config dir>/.credentials.json` → `claudeAiOauth.accessToken` (also `refreshToken`, `expiresAt`) | Suspected [CUL][CUM] |

## Codex

**Paths.** Confirmed:
- Home `CODEX_HOME` (must be an existing dir), else `~/.codex`, all OS [CX home-dir/src/lib.rs].
- Scan `$CODEX_HOME/sessions/YYYY/MM/DD/` and `$CODEX_HOME/archived_sessions/` [CX rollout/src/lib.rs L88-89][CC codex/paths.rs]. Date folders are **local** calendar (#2097): filter by event time.
- File name: `rollout-YYYY-MM-DDThh-mm-ss-<threadId>.jsonl`, or `…-<threadId>_<rolloutId>.jsonl` when the two ids differ [CX rollout_file_name.rs].
- `.jsonl.zst` (zstd, >7 days old) exists behind `local_thread_store_compression`, **off by default** [CX features L1620]; prefer plain `.jsonl` when both exist (#1890). Paginated-history migration is also off by default [CX L1632]. Watch both.

**Record shape.** Each line is `{timestamp, ordinal?, type, payload}` [CX history/src/lib.rs `RolloutLine`]. Confirmed types:

| `type` | Fields we use |
|---|---|
| `session_meta` | `id` (thread), `session_id` (root thread), `forked_from_id?`, `parent_thread_id?`, `timestamp`, `cwd`, `originator`, `cli_version`, `model_provider?`, `creator_account_id?` [CX protocol.rs L3592] |
| `turn_context` | `turn_id?`, `cwd`, `model`, `effort?` [CX L3771] |
| `event_msg` + `payload.type:"token_count"` | `info: TokenUsageInfo?`, `rate_limits: RateLimitSnapshot?` [CX L2723] |
| `event_msg` + `payload.type:"user_message"` | `message` (prompt text) [CX L2945] |
| `token_usage_record` (newer) | `thread_id`, `turn_id`, `session_id`, `root_turn_id`, `response_id`, `model?`, `usage`, `turn_token_usage`, `thread_token_usage` [CX L2619-2655, policy.rs] |

`TokenUsageInfo` = {`total_token_usage`, `last_token_usage`, `last_usage_includes_reasoning?`, `model_context_window?`}. `TokenUsage` = {`input_tokens`, `cached_input_tokens`, `cache_write_input_tokens` (serde default 0), `output_tokens`, `reasoning_output_tokens`, `total_tokens`}. All Confirmed [CX L2619-2668].

```json
{"timestamp":"2026-01-05T10:00:05.000Z","type":"event_msg","payload":{"type":"token_count","info":{"total_token_usage":{"input_tokens":16293,"cached_input_tokens":4480,"cache_write_input_tokens":0,"output_tokens":512,"reasoning_output_tokens":128,"total_tokens":16805},"last_token_usage":{"input_tokens":3100,"cached_input_tokens":1024,"cache_write_input_tokens":0,"output_tokens":210,"reasoning_output_tokens":64,"total_tokens":3310},"model_context_window":258400},"rate_limits":{"limit_id":"codex","primary":{"used_percent":12.0,"window_minutes":300,"resets_at":1767607200},"secondary":{"used_percent":3.0,"window_minutes":10080,"resets_at":1768100000},"credits":null,"plan_type":"plus"}}}
```

**Token semantics.**
- `input_tokens` includes `cached_input_tokens`: Confirmed (Codex `non_cached_input()` = `input - cached` [CX]). Whether it also includes `cache_write_input_tokens` is **Suspected**: only ccusage subtracts it [CC codex/lib.rs]. See Open check 4.
- `reasoning_output_tokens` ⊂ `output_tokens` (informational, "already included in output billing" [CC codex/src/README.md]). Confirmed.

**Cumulative and per-turn.**
- `total_token_usage` is cumulative per thread; `last_token_usage` is the latest response [CX `new_or_append`]. Confirmed.
- `token_count` repeats with unchanged totals: use `last_token_usage` **only when `total_token_usage` advanced**; else saturating diff of totals [CC codex/parser/usage.rs]. Confirmed.
- `info` may be null: keep `rate_limits`.

**Mapping.**
- tool=`codex`; provider=`session_meta.model_provider` (default `openai`); model=latest `turn_context.model` (or `token_usage_record.model`).
- input=`input - cached - cache_write` (saturating; drop the `- cache_write` if Open check 4 disproves it); cache_read=`cached_input_tokens`; cache_write=`cache_write_input_tokens`; output; reasoning=`reasoning_output_tokens`.
- cost_usd=null; session_id=`session_meta.id`; project=`cwd` last segment; ts=line `timestamp`.

**Dedupe.**
- **Updates in place?** No (append-only). **Cumulative?** Yes (see above).
- **One usage source per response.** Codex writes a `token_usage_record` for every response with usage [CX core/src/session/mod.rs `record_response_token_usage`] **and** a `token_count`. Following ccusage [CC codex/src/README.md], the rule is:
  1. Normal usage comes **only from advancing `token_count`** lines.
  2. **Key per response.** If the `token_usage_record` immediately before that `token_count` (no other `token_count` in between) has `usage` equal to the derived delta, the key is `codex:<record.thread_id>:<record.response_id>`. Otherwise it is `codex:<session_meta.id>:t<total_token_usage.total_tokens>`. This second form covers pre-record turns (writers before 0.152), so a mixed file keys each turn exactly once. The cumulative total is unique per advancing snapshot.
  3. A `token_usage_record` alone emits usage **only** for compaction: when its `response_id` equals a `compacted` item's `payload.compaction_response_id` [CX history/src/rollout_payload.rs L528], in either order. It uses the same key `codex:<thread_id>:<response_id>`, so a local compaction whose advancing `token_count` already took that key collapses in the Worker. Remote compactions (no advancing snapshot) now count instead of being lost (#1821).
- Forks and subagents (`forked_from_id`, or a `thread_spawn` parent) copy parent lines. Skip usage between the first `token_usage_record`/`thread_settings_applied` naming **another** `thread_id` and the first one naming the child's own `session_meta.id`. Copied lines keep the parent's id; earlier record-less own turns are kept, and response keys collapse leftover copies. Without an own marker after a foreign one, keep everything (ccusage also prefix-matches against the parent log; not modelled).

**Account.** `$CODEX_HOME/auth.json`: `auth_mode?`, `OPENAI_API_KEY`, `tokens?{id_token (raw JWT), access_token, refresh_token, account_id?}`, `last_refresh?`, `agent_identity?`, `personal_access_token?`, bedrock keys [CX auth/storage.rs L51-76]. May be absent (OS keyring store). JWT claims: `email` (or `https://api.openai.com/profile`.email), `https://api.openai.com/auth`.{`chatgpt_plan_type`, `chatgpt_account_id`} [CX token_data.rs]. Confirmed. Send only account id + email.

## Claude usage endpoint

**Undocumented internal endpoint; may change or vanish.** No Anthropic spec: all Suspected, from MIT clients (URL and beta header are in their source).

- `GET https://api.anthropic.com/api/oauth/usage`; headers `Authorization: Bearer <OAuth token>`, `anthropic-beta: oauth-2025-04-20`, `Accept: application/json`, honest `User-Agent` (`token-diary/<v>`; a missing UA reportedly gets a tighter limit) [CUL fetch-worker.ts][CUM][D2].
- OAuth only. 401 = expired: tell user to run `claude`; never refresh ourselves. 403 = no access. 429 + `retry-after` (seconds or HTTP date): back off, keep last reading [CUM].
- Response, each window optional or null:
  - `five_hour`, `seven_day`, `seven_day_opus`, `seven_day_sonnet`, `seven_day_oauth_apps` = `{utilization: number (0-100 percent), resets_at: ISO-8601 string}` [CUL][CUM].
  - Newer accounts also return `limits[]` = `{kind ("session","weekly_all",…), group?, percent, severity?, resets_at?, is_active, scope{model{display_name}?, surface?}}`. Use it when the legacy windows are null [CUM `parseLimits`].
  - `extra_usage` = `{is_enabled, monthly_limit, used_credits, utilization, currency}`. Amounts are minor units (cents) per [CUL].
- Plan: from `oauthAccount.organizationType`/`organizationRateLimitTier`, not this response.
- Zero-call option: Claude Code caches this body in `.claude.json` `cachedUsageUtilization` = `{fetchedAtMs, accountUuid, utilization}`; read it first, fetch only if stale or another account [CUM]. Suspected, one client.
- Enterprise accounts may get no data [D2]. Suspected.

## Codex rate limits

Taken from `event_msg` `token_count` → `payload.rate_limits` [CX protocol.rs L2723-2800]. Confirmed:

| Field | Type / meaning |
|---|---|
| `limit_id`, `limit_name` | string? (several snapshots can exist; values CAN'T VERIFY) |
| `normal_model_slug` | string?, metadata only |
| `primary`, `secondary` | `RateLimitWindow?` |
| `.used_percent` | f64, "can exceed 100" |
| `.window_minutes` | i64? (300 = 5 h, 10080 = weekly are the values seen) |
| `.resets_at` | i64?, Unix **seconds** |
| `credits` | `{has_credits, unlimited, balance: string?}` |
| `individual_limit` | `SpendControlLimitSnapshot?` = `{unit: "credit"\|"usd" (camelCase enum, default credit), limit: string, used: string, remaining_percent: i32, resets_at: i64}` |
| `spend_control_reached` | bool? |
| `plan_type` | string? |
| `rate_limit_reached_type` | `rate_limit_reached`, `workspace_{owner,member}_{credits_depleted,usage_limit_reached}` |

- Slot by `window_minutes` (≤300 → 5 h, 10080 → weekly), not position. Suspected [D3].
- Keep the current reading **per `limit_id`** (newest non-null `rate_limits` with that id; a null id is its own bucket), so snapshots of different limits never mix. Account cards use `limit_id` `codex` (Suspected; see Open check 4). A reading is stale after `resets_at`.
- Draft conflict resolved: only `resets_at` exists (no `resets_in_seconds`). `chatgpt.com/backend-api/wham/usage` [D3] is not used (not an allowed outbound call).

## OpenCode

Repo `anomalyco/opencode` (`sst/opencode` redirects), branch `dev`.

**Paths.** Confirmed [OC global-roots.ts, database-path.ts]:
- Data dir `$XDG_DATA_HOME/opencode`, else `<home>/.local/share/opencode` on **every OS** (Windows: `%USERPROFILE%\.local\share\opencode`).
- DB `$OPENCODE_DB` (relative → under data dir), else `opencode.db` (channels `latest`, `dev`, `beta`, `next`, `prod`, or `OPENCODE_DISABLE_CHANNEL_DB=1`), else `opencode-<channel>.db`. Read `opencode*.db`.
- `OPENCODE_DATA_DIR`/`OPENCODE_HOME` are **not** OpenCode variables (absent from its source; the first is a ccusage option). Corrects draft B.
- WAL mode (`-wal`, `-shm`): open read-only with a busy timeout, never `immutable=1`.

**Storage generations** (detect via `sqlite_master`):

| Generation | Where | Usage row |
|---|---|---|
| Legacy JSON (≤1.1) | `storage/message/<sessionID>/<messageID>.json` | file = v1 message JSON [CC opencode/loader/files.rs] |
| SQLite v1 (1.2+) | tables `session`, `message(id, session_id, time_created, data)`, `part` | `message.data` = v1 JSON |
| SQLite v2 (2.x) | `session_v2`, `session_message(id, session_id, type, seq, time_created, time_updated, data)`, `session_part(message_id, session_id, ordinal, type, call_id, …, data)`, PK (`message_id`, `ordinal`), no `id` | rows with `type` `assistant` or `compaction` [OC session/sql.ts] |

**v1 assistant message (JSON file or `message.data`).** Confirmed [OC schema/v1/session.ts L453-486]: `id`, `sessionID`, `role:"assistant"`, `time{created (ms), completed?}`, `modelID`, `providerID`, `path{cwd, root}`, `cost`, `tokens{total?, input, output, reasoning, cache{read, write}}`, `finish?`.

**v2 `session_message.data`.** Confirmed [OC schema/session-message.ts L224-254, token-usage.ts, model.ts]:
- `model{id, providerID, variant?}`, `cost?` (USD), `tokens?{input, output, reasoning, cache{read, write}}`, `time{created (ms), firstToken?, streamed?, completed?}`, `finish?`, `content[]` (now empty; parts in `session_part`).
- Compaction rows: `running` has no `cost`/`tokens`; `completed` and `failed` both carry them [OC session-message.ts L256-296]. Count only `completed`, as ccusage does (#2050: failed ones may lack a model). A billed failed compaction is a known undercount.
- Draft B's `cache_read`/`metadata.assistant` shapes are wrong: both generations use `tokens.cache.read/write`.

```json
{"model":{"id":"example-model","providerID":"openrouter"},"cost":0.0021,"tokens":{"input":1200,"output":85,"reasoning":0,"cache":{"read":300,"write":0}},"time":{"created":1765000000000,"completed":1765000004000},"content":[]}
```

**Mapping.**
- tool=`opencode`; provider=`providerID` / `model.providerID`; model=`modelID` / `model.id`.
- tokens `.input`, `.output`, `.cache.read`, `.cache.write`, `.reasoning`. Reasoning separate from output? CAN'T VERIFY (`total()` sums all five, so likely separate).
- cost_usd=`cost` (Common zero-cost rule); session_id=row `session_id`/`sessionID`; ts=`time.created` (ms).
- project: v1 `path.cwd`; v2 `session_v2.directory`, stored with `/` even on Windows [OC database/path.ts].
- `claude-agent` rows exist **only in v2** `session_message` (never in legacy JSON or v1). Each links to a Claude Code session via `content[].native.sessionID`, or, when `content` is empty, the first `session_part` (by `ordinal`) with a non-empty `data.native.sessionID` [CC opencode/src/README.md]. Skip such a row **only if** this agent collects that Claude session id on this device; otherwise keep it. One OpenCode row sums several API calls.

**Dedupe.**
- Key `opencode:<message id>`. **Updates in place?** Yes (rewritten while streaming): upsert, replace counts. DB rows beat legacy JSON with the same id.
- v2 forks copy parent rows (new ids, same `seq`). `session_v2.fork_boundary` is **JSON** `{type:"before"|"through", messageID}` [OC schema/session-fork.ts, session/sql.ts L39]. Resolve `messageID` to its `seq` in the parent (`fork_session_id`). The cutoff is that seq for `through`; for `before` it is the parent's greatest `seq` below it (seqs can be sparse). Skip fork rows with `seq` ≤ cutoff. If it is unresolvable, or there is no `seq` column, keep every row [CC opencode/loader/forks.rs].
- **Cumulative?** No. `session_v2.tokens_*`/`cost` are session totals (fallback only); a fork's counters start at 0 and hold only fork-local usage.

## Kilo Code

Kilo is now an OpenCode fork (`Kilo-Org/kilocode`). The VS Code extension `kilocode.kilo-code` v7.x uses that backend [KC]; the old Cline/Roo-based extension is `Kilo-Org/kilocode-legacy`.

**Kilo CLI / current extension (SQLite).** Confirmed [KC core/src/global.ts, database/database.ts L51-64, session/sql.ts]:
- Data dir `$XDG_DATA_HOME/kilo`, else `~/.local/share/kilo` on every OS; docs agree [KC session-history.md L149-154].
- DB `$KILO_DB`, else `kilo.db` (channels `latest`, `beta`, `prod`, or `KILO_DISABLE_CHANNEL_DB=1`), else `kilo-<channel>.db` (or an old `opencode-<channel>.db`). WAL.
- Tables `session` (`tokens_*`, `cost`), `message(id, session_id, data)`, `part`, `session_message(id, session_id, type, seq nullable, data)`: same payloads as OpenCode, reuse its parser (`time.created` ms) [CC kilo/parser.rs]. `KILO_DATA_DIR` is ccusage-only.
- Key `kilo:<message id>`; merge rule as OpenCode. Imported legacy sessions have `providerID`/`modelID` `"legacy"` and zero tokens [KC legacy-migration/…/messages.ts]: skip.

**Legacy extension (`ui_messages.json`).** Confirmed [KL]:
- `<user dir>/User/globalStorage/kilocode.kilo-code/tasks/<taskId>/{ui_messages,api_conversation_history,task_metadata}.json` [KL globalFileNames.ts]; `customStoragePath` setting can move it [KL utils/storage.ts].
- User dir (ccusage Cline pattern [CC cline/paths.rs]; Suspected for Kilo): Windows `%APPDATA%\<Editor>`, macOS `~/Library/Application Support/<Editor>`, Linux `${XDG_CONFIG_HOME:-~/.config}/<Editor>`; Editor ∈ `Code`, `Code - Insiders`, `Cursor`, `Windsurf`, `VSCodium`.
- Array of `{ts (ms), type:"ask"|"say", say?, text?, partial?, apiProtocol?, …}` [KL types/message.ts L280]. Usage row: `say:"api_req_started"`, `text` = **JSON string** `{request?, tokensIn?, tokensOut?, cacheWrites?, cacheReads?, cost?, usageMissing?, inferenceProvider?, cancelReason?, streamingFailedMessage?, apiProtocol?}` [KL vscode-extension-host.ts L1393].
- Placeholders carry only `apiProtocol`: skip them and `partial:true` [KL consolidateTokenUsage.ts]. **Updates in place?** Yes (`text` rewritten on finish): key `kilo:<taskId>:<ts>`, upsert.
- Extra small costs: `say:"condense_context"` → `contextCondense.cost`; fast-apply asks → `fastApplyResult.{tokensIn,tokensOut,cost}`.
- Model/provider not in the file; history has only `apiConfigName` (profile name) [KL types/history.ts]. Cline writes `modelInfo{modelId, providerId}` [CC cline/parser.rs]; for legacy Kilo CAN'T VERIFY. Fallback model `unknown`, cost null.
- `tokensIn` excludes cache (Suspected; `openai` protocol may include it, cf. ccusage #1977).

**Mapping (legacy).** tool=`kilo_code`, provider=`inferenceProvider`|null, model=`unknown`, input/output/cache_read/cache_write=`tokensIn`/`tokensOut`/`cacheReads`/`cacheWrites`, reasoning=null, cost_usd=`cost`|null, session_id=`<taskId>`, ts=`ts`, project=CAN'T VERIFY (`workspace` is in VS Code globalState).

## Pi

Repo `earendil-works/pi` (`badlogic/pi-mono` redirects). Package `packages/coding-agent`.

**Paths.** Confirmed [PI config.ts L604-691, session-manager.ts L590-596, L1099-1100]:
- Agent dir `$PI_CODING_AGENT_DIR` else `~/.pi/agent`; sessions `<agent dir>/sessions/` or `$PI_CODING_AGENT_SESSION_DIR`. Rebrands use `<APP>_CODING_AGENT_DIR`. `PI_AGENT_DIR` is ccusage-only (resolves draft conflict).
- File `sessions/--<cwd, / \ : → ->--/<ISO ts, : . → ->_<sessionId>.jsonl`, e.g. `--home-user-demo--/2026-12-04T10-00-00-000Z_<id>.jsonl`.
- Skip `subagent-artifacts/` paths (duplicates) [CC pi README].

**Record shape.** Confirmed [PI docs/session-format.md, message-types.md]:
- Header `{"type":"session","version":3,"id","timestamp"(ISO),"cwd","parentSession"?}`; entries `{type, id, parentId, timestamp(ISO)}`.
- Usage carriers: `message` with role `assistant` (`api`, `provider`, `model`, `usage`, `stopReason`, `timestamp` ms) or `toolResult`; `usage` entries (`kind` e.g. `cache_warm`, unknown kinds count; `provider`, `model`); `compaction`/`branch_summary` with optional `usage`.
- `Usage` = `{input, output, cacheRead, cacheWrite, cacheWrite1h?, reasoning?, totalTokens, cost{input, output, cacheRead, cacheWrite, total}}`.
- `reasoning` **is already included in `output`**. `cacheWrite1h` is a subset of `cacheWrite`.
- User prompt: role `user`, `content` = string or `[{type:"text", text}|image]`.

```jsonl
{"type":"session","version":3,"id":"sess-example-01","timestamp":"2026-12-04T10:00:00.000Z","cwd":"/home/user/demo"}
{"type":"message","id":"e5f6a7b8","parentId":null,"timestamp":"2026-12-04T10:00:04.000Z","message":{"role":"assistant","api":"example-api","provider":"openrouter","model":"example/model","usage":{"input":900,"output":120,"cacheRead":0,"cacheWrite":0,"reasoning":40,"totalTokens":1020,"cost":{"input":0.001,"output":0.0006,"cacheRead":0,"cacheWrite":0,"total":0.0016}},"stopReason":"stop","timestamp":1765062004000}}
```

**Mapping.**
- tool=`pi`; provider=`message.provider` (else last `model_change.provider`); model=`message.model` (else `model_change.modelId`).
- input/output/cache_read/cache_write = `input`/`output`/`cacheRead`/`cacheWrite`; reasoning=`reasoning`|null (never add to output).
- cost_usd=`cost.total` if finite and ≥0, else null; then the Common zero-cost rule.
- session_id=header `id`. project=last segment of header `cwd`. ts=`message.timestamp` (ms), else the entry `timestamp`.

**Dedupe.**
- **Updates in place?** No (append-only; byte cursor). **Cumulative?** No. Key `pi:<header id>:<entry id>`.
- Forks (`parentSession`, a full local path: never sent) copy the parent's branch under a new id: drop the leading prefix matching the parent (timestamp, model, tokens, cost) [CC pi README]. Abandoned branches stay counted (billed).

## Privacy

Only these leave the PC: counts, model and provider ids, the project folder name, a 60-char title, the device name, and the account id + email (ARCHITECTURE-ESSENTIALS). The rules below are mandatory for tasks 09/10.

- **Allow-list build.** Build each ingest event field by field from the Event fields above. Never serialize, spread or forward a parsed record, its `data`/`payload`/`message` object, or an "extra" map.
- **Required test.** Every fixture set has a canary prompt string, a canary response/tool-output string and a canary credential. A test parses all fixtures and serializes every ingest batch exactly as it is sent. It fails if any canary, or any full fixture path, appears in a batch. A title test checks that only the allowed ≤60-char prefix of the first human prompt appears.

**Never send.** Read only what the mapping needs, and never log these values either:

| Tool | Free text / paths | Credentials (never send or log; read only for account detection or the usage call) |
|---|---|---|
| Claude Code | user `message.content` beyond the title; assistant `message.content`; `toolUseResult`; `data.message.message.content`; `cwd` and the encoded project dir beyond the last segment | `.credentials.json` `claudeAiOauth.*`; Keychain/secret-tool/Credential Manager values; `CLAUDE_CODE_OAUTH_TOKEN`; `ANTHROPIC_API_KEY`. From `.claude.json`, read only `oauthAccount` and `cachedUsageUtilization` |
| Codex | `user_message.message` beyond the title; `response_item` content; `session_meta.base_instructions`; `turn_context` instructions; `cwd` | `auth.json` `OPENAI_API_KEY`, `tokens.{id_token, access_token, refresh_token}`, `personal_access_token`, `agent_identity`, bedrock keys. Decode the `id_token` claims locally, for email, account and plan only |
| OpenCode / Kilo DB | `part.data` and `session_part.data` (text, tool output); `content[]`; `native.*` (`native.sessionID` may be read locally for the claude-agent link); compaction `summary`; `session.title`/`session_v2.title` (AI-written, **not** sent); `directory`/`path.cwd` | provider auth files under the data dir: **never opened** |
| Kilo legacy | `ui_messages[].text`, except the parsed numbers of `api_req_started`; `api_req_started.request`; `contextCondense.summary`; `api_conversation_history.json` (not opened) | — |
| Pi | user/assistant `content`; `toolResult.content`; `compaction.summary`; `branch_summary.summary`; header `cwd` beyond the last segment; `parentSession` (full path) | — |

Full paths can contain the OS user name (`/home/<name>`, `C:\Users\<name>`). Only the last segment is sent; split on both `/` and `\`.

**Title source: the first human-typed prompt.** Strip `<…>` tag blocks (e.g. `<command-name>`, `<system-reminder>`, `<local-command-stdout>`), collapse whitespace, and truncate to 60 chars **on the agent**. If nothing qualifies, send no title. The server still enforces `show_titles=false`.

| Tool | First qualifying source | Skip |
|---|---|---|
| Claude Code | first non-sidechain `type:"user"` line whose `message.content` is a string, or its first `{type:"text"}` block | content that is only `tool_result` blocks; `isMeta:true`; text that is entirely an injected tag block (command output, caveats). Field names Suspected |
| Codex | first `event_msg` `user_message.message` [CX L2945] | messages that are entirely injected tags (`<environment_context>`, `<user_instructions>`; Suspected) |
| OpenCode / Kilo DB | v2: the first `session_message` row with `type:"user"` → `data.text` [OC session-message.ts L77]. v1/legacy: the first user message's first `part` of `type:"text"` where neither `synthetic` nor `ignored` is true [OC v1/session.ts L102] | `session_v2.title` (AI-written) |
| Kilo legacy | first `say:"text"` row of `ui_messages.json` (Suspected) | `api_req_started`, asks |
| Pi | first `message` with role `user`: its `content` string, or its first `{type:"text"}` block [PI message-types.md] | `custom_message`, system messages |

## Open checks

Real machine only, via the user's redaction script:
1. Claude: `oauthAccount` keys (incl. `organizationUuid`?), `cachedUsageUtilization`; Windows credential location (file vs Credential Manager).
2. Claude: a transcript with repeated `message.id` lines, a sidechain and a subagent file.
3. Claude endpoint: keys (`five_hour`, `limits[]`, `extra_usage`) and `utilization` scale; user runs it once by hand.
4. Codex: `token_usage_record` lines present? `limit_id` values? Does `input_tokens` include `cache_write_input_tokens` (compare a cache-write turn's `total_tokens`)? `auth.json` vs keyring?
5. OpenCode/Kilo: `sqlite_master` tables (v1 vs v2), one assistant `data` row, real `providerID` strings (Ollama, LM Studio, OpenRouter).
6. Legacy Kilo: one `api_req_started` row (`modelInfo`?) and the globalStorage folder per OS.
7. Pi: header + assistant line; folder encoding of a Windows drive path.

## Sources

Primary, commit-pinned (`gh api repos/<repo>/contents/<path>?ref=<sha>`):
- **[CC]** ryoppippi/ccusage @ `ee57907a`: `rust/crates/ccusage-cli/src/home.rs`; `rust/adapters/{claude,codex,opencode,kilo,cline,pi}/src/**` (paths, parser, dedupe, loader, README). `#NNNN` = ccusage issue cited in its code NOTEs.
- **[CX]** openai/codex @ `8e5955eb`: `codex-rs/protocol/src/protocol.rs` (L2619 TokenUsage, L2657 TokenUsageInfo, L2723 TokenCountEvent, L2729 RateLimitSnapshot, L2772 RateLimitWindow, L2945 UserMessageEvent, L3592 SessionMeta, L3771 TurnContextItem); `codex-rs/history/src/{lib.rs, rollout_payload.rs}`; `codex-rs/rollout/src/{lib.rs, rollout_file_name.rs, compression.rs, policy.rs}`; `codex-rs/utils/home-dir/src/lib.rs`; `codex-rs/login/src/{auth/storage.rs, token_data.rs}`; `codex-rs/features/src/lib.rs`.
- **[OC]** anomalyco/opencode @ `793fe4fd`: `packages/util/src/global-roots.ts`; `packages/cli/src/database-path.ts`; `packages/core/src/{session/sql.ts, database/path.ts}`; `packages/schema/src/{session-message.ts, token-usage.ts, model.ts, v1/session.ts}`.
- **[KC]** Kilo-Org/kilocode @ `a044facb`: `packages/core/src/{global.ts, database/database.ts, session/sql.ts}`; `packages/kilo-docs/pages/code-with-ai/agents/session-history.md`; `packages/kilo-vscode/{package.json, src/legacy-migration/sessions/lib/messages.ts}`.
- **[KL]** Kilo-Org/kilocode-legacy @ `ae046aca`: `src/shared/globalFileNames.ts`; `src/utils/storage.ts`; `packages/types/src/{message.ts, vscode-extension-host.ts, history.ts}`; `packages/core/src/message-utils/consolidateTokenUsage.ts`.
- **[PI]** earendil-works/pi (ex badlogic/pi-mono) @ `203feefb`: `packages/coding-agent/src/{config.ts, core/session-manager.ts}`, `docs/{session-format.md, message-types.md}`.

Secondary, MIT clients (undocumented Claude parts): **[HUD]** jarrodwatts/claude-hud @ `bfcece49` `src/auth.ts`; **[CUL]** canack/claude-usage-line @ `fa5ab6da` `src/{fetch-worker,credentials,platform}.ts`; **[CUM]** yahyashareef48/claude-usage-monitor @ `a411a06a` `src/usageClient.ts`.

From the drafts, not re-read: **[D1]** code.claude.com/docs/en/claude-directory; **[D2]** clauth `src/usage/fetch.rs` (docs.rs 0.5.5); **[D3]** codexusage `src/app/codex_limits.rs` (docs.rs 0.4.0). TokenTracker/tokscale/codeburn not needed.
