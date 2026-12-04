# Task 04: Verify provider log formats + build fixtures (2026-12-04)

Branch `feat/04-provider-formats` from `feat/02-skills`. Status: done (2026-12-04), committed locally, not pushed.
Rules: `docs/ARCHITECTURE-ESSENTIALS.md` and `docs/TEAM.md` hard stops apply.

## Decisions (user, 2026-12-04)
1. Own parsers; learn formats from ccusage/TokenTracker/tokscale/codeburn docs and source (MIT), no copying.
2. Tools: Claude Code, Codex, OpenCode (SQLite 1.2+ and legacy JSON), Kilo Code (VS Code JSON + CLI SQLite), Pi.
3. Record per event: tool, model provider, model, tokens (input/output/cache read/cache write/reasoning), cost if logged, session id, project, first prompt (→ 60-char title on agent), timestamp, stable source id for dedupe.
4. Also confirm: the Claude account ID/email location, the undocumented Claude usage endpoint (URL, headers, response shape, plan field), Codex rate-limit fields.

5. Synthetic fixtures only for now (user, 2026-12-04, Q38). Redacted real samples are deferred: when needed, the orchestrator gives the user a redaction command to run themselves and the user checks the output before it enters the repo. Agents still never read real home dirs (hard stop), so they cannot do this step for the user.
6. Review: pass with fixes (3 High, 5 Medium, 9 Low). Fix round started on the spec, then the fixtures. Privacy finding M2 (no per-tool "never send" list and no safe title rule) is fixed in this round (user, 2026-12-04, Q47). Details: `docs/tasks/04-review-formats.md`, plus a private note.

## Phases
| Phase | Goal | Sides | Shippable alone? |
|---|---|---|---|
| 1 | Researcher: per tool, a format spec (paths per OS, env overrides, file/table layout, fields, version differences) + limits endpoint spec, written to `docs/architecture/8-formats.md` | none | yes |
| 2 | Backend: synthetic fixtures per tool/version in `agent/tests/fixtures/<tool>/` matching the spec | Backend | yes |

## Lanes
| Lane | Role | Model, effort | Owns (only these) | Reads | Depends on |
|---|---|---|---|---|---|
| R1 | Researcher | haiku 5.5, low (escalate to sonnet if sources conflict) | `docs/architecture/8-formats.md` | reference/provider-research.md, public docs/source via oc | none |
| B1 | Backend | sonnet 5.5, medium | `agent/tests/fixtures/**` | 8-formats.md | R1 |

## Gates
| Gate | After | Checks | Extra |
|---|---|---|---|
| G1 | phase 2 | fixtures are valid JSONL/JSON/SQLite; no real paths, emails or tokens in them (secret scan) | Reviewer spot-check of spec vs sources |

## Hard stops
Never read a real `~/.claude`, `~/.codex`, OpenCode/Kilo/Pi dirs; never call the Claude usage endpoint with a real token in this task.

## Security
- Checklist areas touched: privacy (what fields exist and must never be sent).
- Sensitive paths changed: none.
- Audit suggested after this task: no.
- Review summary: 1 privacy finding (Medium), fixed in the spec this round (user Q47). Code-level enforcement comes in tasks 09/10.

## Repeat on each environment
| Step | Environment | Done |
|---|---|---|
| none | | |

## Mockups
Asked: no.

## Contract
### Phase 1
- `docs/architecture/8-formats.md`: one section per tool with path table, record shape, field → event mapping, dedupe key, version notes.
### Phase 2
- `agent/tests/fixtures/EXPECTED.md`: the test oracle. It lists the events each file must produce (keys in the spec's `claude:`/`codex:`/`opencode:`/`kilo:`/`pi:` formats), what to skip, the expected titles, the merge cases, the intentionally malformed lines, and the "Must never appear in any serialized ingest batch" list (all `CANARY-` strings, `FAKE-` credentials, the raw JWT, full paths).
- `claude-code/home/`: `.claude.json` (account), `.claude/.credentials.json` (fake token), and `.claude/projects/<encoded cwd>/<session>.jsonl` (2 sessions, one with a Windows cwd under `C--Users-alex-proj-demo/`), plus `<session>/subagents/*.jsonl`.
- `codex/home/.codex/`: `sessions/YYYY/MM/DD/rollout-*.jsonl` (a normal session, a fork with the `_<rolloutId>` name, and a mixed record/record-less rollout with a compaction), `archived_sessions/rollout-*.jsonl`, and `auth.json`.
- `opencode/home-v1/.local/share/opencode/` (legacy `storage/message/**.json` and `opencode.db.sql` v1) and `opencode/home-v2/.../opencode.db.sql` (v2: JSON `fork_boundary` through/before, `claude-agent` row linked via `session_part` `native.sessionID`).
- `kilo/home/.local/share/kilo/kilo.db.sql`, `kilo/home/.config/Code/User/globalStorage/kilocode.kilo-code/tasks/<id>/ui_messages.json`, and `kilo/snapshots/*.before.json` (the earlier version of a file updated in place).
- `pi/home/.pi/agent/sessions/--C--Users-alex-proj-demo--/<ts>_<id>.jsonl` (a session and its fork) and `subagent-artifacts/` (to skip).
- `limits/`: `claude-usage-{legacy,limits}.json` (endpoint bodies) and `codex-rate-limits.jsonl`.
- SQLite fixtures are plain `.sql` files; tests build `<name>.db` from them at test time. There are no binary files.

## Status
- B1 (2026-12-04): fixtures + EXPECTED.md done; 24 fixture files. All JSON/JSONL parse except the 4 intentional bad lines; all 3 `.sql` files load in sqlite 3.47. Only `@example.com` addresses.
- B1 fix round (2026-12-04): applied all 9 items in `04-review-formats.md` "Spec changes for fixtures" and re-validated.
- B1 deviation: item 8 asked for Pi e0000010 → null, but e0000010 is `lmstudio` (local), so it keeps 0 under the spec's zero-cost rule. A non-local cost-0 entry, e0000012 (openrouter) → null, was added instead. Still unconfirmed against real samples: Pi `usage`/`compaction` shape, Codex `compacted` shape, v2 compaction `status` location, OpenCode v2 user `data.text`.

## Not in scope
- Parser code (tasks 09, 10).
