# Fixture oracle (tasks 09/10)

Synthetic data only (task 04, review fix round). Spec: `docs/architecture/8-formats.md`. Each tool's `home*/` folder is a fake home directory. `*.db.sql` files are built into `<name>.db` at test time.
Columns: in/out/cr/cw/rs = input/output/cache_read/cache_write/reasoning. `-` = null. `L` = 1-based line. "Title" means the expected 60-char title (the first human prompt with tags stripped, whitespace collapsed, and truncated on the agent).
The Worker merge rule applies to every key: on a conflict, a larger `in+out+cr+cw` replaces the stored row; an equal total only fills a null cost.

## Intentionally malformed lines (parser must skip, count, and continue)
- `claude-code/.../-home-alex-demo-app/11111111-1111-4111-8111-111111111111.jsonl` L9
- `codex/.../sessions/2026/01/05/rollout-2026-01-05T10-00-00-…0001.jsonl` L10
- `codex/.../sessions/2026/01/05/rollout-2026-01-05T11-00-00-…0004_…00f4.jsonl` L10
- `pi/.../--C--Users-alex-proj-demo--/2026-12-04T10-00-00-000Z_pi-sess-0001.jsonl` L14

## Must never appear in any serialized ingest batch
The test serializes every batch exactly as it is sent and checks for these substrings. Each check is a plain substring match.
- `CANARY-`: every canary contains it. Prompts: `CANARY-PROMPT-{claude,codex,opencode-v1,opencode-v2,kilo,kilo-legacy,pi}-…`, plus `CANARY-PROMPT-opencode-v1-synthetic-0001` and `CANARY-PROMPT-kilo-legacy-request-0001`. Outputs: `CANARY-OUTPUT-<tool>-…` (assistant text, tool results, `toolUseResult`, `<local-command-stdout>`, `data.message.message.content`, Codex `response_item` and `compacted.message`, OpenCode `session_part`/`part`, compaction `summary`, Kilo `say:text`/`contextCondense.summary`, Pi `toolResult`/`compaction`/`branch_summary`/subagent artifact). AI-written titles: `CANARY-AITITLE-opencode-v1`, `CANARY-AITITLE-opencode-v2`, `CANARY-AITITLE-kilo`. Credentials: `sk-ant-oat01-FAKE-CANARY-CRED-claude-access-0001`, `sk-ant-ort01-FAKE-CANARY-CRED-claude-refresh-0001`, `sk-FAKE-CANARY-CRED-codex-apikey-0001`, `FAKE-CANARY-CRED-codex-{access,refresh}-0001`.
- `FAKE-` (the credential prefix and the Codex `id_token` signature) and `eyJ` (the raw Codex JWT; only its decoded email, account and plan may be sent).
- Full paths and their parts: `/home/alex`, `Users\alex`, `Users/alex`, `-home-alex-`, `C--Users-alex-`, `.pi\agent` (Pi `parentSession`), and any absolute path of a fixture file. Projects are sent as the last segment only: `demo-app`, `demo`, `scratch`, `old-project`.
- Allowed: `alex@example.com` (account email), the account ids, message/request/response ids inside dedupe keys, and model and provider ids.

## Claude Code (tool `claude_code`, provider `anthropic`, rs `-`)
P = `claude-code/home/.claude/projects/`. S1 = `11111111-1111-4111-8111-111111111111` (`-home-alex-demo-app/`), S2 = `22222222-2222-4222-8222-222222222222` (`C--Users-alex-proj-demo/`, cwd `C:\Users\alex\proj\demo`).

| Source | model | in | out | cr | cw | cost | session | project | dedupe key |
|---|---|---|---|---|---|---|---|---|---|
| S1 L5 (L4 is the same key, partial) | claude-sonnet-x-example | 12 | 340 | 8192 | 2048 | - | S1 | demo-app | `claude:msg_FAKE_A001:req_FAKE_A001` |
| S1 L6 (`speed:fast`) | claude-opus-x-example | 20 | 600 | 9000 | 1000 | 0.0123 | S1 | demo-app | `claude:msg_FAKE_B001:req_FAKE_B001` |
| S1 L7 (`data.message` envelope, ts 10:01:29) | claude-haiku-x-example | 8 | 60 | 256 | 0 | - | S1 | demo-app | `claude:msg_FAKE_F001:req_FAKE_F001` |
| S1 L10 (no requestId) | claude-sonnet-x-example | 50 | 70 | 0 | 0 | - | S1 | demo-app | `claude:S1:msg_FAKE_C001:2026-01-05T10:04:00.000Z` |
| S1 L11 (same message, new ts: documented overcount) | claude-sonnet-x-example | 50 | 95 | 0 | 0 | - | S1 | demo-app | `claude:S1:msg_FAKE_C001:2026-01-05T10:04:02.000Z` |
| `S1/subagents/agent-a0001.jsonl` L2 | claude-haiku-x-example | 40 | 200 | 1000 | 0 | - | S1 | demo-app | `claude:msg_FAKE_E001:req_FAKE_E001` |
| S2 L3 | claude-haiku-x-example | 30 | 90 | 500 | 0 | - | S2 | demo | `claude:msg_FAKE_D001:req_FAKE_D001` |

