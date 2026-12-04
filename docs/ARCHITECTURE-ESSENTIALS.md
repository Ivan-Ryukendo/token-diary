# Architecture Essentials

Read every session. These rules hold unless the user overrides one in the current session. Strict token mode: keep this under ~8 KB.

## Doc precedence
When docs disagree, the higher one wins. Fix the lower doc in the same session, or flag it.
1. The user's explicit instruction in the current session
2. This file: rules
3. `docs/PRD.md`: scope
4. `docs/ARCHITECTURE.md`: how
5. `docs/DESIGN.md`: visual
6. `docs/FILE-STRUCTURE.md`: where
7. `docs/ROADMAP.md`: when
8. `docs/TASKS.md` and its cards: who builds what
9. `docs/PROGRESS.md`: status only, never a rule
10. `docs/reference/`: reference only

## Session protocol
1. `AGENTS.md`, then this file, then `docs/PROGRESS.md`
2. Only the PRD and ARCHITECTURE area files the task touches
3. `docs/FILE-STRUCTURE.md` before creating any file; `docs/DESIGN.md` before frontend work
4. Work in phases: finish a layer, then one check pass, then commit
5. Session end: update PROGRESS (status line, one dated log line). A new decision goes into its owning doc plus the PROGRESS decision log.

## Sides
| Side | Discipline | Paths |
|---|---|---|
| Backend | Minimal: smallest complete change, reuse before adding, no speculative options. Never cut validation at trust boundaries, error handling that prevents data loss, or security. ponytail on. | `server/src/`, `server/migrations/`, `server/test/`, `agent/`, `widgets/`, `.github/` |
| Frontend | Design-led: follow DESIGN.md; accessibility floors; real loading/empty/error states; mobile-first (family checks on phones). Lane prompt starts with "stop ponytail". | `server/web/`, `docs/design/` |

Cross-side task: backend part first, then frontend. Never both in one pass.

## Non-negotiable rules
- Privacy: the agent never sends OAuth tokens, API keys, cookies or full prompt text. It sends only counts, model/provider IDs, project folder name, a session title (first ~60 chars of the first prompt, truncated on the agent), the device name, and the account ID + email.
- Per-device opt-out (tools, model providers) is applied on the agent, before anything is sent.
- One deployment = one household or team. No telemetry or calls to any project-owned service. The only outbound calls are: agent → own Worker, agent → Anthropic usage endpoint (≤ every 5 min), Worker → LiteLLM price JSON (cron, cached).
- Authorization is server-side per response: admin sees all. A member sees their own details, plus others' only in transparent mode. Private mode returns aggregates/presence only. `show_titles=false` strips titles everywhere.
- Every API route is authenticated: ingest = device token; dashboard = user session cookie (admin/member, PBKDF2 passwords, invites); widget = read-only widget key. Default deny. Checks happen in the Worker, never only in the UI.
- Device tokens, widget keys and pairing codes are random and stored only as SHA-256 hashes. Pairing codes expire in 10 min and work once.
- All SQL is parameterized (D1 `prepare().bind()`). There is no string-built SQL.
- Ingest validates every field (types, lengths, ranges), caps batch size, and is idempotent via a unique dedupe key.
- LiteLLM price data is untrusted: validate its shape, store the last good copy in D1, and fall back to it.
- Stay on the Cloudflare free tier (Workers, D1, Cron Triggers, static assets). No paid features.
- The agent is light: idle ~5 MB RAM, ~0% CPU. It sleeps on file-watch events and never busy-polls.
- Tests use fixture logs only, never a real `~/.claude`, `~/.codex` etc. Fixtures are synthetic or redacted.

## Safety
- Ask before push, PR, dependency or skill install, paid tier, deploy, or any shared or production data change. Show SQL + a rolled-back dry-run first.
- Never merge, never push to the main branch, never run fixtures against production data.
- Security and data-loss findings go to the user first.
- Never weaken security to make an error or check go away. Enforce every rule on the server, never only in the UI.
- Secrets: never in client code, the repo, docs or logs; show only the first 4 characters; never ask anyone to paste one; a leaked one is revoked and replaced.
- Security findings live only in `docs/security/private/` (gitignored). Model, sensitive paths and incident plan: `docs/SECURITY.md`.
- Vet every skill or package before installing; pin versions; no releases newer than 7 days without approval.

## Definition of done
- TEAM.md checks pass (TS typecheck/lint/test/build; cargo fmt/clippy/test; secret scan).
- New non-trivial logic has a test: parsers against fixtures, auth paths, ingest validation, dedupe.
- The card's Contract is written for any API change. Docs that own a changed decision are updated.
- PROGRESS updated; committed locally on the `feat/*` branch.
