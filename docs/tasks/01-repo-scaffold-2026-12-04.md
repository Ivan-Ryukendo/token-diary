# Task 01: Repo scaffold + CI (2026-12-04)

Branch `feat/01-repo-scaffold` from `main`. Status: planning.
Rules: `docs/ARCHITECTURE-ESSENTIALS.md` and `docs/TEAM.md` hard stops apply.

## Decisions (user, 2026-12-04)
1. Layout per `docs/FILE-STRUCTURE.md`: `server/` (one pnpm package: Worker + `web/`), `agent/` (Rust crate `token-diary`), `widgets/`, `.github/workflows/`.
2. Worker: Hono + D1 binding + static assets serving `web/dist`, `wrangler.jsonc`. Dashboard: React 19 + Vite. Styling: Astryx/StyleX is wired in task 12, not here.
3. Tests: Vitest + `@cloudflare/vitest-pool-workers`; `cargo test`.
4. Every dependency: latest release ≥ 7 days old, exact pin, shown to the user before install (hard rule).

## Open questions (grill before approval)
- TS lint tool: Biome (one fast tool, recommended) or ESLint?
- Rust toolchain: 1.88 installed. Pin a newer stable in `rust-toolchain.toml`?

## Phases
| Phase | Goal | Sides | Shippable alone? |
|---|---|---|---|
| 1 | `server/` skeleton: Hono `GET /api/health`, wrangler.jsonc (D1 binding placeholder), Vite React hello page served as assets, scripts (dev, build, test, typecheck, lint), `.dev.vars.example`, one health test | Backend | yes |
| 2 | `agent/` skeleton: clap CLI with `status` stub, `cargo test` passing, `rust-toolchain.toml` | Backend | yes |
| 3 | `.github/workflows/ci.yml`: TEAM.md checks on push/PR (no deploys, no secrets) + LICENSE (MIT) | Backend | yes |

## Lanes
| Lane | Role | Model, effort | Owns (only these) | Reads | Depends on |
|---|---|---|---|---|---|
| B1 | Backend | sonnet 5.5, medium | `server/**`, `pnpm-lock.yaml` | ESSENTIALS, architecture/1,2,5 | none |
| B2 | Backend | sonnet 5.5, medium | `agent/**` | ESSENTIALS, architecture/6 | none |
| B3 | Backend | sonnet 5.5, medium | `.github/**`, `LICENSE` | TEAM.md §Checks | B1, B2 |

## Gates
| Gate | After | Checks | Extra |
|---|---|---|---|
| G1 | phases 1–3 | TEAM.md checks | dependency list shown + approved before install |

## Hard stops
Production or shared-data change, push or PR, security or data-loss finding, gate failed twice, a fix round touching a security-sensitive path, any dependency install without approval.

## Security
- Checklist areas touched: supply chain, CI secrets.
- Sensitive paths changed: `server/wrangler.jsonc`, `.github/workflows/**`, `.dev.vars.example`.
- Audit suggested after this task: no.
- Review summary: —

## Repeat on each environment
| Step | Environment | Done |
|---|---|---|
| none (local only) | | |

## Mockups
Asked: no (no UI beyond a placeholder page).

## Contract
### Phase 1
- `GET /api/health` → `200 {"ok":true,"version":string}`; unauthenticated; the only public route so far.

## Status

## Not in scope
- D1 schema (05), auth (06), real dashboard (12), release workflow (14).