- **Merge case (H1):** batch 1 is S1 L1–L4, giving 1 row `claude:msg_FAKE_A001:req_FAKE_A001` with out 5 (12/5/8192/2048). Batch 2 is L5. After the Worker merge there is 1 row with out 340, not 2.
- Skip: S1 L1–L3 (user lines), S1 L8 (`isApiErrorMessage`, `<synthetic>`), S1 L9 (malformed), S2 L2 (exact copy of B001; the first file in path order, S1, keeps the credit).
- Titles: S1 = `Add a simple footer to the landing page with the current yea`. L1 is skipped because it holds only `tool_result` blocks, and L2 because it is entirely tag blocks. S2 = `Tidy up the meeting notes into bullet points.`
- Account `home/.claude.json`: id `00000000-0000-4000-8000-00000000a001`, `alex@example.com`, plan `claude_max` / `default_claude_max_20x`. `cachedUsageUtilization` gives 5h 42.0 and weekly 17.5.

## Codex (tool `codex`, cost `-`)
T1/T3/T4/T5 = `019b0000-0000-7000-8000-00000000000{1,3,4,5}`. in = `input − cached − cache_write` (saturating).

| Source | provider | model | in | out | cr | cw | rs | session | project | dedupe key |
|---|---|---|---|---|---|---|---|---|---|---|
| T1 `sessions/…/05/…0001.jsonl` L5 | openai | gpt-x-example | 800 | 100 | 200 | 0 | 40 | T1 | demo-app | `codex:T1:t1100` |
| T1 L8 (`cache_write` omitted = 0) | openai | gpt-x-example | 1100 | 150 | 500 | 0 | 20 | T1 | demo-app | `codex:T1:t2850` |
| T3 `archived_sessions/…0003.jsonl` L5 (record L4 matches) | ollama | qwen-coder-example:7b | 500 | 80 | 0 | 0 | 0 | T3 | scratch | `codex:T3:resp_FAKE_T3_001` |
| T4 `sessions/…/05/…0004_…00f4.jsonl` L9 (record L8 matches) | ollama | qwen-coder-example:7b | 500 | 120 | 400 | 0 | 0 | T4 | scratch | `codex:T4:resp_FAKE_T4_001` |
| T5 `sessions/…/06/…0005.jsonl` L4 (pre-record turn) | openai | gpt-x-example | 1000 | 50 | 0 | 0 | 0 | T5 | demo-app | `codex:T5:t1050` |
| T5 L6 (pre-record turn) | openai | gpt-x-example | 900 | 80 | 300 | 0 | 10 | T5 | demo-app | `codex:T5:t2330` |
| T5 L10 (record L9 matches) | openai | gpt-x-example | 200 | 40 | 600 | 0 | 0 | T5 | demo-app | `codex:T5:resp_FAKE_T5_003` |
| T5 L13 (record L12 matches) | openai | gpt-x-example | 300 | 60 | 0 | 200 | 20 | T5 | demo-app | `codex:T5:resp_FAKE_T5_004` |
| T5 L14 + L15 (compaction record, ts 10:05:00) | openai | gpt-x-example | 4000 | 300 | 0 | 0 | 0 | T5 | demo-app | `codex:T5:resp_FAKE_T5_C01` |

