# Task 04 review: provider formats spec + fixtures (2026-12-04)

Reviewer, review only. Scope: `docs/architecture/8-formats.md`, `agent/tests/fixtures/**` (incl. `EXPECTED.md`). No real home dir was read and the Claude usage endpoint was not called. Sources were read with `gh api` at the commit SHAs the spec pins.

**Verdict: pass with fixes.** High 3 · Medium 5 (1 of them filed privately) · Low 9. All fixes go in the spec, the oracle or the fixtures. Do them before tasks 09/10 build parsers against this oracle.

## Checked

| # | Claim | Source read | Result |
|---|---|---|---|
| 1 | Claude dirs: `$XDG_CONFIG_HOME/claude` (else `~/.config/claude`) + `~/.claude`, each only if it has `projects/`; `CLAUDE_CONFIG_DIR` replaces both | ccusage `ccusage-cli/src/home.rs` L104-136, `adapters/claude/src/paths.rs` L33 | Confirmed |
| 2 | Claude dedupe: `message.id`+`requestId` global; keep larger total; tie → fast, then `cache_creation`, then cost | ccusage `adapters/claude/src/dedupe.rs` L50-80, L462-475 | Confirmed, with 2 gaps (M1, L1) |
| 3 | Codex `TokenUsage` fields (`cache_write_input_tokens` serde default), `TokenUsageInfo`, `TokenUsageRecord`, `new_or_append` cumulative | openai/codex `protocol/src/protocol.rs` L2619-2720 | Confirmed |
| 4 | Codex `RateLimitSnapshot`/`RateLimitWindow`: `used_percent` f64 can exceed 100, `resets_at` Unix seconds, `credits.balance` string | protocol.rs L2723-2805 | Confirmed; the fixture breaks the `individual_limit` types (M3) |
| 5 | Codex writes `token_usage_record` | `core/src/session/mod.rs` L6183-6207 (`record_response_token_usage`, **every** response with usage) | Confirmed; this drives H2 |
| 6 | Codex `input_tokens` includes `cache_write_input_tokens` | protocol.rs L2821 `non_cached_input = input - cached` (cache_write not subtracted) | Suspected (only ccusage says so; L5) |
| 7 | OpenCode v2 tables `session_v2`, `session_message(type, seq NOT NULL, data)`, `session_part` | anomalyco/opencode `packages/core/src/session/sql.ts` L28-127 | Confirmed; `fork_boundary` is JSON, not an integer (H3) |
| 8 | OpenCode compaction `status` lives in `data`; count only `completed` | `packages/schema/src/session-message.ts` L256-296 | Confirmed location; see L3 |
| 9 | Kilo DB `$KILO_DB` else `kilo.db` else `kilo-<channel>.db` / old `opencode-<channel>.db`; tables `session`, `message`, `part`, `session_message(seq nullable)` | Kilo-Org/kilocode `core/src/database/database.ts` L49-66, `session/sql.ts` L24-144, `global.ts` L12-22 | Confirmed (L4 is a wording fix) |
| 10 | Pi `Usage`: `reasoning` already in `output`, `cacheWrite1h` ⊂ `cacheWrite`; `usage` entries with unknown `kind` count; `toolResult.usage?`; compaction `usage` counts | earendil-works/pi `docs/message-types.md` L72-90, L170; `docs/session-format.md` L115-135 | Confirmed |
| 11 | Claude usage endpoint URL + `anthropic-beta: oauth-2025-04-20` | canack/claude-usage-line `src/fetch-worker.ts` L8, L72-74 | Suspected (one MIT client agrees; there is no Anthropic spec, as the spec says) |
| 12 | OpenCode fork skip, `claude-agent` rule | ccusage `adapters/opencode/src/README.md` L17-21, `loader/forks.rs` | Confirmed; the spec and fixture deviate (H3, M4) |

Fixtures:
- All 24 files parse. The only bad lines are the 4 listed in EXPECTED. All 3 `.sql` files load, and every `data` column is valid JSON.
- Totals I recomputed match: Codex T1 L4/L7 and T4 L7 (`input − cached`); OpenCode v1 `tokens.total` (8400, 1585); `session_v2` ses_v2a totals (7500/620/50/4000/0.01); Kilo `ses_k0001` totals (4700/400/2500/0.01); Pi `totalTokens` (1020, 2090); epoch timestamps vs ISO stamps.
- Only `alex@example.com`, `/home/alex`, `C:/Users/alex` and `FAKE` tokens appear. Nothing looks real.

## Findings

