# Security

Core doc, committed. Describes the security model and plans, **never open weaknesses**; those live in `docs/security/private/` (gitignored). Rules for agents: the psgs `security.md` reference.

Last audit: never. Next audit: before the first public release (task 16).

## Profile (intake)
| Question | Answer |
|---|---|
| Product type | Self-hosted web dashboard + JSON API (Cloudflare Worker + D1) + cross-platform CLI/background agent (Rust) + Rainmeter skin |
| Real user data / live date | Yes: household or small-team usage metadata (person names, device names, OS usernames, project folder names, session titles, account email). Team use = employee data (user, 2026-12-04, Q35). Owner's deployment goes live after v1; no date |
| User countries | Any (community). Each self-hoster is the data controller for their deployment; README warns team admins about employee-monitoring rules (notice/consent, GDPR) |
| Users under 18 possible | No: all tracked users are adults (user, 2026-12-04). Community README advises care with minors |
| Repo visibility | Public (MIT) |
| Payments / AI calls / uploads | None. Reads local AI-tool logs; calls the Anthropic usage endpoint with the local token (never transmitted) |
| Borrowed code, templates, skills | No copied code. Log formats learned from ccusage/TokenTracker (MIT). LiteLLM price JSON fetched live (untrusted input). Skills: psgs, ponytail, taste, astryx, Emil's (pending scan) |
| Admins and MFA | Per deployment: admin + members (user/password, invite links). App MFA not in P1 (open: consider for team use). Owner account 2FA: confirmed by the owner (details kept private) |

Active checklist areas: auth/sessions, access control, input validation, secrets, logging/privacy, supply chain, rate limiting/cost, headers/CSP, agent-instruction injection (14). Also active: authorization by role and mode (private vs transparent), password storage, invites. Skipped: payments, uploads, AI calls, multi-tenant (one household/team per deployment).
Stack notes: SQL (D1/SQLite), adapted below.

## Model
- Three credentials (see `architecture/4-auth.md`): user session cookie (admin/member, PBKDF2 passwords, invite links), device token (ingest only), widget key (read-only widget endpoint). Default deny. All checks run in the Worker.
- Role + visibility mode are enforced in SQL/handlers for every response. Private mode never returns other people's sessions or titles, even if the UI asks.
- Device tokens, widget keys and pairing codes are stored only as SHA-256 hashes.
- The agent never transmits OAuth tokens, API keys, cookies or prompt text. Session titles are truncated to 60 chars on the agent.
- The agent's config file (device token) is written with user-only permissions.
- Outbound calls are limited to: own Worker, Anthropic usage endpoint (≤ 5 min), LiteLLM price JSON (Worker cron). No telemetry.

## Security-sensitive paths
- `server/src/auth/**`, `server/src/routes/invites*`, `server/src/routes/people*`, `server/src/routes/settings*`, any query that applies role/visibility scoping, `server/src/middleware/**`, `server/src/routes/ingest*`, `server/src/routes/pair*`, `server/src/routes/widget*`
- `server/migrations/**`, `server/wrangler.jsonc`, `.dev.vars*`
- `agent/src/config*`, `agent/src/limits*` (token handling), `agent/src/autostart*`, `agent/src/net*`
- `.github/workflows/**`, `dist-workspace.toml` / cargo-dist config

## Stack notes
SQL (D1 / SQLite, no ORM):
- **Parameterized queries only:** `env.DB.prepare(sql).bind(...)`. Never interpolate input into SQL, including ORDER BY / column names (use allowlists).
- **Mass assignment:** ingest and PATCH accept an explicit allowlist of fields, validated (types, lengths, ranges).
- **Ownership:** a single household per deployment, but device-scoped writes always use the device ID from the authenticated token, never from the body.
- **Migrations** are reviewed SQL, append-only once deployed, applied locally first.
- **Unbounded queries:** summary queries have a date range cap; ingest batch size is capped.

## Human checks
| ID | Check | Status | Date |
|---|---|---|---|
| H1 | Keys ever pasted into a chat, ticket or message rotated | n/a (no keys yet) | 2026-12-04 |
| H2 | Spending caps or budget alerts on every paid service | n/a (Cloudflare free tier, no card) | 2026-12-04 |
| H3 | Repo visibility known; any pushed secret revoked | done (public, pushed 2026-12-04 after a personal-data scrub: author email set to the GitHub noreply address, personal notes kept in gitignored `docs/private/`; secret scan clean) | 2026-12-04 |
| H4 | 2FA on every dashboard | done (confirmed by the owner; details private) | 2026-12-04 |

## Incident plan
| Key or secret | Revoke at | Update at | Also used by |
|---|---|---|---|
| `ADMIN_PASSWORD` (bootstrap) | Cloudflare → Worker → Settings → Variables and Secrets; then change the admin password in the dashboard | same | admin only |
| Member password | admin disables the user / member resets via new invite | dashboard | that member |
| `SESSION_SECRET` | same (rotating it logs everyone out) | same | — |
| Device token | Dashboard → Devices → Revoke | re-run `token-diary setup` with a new code | that PC only |
| Widget key | Dashboard → Settings → Widget keys | update the Rainmeter skin variable | widget |
| Claude/Codex OAuth tokens | never leave the PC; if a PC is compromised: log out of the tool, revoke the device | — | — |

- Who acts: the deployment owner.
- How affected users are told: in person (household).
- Security contact: `SECURITY.md` at repo root with GitHub private vulnerability reporting (task 15).