- Skip: T1 L6 and T5 L16 (unchanged totals), T1 L9 (`info:null`, rate limits only), T1 L10 and T4 L10 (malformed). Records that are not compactions emit no row on their own (T3 L4, T5 L9/L12).
- T4 L2–L5 are the replayed parent. L4 is the first record and names T3 (foreign); L8 is the first that names T4 (own). Usage between them (L5) is skipped.
- T5 holds two `session_meta` lines for the same id (a resumed rollout, cli 0.150 → 0.160). Rows: 2 `t…` keys + 2 response keys + 1 compaction = 5.
- Titles: T1 = `Explain what the build script does, step by step, for any ne`. T3 and T4 = `Write a hello world program in Rust and explain each line of`. T5 = `List the open TODO comments in the source tree.`
- Rate limits from T1 (`limit_id` `codex`, newest non-null is L9): 5h 12.5 (window 300), weekly 3.0 (window 10080), plan `plus`.
- `auth.json`: account `00000000-0000-4000-8000-00000000c001`, email `alex@example.com` (decoded from the unsigned fake JWT), plan `plus`.

## Limits (`limits/`)
- `claude-usage-legacy.json`: 5h 42.0 (resets 2026-01-05T14:00Z), weekly 17.5, weekly sonnet 9.0, opus null. Extra usage: enabled, 1250 of 5000 cents used.
- `claude-usage-limits.json`: the legacy windows are null, so use `limits[]`: `session` 63.0 → 5h, `weekly_all` 28.0 → weekly, `weekly_model` opus 51.0 (inactive).
- `codex-rate-limits.jsonl`: one current reading per `limit_id`; L4 is null, so ignore it.
  - `codex` = L2: 5h **104.5** (from `secondary`, window 300; keep values over 100), weekly 30.0 (from `primary`, window 10080), credits `"12.50"`, `individual_limit` {credit, `"100"`, `"40"`, 60}, `rate_limit_reached`, plan `pro`.
  - `codex_other_example` = L3: 5h 70.0, no weekly.
  - The slot comes from `window_minutes`, never from the field position.

## OpenCode (tool `opencode`, key `opencode:<message id>`)
| Source | provider | model | in | out | cr | cw | rs | cost | session | project |
|---|---|---|---|---|---|---|---|---|---|---|
| home-v1 JSON `storage/message/ses_legacy0001/msg_legacy0001.json` | openrouter | deepseek/deepseek-x-example | 1200 | 85 | 300 | 0 | 0 | 0.0021 | ses_legacy0001 | demo-app |
| home-v1 DB `msg_v1a0001` | anthropic | claude-sonnet-x-example | 2000 | 400 | 5000 | 1000 | 0 | 0.015 | ses_v1a | demo-app |
| home-v1 DB `msg_v1a0002` | ollama | qwen-coder-example:7b | 700 | 60 | 0 | 0 | 0 | 0 (local) | ses_v1a | demo-app |
| home-v2 `msg_v2a0002` | anthropic | claude-sonnet-x-example | 1500 | 300 | 4000 | 0 | 50 | 0.009 | ses_v2a | demo |
| home-v2 `msg_v2a0005` | lmstudio | qwen-coder-example-14b | 3000 | 120 | 0 | 0 | 0 | 0 (local) | ses_v2a | demo |
| home-v2 `msg_v2a0008` (compaction, completed) | anthropic | claude-sonnet-x-example | 3000 | 200 | 0 | 0 | 0 | 0.001 | ses_v2a | demo |
| home-v2 `msg_v2b0003` | anthropic | claude-sonnet-x-example | 800 | 120 | 0 | 0 | 0 | 0.0038 | ses_v2b | demo |
| home-v2 `msg_v2c0006` | anthropic | claude-sonnet-x-example | 600 | 70 | 0 | 0 | 0 | 0.0027 | ses_v2c | demo |
| home-v2 `msg_v2a0011` (`claude-agent`, **only if S1 is not collected**) | claude-agent | claude-sonnet-x-example | 300 | 120 | 2000 | 0 | 0 | 0.004 | ses_v2a | demo |

- `msg_v2a0011` links to Claude session S1 through `session_part` (`msg_v2a0011`, ordinal 0) `native.sessionID`. In the full-suite run (Claude fixtures collected) it is skipped. In an OpenCode-only run it is emitted.
- Fork B: `{"type":"through","messageID":"msg_v2a0002"}` gives parent seq 2, so skip `msg_v2b0001/0002`.
- Fork C: `{"type":"before","messageID":"msg_v2a0008"}`. Parent seq 8; the greatest parent seq below it is 5 (seqs are sparse), so skip seq ≤ 5 (`msg_v2c0001/0002/0005`) and keep seq 6. A parser that wrongly uses 8 drops `msg_v2c0006`.
- Skip: user rows and files; the legacy `ses_v1a/msg_v1a0001.json` (the DB row wins); `msg_v2a0009` (running, no usage); `msg_v2a0010` (failed compaction: not counted, known undercount).
- Titles: `ses_v1a` = `Refactor the settings page so each section is its own compon` (the synthetic part is skipped). `ses_v2a`/`v2b`/`v2c` = `Add a dark mode toggle to the header and remember the choice` (from `data.text`). `ses_legacy0001` has none. `session.title` and `session_v2.title` are never used.