### High
- **H1 — Claude: one response is written as several lines whose usage grows, but the ingest semantics for that are undefined. Confirmed (spec gap).** The spec says Claude "Updates in place? No (append)" and keeps the larger total (S1 L2 has out 5, L3 has out 340). The agent tails files, so it can send L2 before L3 exists. The rules say ingest is "idempotent via a unique dedupe key". If the server does insert-or-ignore, the 5-token row wins and output is badly undercounted. The spec must state the merge rule for every key: Claude → replace if the total is larger (sidechain rule first); OpenCode/Kilo → replace (rewritten while streaming); Codex/Pi → immutable. The oracle needs a test for it: parse L2 alone, then L2+L3, and expect one row with out 340. Kilo already has this test (`snapshots/`).
- **H2 — Codex: `token_usage_record` and `token_count` describe the same response under two different keys. Confirmed (Codex writes a record for every response).** The spec's key rule ("`thread_id:response_id` when present; else `session_meta.id`+`total_tokens`") lets a literal parser emit both. Their keys differ, so server dedupe cannot catch the copy and every response counts twice. The oracle avoids this with a per-file rule ("T3 L5 … rate limits only"), but that rule is not in the spec. ccusage does the reverse: `token_count` is primary, and a record counts only when it matches a `compacted` item's `compaction_response_id`. A `token_count` that accounts for the record just before it takes the record's `response_id` as its key (ccusage `codex/src/README.md`). The spec must pick one precedence rule and write it down (see M5 for why per-file is lossy).
- **H3 — OpenCode v2 `fork_boundary` is JSON `{type:"before"|"through", messageID}`, not a seq number. Confirmed** (`sql.ts` L39 `text({mode:"json"})`, `schema/session-fork.ts`). The fixture uses `fork_boundary INTEGER` = 2, and the spec and EXPECTED say "skip rows ≤ `fork_boundary`". A parser built to this oracle fails on real data. Under ccusage's "unresolvable boundary keeps every row" fallback, that double-counts every fork. The correct cutoff: resolve `messageID` to the parent's `seq`. `through` → that seq. `before` → the parent's greatest seq below it (seqs can be sparse).

