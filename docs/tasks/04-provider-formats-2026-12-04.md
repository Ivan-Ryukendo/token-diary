# Task 04: Verify provider log formats + build fixtures (2026-12-04)

Branch `feat/04-provider-formats` from `feat/03-mockups` (main lacks the locked design; user merges in order). Status: approved (user, 2026-12-04, "Go").
Rules: `docs/ARCHITECTURE-ESSENTIALS.md` and `docs/TEAM.md` hard stops apply.

## Decisions (user, 2026-12-04)
1. Own parsers; learn formats from ccusage/TokenTracker/tokscale/codeburn docs and source (MIT), no copying.
2. Tools: Claude Code, Codex, OpenCode (SQLite 1.2+ and legacy JSON), Kilo Code (VS Code JSON + CLI SQLite), Pi.
3. Record per event: tool, model provider, model, tokens (input/output/cache read/cache write/reasoning), cost if logged, session id, project, first prompt (→ 60-char title on agent), timestamp, stable source id for dedupe.
4. Also confirm: the Claude account ID/email location, the undocumented Claude usage endpoint (URL, headers, response shape, plan field), Codex rate-limit fields.

5. Synthetic fixtures only for now (user, 2026-12-04, Q38). Redacted real samples are deferred: when needed, the orchestrator gives the user a redaction command to run themselves and the user checks the output before it enters the repo. Agents still never read real home dirs (hard stop), so they cannot do this step for the user.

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
- Review summary: —

## Repeat on each environment
| Step | Environment | Done |
|---|---|---|
| none | | |

## Mockups
Asked: no.

## Contract
### Phase 1
- `docs/architecture/8-formats.md`: one section per tool with path table, record shape, field → event mapping, dedupe key, version notes.

## Status

## Not in scope
- Parser code (tasks 09, 10).
