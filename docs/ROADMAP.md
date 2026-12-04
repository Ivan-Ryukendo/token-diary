# Roadmap

When things happen. Scope is in PRD; tasks are in TASKS.

## Phases
| Phase | Goal | Gate to leave it | Target date |
|---|---|---|---|
| P1 | v1: household tracker for 5 tools, live presence, limits, Rainmeter widget, visual README | `prd/4-acceptance.md` all pass + audit | none (user, 2026-12-04) |
| P2 | claude.ai web via extension, viewer logins, Übersicht + KDE widgets, title toggle, more tools, optional project landing page (Q41: not in v1; the README is the landing page) | TBD | none |

## Waves (P1)
| Wave | Contains | Depends on |
|---|---|---|
| 0 | Foundations: repo scaffold + CI, skill vetting/installs + oc pin, UI mockups → DESIGN lock, provider format verification + fixtures | none |
| 1 | Data and backend: D1 schema, auth (login, pairing, tokens, widget keys), ingest + summary + prices cron | 0 |
| 2 | Agent: core (CLI, config, autostart, watcher, sync), collectors (Claude, Codex, OpenCode, Kilo, Pi), limits + account detection | 0 (fixtures), 1 (contract) |
| 3 | Frontend: dashboard screens, /widget page, Rainmeter skin | 1 + DESIGN.md locked |
| 4 | Release: cargo-dist + Deploy button, visual README + SECURITY.md, `psgs audit` | 2 + 3 |

## Git and deploy cycle
Per task: local `feat/<NN-slug>` branches. On GitHub: one combined branch + one PR per wave (user, 2026-12-04) → local commits at each passing gate → user approves push/PR → user merges to `main` → release tag (user) → cargo-dist. Owner deploy via `docs/DEPLOY.md`, always asked.

## Risks
| Risk | Watch for | Plan |
|---|---|---|
| Undocumented Claude usage endpoint changes/blocks | non-200, shape change | backoff + estimate fallback; "last updated" visible |
| Tool log formats change between versions | parser errors, zero events | tolerant parsers (skip unknown lines), per-collector version fixtures, error counter in `status` |
| Astryx is beta (React 19 only) | breaking releases | pin exact versions; upgrades one at a time |
| Workers free-tier CPU (10 ms) | slow summary queries | SQL aggregation + indexes; cap ranges |
| Binary unsigned → SmartScreen/Gatekeeper warnings | users blocked at install | README explains; signing is a P2 option (may cost money, so ask) |