### Medium
- **M1 — Claude dedupe key without `requestId`. Confirmed.** ccusage hashes `message.id` + **`sessionId`** + `timestamp` (#1799), not just `message.id`+`timestamp`. It also groups content-block lines of one requestless response through the `parentUuid` chain (#2255), because each block line has its own timestamp. Under the spec's key, a requestless multi-line response counts once per line. Add the session to the key, and either add the chain rule or accept and document the overcount.
- **M2 — privacy: filed in `docs/security/private/04-formats-2026-12-04.md`.**
- **M3 — Codex `individual_limit` fixture types are wrong. Confirmed.** `SpendControlLimitSnapshot` has `limit: String`, `used: String`, `remaining_percent: i32`, `resets_at: i64`. `limits/codex-rate-limits.jsonl` L2 has `"limit":100,"used":40,"remaining_percent":60.0`. A strict serde mirror of Codex rejects that whole snapshot, and the "current reading" falls back to L1. Fix the fixture (`"100"`, `"40"`, `60`) and give the types in the spec table.
- **M4 — OpenCode `claude-agent`: the fixture is in the wrong generation and the rule is too broad. Confirmed.** ccusage README L19: `claude-agent` rows exist **only** in v2 `session_message`. Legacy JSON and the v1 `message` table never hold them. The link is `content[].native.sessionID`, or the first `session_part` with a non-empty `native.sessionID`. The fixture puts it in v1 `msg_v1a0003`. A blanket "skip when Claude Code is collected" drops real usage when that Claude transcript is on another device or was cleaned up after 30 days. Move the fixture row to v2 with a `native.sessionID` part, and skip only rows whose linked Claude session is collected on this device.
- **M5 — Codex per-file precedence drops record-less turns. Suspected.** Per ccusage, a rollout created before records existed (pre-0.152) and resumed by a newer release has record-less turns first and record turns after. The oracle's "file has any `token_usage_record` → ignore all `token_count` usage" drops those early turns. Use per-response precedence (H2) and add a mixed-file fixture.

### Low
- **L1 — Claude tie rules: order and attribution. Confirmed.**
  - ccusage applies the sidechain preference **before** the larger-total rule. The spec lists it last.
  - The S2 L2 copy of `msg_FAKE_B001` has the same totals and timestamp as S1 L4, so which session gets credit depends on scan order. The oracle assumes S1. Spec "first file by path order wins" (ccusage `usage_file_order`).
- **L2 — OpenCode fork session totals. Confirmed** (ccusage README L17). A fork's `session_v2` counters start at zero (fork-local only). The fixture `ses_v2b` totals include the copied row (2300/420/0.0128). They are fallback-only, but should be 800/120/0.0038.
- **L3 — OpenCode schema details.**
  - `session_part` has no `id` column; its key is (`message_id`, `ordinal`). Confirmed.
  - A `running` compaction carries no `cost`/`tokens` in the schema (the fixture gives it some; harmless). Confirmed.
  - A `failed` compaction **does** carry usage, and the spec does not say whether it counts (the request was likely billed). Suspected.
- **L4 — Kilo channel names. Confirmed.** `kilo.db` is used for channels `latest`, `beta` and `prod`, not "stable".
- **L5 — Codex: `input` includes `cache_write`? Suspected, not Confirmed.** Codex's own `non_cached_input()` subtracts only `cached_input_tokens`. Relabel it, and add it to Open check 4.
- **L6 — zero cost differs by tool.** OpenCode maps 0 → null ("price later"); Pi keeps 0 (e0000010). Pick one rule. A suggestion: 0 → null unless the provider is known to be local, so the server prices it.
- **L7 — secret scan.** `sk-ant-oat01-FAKE-…` and the `eyJ….eyJ….FAKE-SIGNATURE` JWT will match gitleaks/psgs token patterns. Add a path allowlist for `agent/tests/fixtures/**` before the scan becomes a CI gate, and keep the `FAKE` marker.
- **L8 — fixtures are minimal records.** Codex `turn_context` omits fields that are required in `TurnContextItem` (`approval_policy`, `permission_profile`, …). This is fine if parsers read only the fields they use, so state "lenient, field-level parsing" in the spec, or a strict mirror will reject every line.
- **L9 — Codex `limit_id`.** Several snapshots with different `limit_id`s can coexist, and "newest non-null" can mix them. Keep the current reading per `limit_id` (the `codex` limit for the account cards).

## Recommendations
1. Add an "Ingest merge rule" line per tool to 8-formats (H1), and a matching oracle case for Claude.
2. Rewrite the Codex dedupe section with one per-response precedence rule (H2, M5), and add a mixed record/record-less fixture.
3. Fix the OpenCode v2 fixture: `fork_boundary` JSON (`{"type":"through","messageID":"msg_v2a0002"}`) and fork-local session totals (H3, L2). Move `claude-agent` to v2 with a `native.sessionID` part (M4).
4. Fix the Claude requestless key (M1) and the tie-rule order and attribution (L1).
5. Fix the types in `codex-rate-limits.jsonl` `individual_limit` (M3).
6. Act on the private privacy note (M2) before the parsers in tasks 09/10.
7. Lows: fold them into the same fix pass. None blocks.

## Outcomes (R1c fix round, 2026-12-04)

Each fix was re-verified with `gh api` at the pinned SHAs: ccusage `claude/src/dedupe.rs` L68-83 and `paths.rs` L117; ccusage `codex/src/README.md` and `opencode/loader/forks.rs` L49-81; codex `core/src/session/mod.rs` L6183 and `history/src/rollout_payload.rs` L528; opencode `schema/src/session-fork.ts` and `session-message.ts` L77, L256-296.

| Finding | Outcome |
|---|---|
| H1 | Fixed. New "Common rules → Ingest merge rule": on a key conflict, the Worker ingest SQL replaces the row only if the token total is larger (on equal totals it fills a null cost). The Claude section states that one response's lines share the key. |
| H2 | Fixed. Codex uses one usage source (advancing `token_count`). The key per response is `codex:<thread_id>:<response_id>` when the record immediately before matches, else `codex:<session_meta.id>:t<total_tokens>`. A `token_usage_record` counts alone only for compaction (`compaction_response_id`), under the same key. |
| H3 | Fixed. `fork_boundary` is JSON `{type, messageID}`, resolved to the parent's seq (`through` = that seq, `before` = the greatest parent seq below it). Unresolvable → keep all rows. |
| M1 | Fixed. A requestless key is `claude:<sessionId>:<message.id>:<timestamp>`. The block-chain grouping (#2255) is not modelled; the overcount is documented. |
| M2 | Fixed (user approved, Q47). New `## Privacy`: allow-list build rule, required canary test, a per-tool "Never send" table with credentials, Windows path handling, and a per-tool title-source table. |
| M3 | Fixed in spec. `individual_limit` types are given (`limit`/`used` string, `remaining_percent` i32, `resets_at` i64). The fixture change is listed below. |
| M4 | Fixed. `claude-agent` exists only in v2, linked via `native.sessionID` (content or first part). Such a row is skipped only if that Claude session is collected on this device. |
| M5 | Fixed via H2 (per-response keys; record-less turns are keyed by cumulative total). The fork rule keeps record-less own turns. |
| L1 | Fixed. The sidechain rule runs before larger-total; on an exact copy, the first file in path order wins. ccusage's speed/cache/cost tie-breaks are noted as not modelled. |
| L2 | Fixed. Fork `session_v2` counters are fork-local. |
| L3 | Fixed. `session_part` PK is (`message_id`, `ordinal`) with no `id`; `running` carries no usage; `failed` carries usage but is not counted (follows ccusage), noted as an undercount. |
| L4 | Fixed. Channel lists are now exact for Kilo and OpenCode. |
| L5 | Fixed. "input includes cache_write" is relabelled Suspected and added to Open check 4. Reasoning ⊂ output is now Confirmed (ccusage codex README). |
| L6 | Fixed. One rule: cost 0 → null, except for local providers (`ollama`, `lmstudio`, `llama.cpp`). |
| L7 | Skipped (not spec). It is a CI/secret-scan config item: allowlist `agent/tests/fixtures/**` and keep the `FAKE` marker. Owner: whoever adds the scan gate. |
| L8 | Fixed. "Lenient, field-level parsing" is a Common rule. |
| L9 | Fixed. The current rate-limit reading is kept per `limit_id`. |

## Spec changes for fixtures (B1 must apply to fixtures + EXPECTED.md)

1. **Claude (H1):** add an oracle case where S1 L2 is parsed alone (1 row, out 5), then L2+L3 is parsed as the next batch. Expect one row for key `claude:<msg>:<req>` with out 340 after the merge (larger total wins).
2. **Claude (M1/L1):** EXPECTED key strings become `claude:<message.id>:<requestId>`. Add one requestless line pair (same `message.id`, same `sessionId`, different timestamps) and expect 2 rows (documented overcount). The `msg_FAKE_B001` copy is credited to the first file in path order.
3. **Codex (H2/M5):** EXPECTED keys become `codex:<thread_id>:<response_id>` or `codex:<session_id>:t<total_tokens>`. Remove the per-file "rate limits only" rule. Add a mixed rollout: two record-less turns, then two turns each preceded by a matching `token_usage_record`. Expect 4 rows: 2 `t…` keys and 2 response keys. Add one compaction (`token_usage_record` + `compacted` with `compaction_response_id`, no advancing snapshot) and expect 1 row.
4. **Codex (M3):** `limits/codex-rate-limits.jsonl` L2 `individual_limit` becomes `"limit":"100","used":"40","remaining_percent":60`. Add a second `limit_id` snapshot and expect a current reading per `limit_id` (L9).
5. **OpenCode (H3/L2):** `fork_boundary` becomes a TEXT JSON `{"type":"through","messageID":"msg_v2a0002"}`, and the skip rule in EXPECTED becomes the seq resolution. Add a `before` case with sparse seqs. `ses_v2b` totals become 800/120/0.0038.
6. **OpenCode (M4):** move the `claude-agent` row from v1 `msg_v1a0003` to a v2 `session_message` row with empty `content` plus a `session_part` (ordinal 0) whose `data.native.sessionID` equals a Claude fixture session id. Expect it skipped when that Claude fixture is collected, and kept when it is not.
7. **OpenCode (L3):** `session_part` has no `id` column (PK `message_id, ordinal`). Drop `cost`/`tokens` from the `running` compaction. Add a `failed` compaction with usage and expect it not counted.
8. **Zero cost (L6):** Pi e0000010 cost 0 → expect `cost_usd` null (non-local provider). Add one OpenCode row with `providerID` `ollama` and cost 0 → expect 0.
9. **Privacy (M2), fixtures must add:**
   - per tool, one canary prompt (`CANARY-PROMPT-<tool>-…`), one canary assistant/tool-output string (`CANARY-OUTPUT-<tool>-…`) and, where the tool has credentials (Claude, Codex), a `FAKE` canary token;
   - a Claude first-user line that is only `tool_result` blocks, plus an injected `<command-name>`/`<local-command-stdout>` line before the real prompt (expected title = the real prompt, ≤60 chars);
   - a Windows-style path (`C:\Users\alex\proj\demo`) in one Claude `cwd`, one OpenCode `directory` (stored `C:/Users/alex/proj/demo`) and a Pi `parentSession` (expected project `demo`, full path never in output);
   - a `session_v2.title` with a distinct canary (`CANARY-AITITLE`) that must not appear.
   EXPECTED.md gets a "never in any batch" list of all canaries and full paths.
