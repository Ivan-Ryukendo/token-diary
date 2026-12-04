# Task 01: Repo scaffold + CI (2026-12-04)

Branch `feat/01-repo-scaffold` from `feat/02-skills`, built in worktree `../token-diary-wt01` while task 04 runs (user, 2026-12-04). Status: done (2026-12-04), committed locally, not pushed.
Rules: `docs/ARCHITECTURE-ESSENTIALS.md` and `docs/TEAM.md` hard stops apply.

## Decisions (user, 2026-12-04)
1. Layout per `docs/FILE-STRUCTURE.md`: `server/` (one pnpm package: Worker + `web/`), `agent/` (Rust crate `token-diary`), `widgets/`, `.github/workflows/`.
2. Worker: Hono + D1 binding + static assets serving `web/dist`, `wrangler.jsonc`. Dashboard: React 19 + Vite. Styling: Astryx/StyleX is wired in task 12, not here.
3. Tests: Vitest + `@cloudflare/vitest-pool-workers`; `cargo test`.
4. Every dependency: latest release ≥ 7 days old, exact pin, shown to the user before install (hard rule).

5. TS lint + format: Biome (user, 2026-12-04, Q39).
6. Rust toolchain pinned to 1.100.1 in `rust-toolchain.toml`; rustup downloads it on first build (user, 2026-12-04, Q40).

## Dependencies (exact pins, newest release published on or before 2026-11-27; approved by user 2026-12-04, Q44)
server (dev unless noted): hono 4.13.23 (runtime) · react 19.1.10, react-dom 19.1.10 (runtime) · wrangler 4.168.0 · @cloudflare/vite-plugin 1.70.2 · @cloudflare/workers-types 5.20261125.1 · @cloudflare/vitest-plugin 1.9.2 (replaces deprecated vitest-pool-workers; Q46) · pnpm override ws 8.23.0 (Q46) · vitest 4.1.12 · typescript 7.0.2 · @biomejs/biome 2.6.9 · vite 8.4.0 · @vitejs/plugin-react 6.3.0 · @types/react 19.3.3 · @types/react-dom 19.3.0.
agent (crates): clap 4.6.10 (derive) · serde 1.0.229 (derive) · serde_json 1.0.154 · ureq 3.5.2 · notify 9.0.0 (MSRV 1.91) · rusqlite 0.43.0 (bundled, MSRV 1.89). All build on the 1.100.1 pin. Task 01 only adds clap; the rest arrive with the task that first uses them.
7. Local Windows builds use the gnu toolchain + portable w64devkit in `.tools/` (user, 2026-12-04, Q45).
8. Gate audit found 11 High advisories, all in dev-only tools (miniflare). Fix: swap the deprecated `@cloudflare/vitest-pool-workers` for `@cloudflare/vitest-plugin` 1.9.2, plus pnpm overrides for any leftover patched versions (user, 2026-12-04, Q46).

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
- Review summary: dependency audit, 11 High (dev-only) → 0 after the Q46 fix. Opus review: 0 Critical/High/Medium, 3 Low (all fixed), 11 Info.

## Repeat on each environment
| Step | Environment | Done |
|---|---|---|
| none (local only) | | |

## Mockups
Asked: no (no UI beyond a placeholder page).

## Contract
### Phase 1
- `GET /api/health` → `200 {"ok":true,"version":string}`; unauthenticated; the only public route so far.
- `server/src/index.ts`: default export Hono `app`; `export type Env = { DB: D1Database }` (binding `DB`, also declared on `Cloudflare.Env` in `src/env.d.ts`).
- Static assets: Vite build of `server/web/` (`web/dist/client`), SPA fallback; `run_worker_first: ["/api/*"]`.
- Scripts: `dev`, `build`, `test`, `typecheck`, `lint`, `format`, `db:migrate:local`.

### Phase 2
- `token-diary --version` → prints `token-diary <version>`, exit 0.
- `token-diary status` → prints `token-diary <version>: not paired`, exit 0 (stub).
- No subcommand or unknown one → clap usage error, exit 2.

### Phase 3
- `.github/workflows/ci.yml` (workflow `ci`, push + pull_request, `permissions: contents: read`, no secrets): job `server` (ubuntu, Node 22, pnpm from `packageManager`: install --frozen-lockfile, typecheck, lint, test, build); job `agent` (matrix ubuntu/windows/macos; toolchain from rust-toolchain.toml: fmt --check, clippy -D warnings, test, build).
- `LICENSE`: MIT, 2026, token-diary contributors.

## Status
- B2 (2026-12-04): agent/ files written (Cargo.toml clap =4.6.10, edition 2024, release size profile, rust-toolchain 1.100.1, src/main.rs, tests/cli.rs). `cargo fmt --check` passes.
- B2 BLOCKED: clippy/test/build fail at link step — no MSVC linker (VS Build Tools + Windows SDK not installed); Git Bash's coreutils `link` shadows link.exe. Needs user decision.

- B1 (2026-12-04): server/ done; typecheck, lint, test (1 passed), build pass. Builds allowed: esbuild, workerd. pnpm store/cache inside worktree via server/.npmrc.
- B1 fix (Q46): @cloudflare/vitest-plugin 1.9.2, compatibility_date 2026-11-25, override ws 8.23.0; `pnpm audit` 0 at any severity; all 4 checks pass.
- B3 (2026-12-04): ci.yml + LICENSE written; YAML parses, all actions SHA-pinned (checkout v7.0.1, setup-node v7.1.0, cache v6.1.0, pnpm/action-setup v6.1.1), no secrets. actionlint not installed; workflow not run yet.
- B3 risk: agent job relies on runner rustup ≥1.28 (`rustup toolchain install` reads rust-toolchain.toml); first CI run is the real check.

## Not in scope
- D1 schema (05), auth (06), real dashboard (12), release workflow (14).