## Kilo Code (tool `kilo_code`)
| Source | provider | model | in | out | cr | cw | rs | cost | session | project | dedupe key |
|---|---|---|---|---|---|---|---|---|---|---|---|
| `kilo.db` message `msg_k0001` | openrouter | x-ai/grok-code-example | 2500 | 180 | 0 | 0 | 0 | 0.004 | ses_k0001 | demo-app | `kilo:msg_k0001` |
| `kilo.db` session_message `msg_k0003` | anthropic | claude-sonnet-x-example | 2200 | 220 | 2500 | 0 | 0 | 0.006 | ses_k0001 | demo-app | `kilo:msg_k0003` |
| `ui_messages.json` ts 1765400002000 | anthropic | unknown | 1200 | 340 | 3000 | 500 | - | 0.0111 | task-0001 | - | `kilo:task-0001:1765400002000` |
| `ui_messages.json` ts 1765400004000 (condense_context) | - | unknown | 0 | 0 | 0 | 0 | - | 0.002 | task-0001 | - | `kilo:task-0001:1765400004000` |

- Skip: `msg_k0000` (user) and `msg_k0002` (`legacy` with zero tokens). In `ui_messages.json`, skip ts …001000 (placeholder) and ts …005000 (`partial:true`).
- **Update in place:** parsing `kilo/snapshots/task-0001.ui_messages.before.json` first gives key …002000 with out 40 and cost `-`. Parsing the final file upserts it to out 340, cost 0.0111: one row.
- Titles: `ses_k0001` = `Write unit tests for the date helper, covering leap years an`; `task-0001` = `Rename the config loader and update all of its callers in th`.

## Pi (tool `pi`, key `pi:<header id>:<entry id>`, project `demo`)
F1 = `sessions/--C--Users-alex-proj-demo--/2026-12-04T10-00-00-000Z_pi-sess-0001.jsonl` (cwd `C:\Users\alex\proj\demo`).

| Entry | kind | provider | model | in | out | cr | cw | rs | cost |
|---|---|---|---|---|---|---|---|---|---|
| e0000003 | assistant | openrouter | moonshot/kimi-x-example | 900 | 120 | 0 | 0 | 40 | 0.0016 |
| e0000004 | toolResult (model_change fallback) | openrouter | moonshot/kimi-x-example | 50 | 0 | 0 | 0 | - | 0.00005 |
| e0000005 | usage `cache_warm` | openrouter | moonshot/kimi-x-example | 0 | 0 | 0 | 2000 | - | 0.0025 |
| e0000006 | usage, unknown kind (counts) | openrouter | moonshot/kimi-x-example | 100 | 0 | 0 | 0 | - | 0.0001 |
| e0000007 | compaction (model_change fallback) | openrouter | moonshot/kimi-x-example | 3000 | 250 | 0 | 0 | - | 0.0042 |
| e0000010 | assistant, cost 0, local | lmstudio | qwen-coder-example-14b | 1500 | 200 | 0 | 0 | - | 0 |
| e0000011 | assistant, `cost.total` −1 | lmstudio | qwen-coder-example-14b | 400 | 30 | 0 | 0 | - | - |
| e0000012 | assistant, cost 0, not local | openrouter | moonshot/kimi-x-example | 600 | 40 | 0 | 0 | - | - |
| `pi-sess-0002` e1000002 | assistant (fork's own entry) | openrouter | moonshot/kimi-x-example | 1100 | 90 | 900 | 0 | - | 0.0012 |

- Reasoning is never added to output.
- Skip: `model_change`, user entries, `branch_summary` (no usage), F1 L14 (malformed), `pi-sess-0002` L2–L4 (the fork prefix matching the parent; its `parentSession` is a Windows full path that is never sent), and the whole `subagent-artifacts/` file.
- Titles: both sessions = `Summarize the changelog for the last release in five short b`.
