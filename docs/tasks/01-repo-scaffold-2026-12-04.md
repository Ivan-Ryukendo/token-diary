# Task 01: Repo scaffold + CI (2026-12-04)

Branch `feat/01-repo-scaffold` from `main`. Status: approved (user, 2026-12-04, Wave 0 "Go"). Branch from the previous Wave 0 branch.
Rules: `docs/ARCHITECTURE-ESSENTIALS.md` and `docs/TEAM.md` hard stops apply.

## Decisions (user, 2026-12-04)
1. Layout per `docs/FILE-STRUCTURE.md`: `server/` (one pnpm package: Worker + `web/`), `agent/` (Rust crate `token-diary`), `widgets/`, `.github/workflows/`.
2. Worker: Hono + D1 binding + static assets serving `web/dist`, `wrangler.jsonc`. Dashboard: React 19 + Vite. Styling: Astryx/StyleX is wired in task 12, not here.
3. Tests: Vitest + `@cloudflare/vitest-pool-workers`; `cargo test`.
4. Every dependency: latest release ≥ 7 days old, exact pin, shown to the user before install (hard rule).

5. TS lint + format: Biome (user, 2026-12-04, Q39).
6. Rust toolchain pinned to 1.100.1 in `rust-toolchain.toml`; rustup downloads it on first build (user, 2026-12-04, Q40).

## Proposed dependencies (exact pins, newest release published on or before 2026-11-27; awaiting user yes)
server (dev unless noted): hono 4.13.23 (runtime) · react 19.1.10, react-dom 19.1.10 (runtime) · wrangler 4.168.0 · @cloudflare/vite-plugin 1.70.2 · @cloudflare/workers-types 5.20261125.1 · @cloudflare/vitest-pool-workers 0.23.0 · vitest 4.1.12 (pool-workers needs ^4.1; 5.x not supported yet) · typescript 7.0.2 · @biomejs/biome 2.6.9 · vite 8.4.0 · @vitejs/plugin-react 6.3.0 · @types/react 19.3.3 · @types/react-dom 19.3.0.
agent (crates): clap 4.6.10 (derive) · serde 1.0.229 (derive) · serde_json 1.0.154 · ureq 3.5.2 · notify 9.0.0 (MSRV 1.91) · rusqlite 0.43.0 (bundled, MSRV 1.89). All build on the 1.100.1 pin. Task 01 only adds clap; the rest arrive with the task that first uses them.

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
