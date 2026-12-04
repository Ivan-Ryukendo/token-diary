# Review: task 01 repo scaffold (2026-12-04)

Scope: `git diff feat/02-skills...HEAD -- server agent .github LICENSE .gitignore` on `feat/01-repo-scaffold` (commit 7160418). Review only, nothing changed.
Verdict: **approve with minor fixes**. No Critical, High or Medium findings. This review does not certify the code as secure.
Counts: Critical 0 · High 0 · Medium 0 · Low 3 · Info 11 (security-area findings, 1 Low + 6 Info, are kept in `docs/security/private/01-scaffold-2026-12-04.md`).

## Findings (non-security)
| ID | Sev | Status | Finding | Fix |
|---|---|---|---|---|
| R1 | Low | Confirmed | `agent/tests/cli.rs` covers only `status`. The contract's `--version` (exit 0) and no/unknown subcommand (exit 2) cases have no test. Running the local debug build gave `token-diary 0.1.0` rc 0, stub rc 0, no subcommand rc 2, unknown rc 2, so the behaviour matches. That binary may be older than HEAD. | Add two asserts to `tests/cli.rs`. |
| R2 | Low | Confirmed | `server/test/health.test.ts` does not test that an unknown `/api/*` path returns the Worker's 404 instead of SPA HTML. That is the main routing guarantee of `run_worker_first`. | Add one test: `GET /api/nope` returns 404 and its content-type is not `text/html`. |
| R3 | Info | Confirmed | CI runs `cargo clippy -- -D warnings` without `--all-targets`, so `tests/` is never linted. TEAM.md §Checks uses the same command, so it matches the contract. | Optional: add `--all-targets` in both places. |
| R4 | Info | Confirmed | `server/tsconfig.json` loads the DOM lib and `@cloudflare/workers-types` for Worker, test and web code together. DOM-only APIs in Worker code would typecheck. | Split the tsconfigs when the dashboard grows (task 12). |
| R5 | Info | Confirmed | The `Env` shape is declared twice: `export type Env` in `src/index.ts` and `Cloudflare.Env` in `src/env.d.ts`. The two copies can drift. The contract asks for both. | Optional: `export type Env = Cloudflare.Env`. |
| R6 | Info | Confirmed | `src/index.ts` default-imports `../package.json`. The built Worker (`web/dist/token_diary/index.js`) contains the whole file, including `onlyBuiltDependencies`. Only `version` is returned to clients. | `import { version } from "../package.json"` (tree-shaken). |
| R7 | Info | Confirmed | The task card's Status section still says "B2 BLOCKED" (MSVC linker). That was resolved by Q45 (gnu toolchain). | Update the card status. |

## Contract check
- Phase 1: `GET /api/health` returns `{ok:true, version}` with no auth. It is the only route. Hono default export: yes. `Env`/`DB` binding: yes. Build output `web/dist/client` with SPA fallback and `run_worker_first: ["/api/*"]`: confirmed in the generated `web/dist/token_diary/wrangler.json`. All 7 scripts are present.
- Phase 2: matches. See R1 for the untested cases.
- Phase 3: workflow `ci` runs on push and pull_request with `permissions: contents: read` and no secrets. Server job: Node 22, pnpm taken from `packageManager` (10.33.2), frozen install, then typecheck, lint, test and build. Agent job: 3-OS matrix with the toolchain from `rust-toolchain.toml`, then fmt, clippy, test and build. LICENSE is MIT, 2026, token-diary contributors.
- Dependencies: every direct pin in `server/package.json` and `agent/Cargo.toml` matches the approved list.

## Files checked
.github/workflows/ci.yml · .gitignore · LICENSE · agent/Cargo.toml · agent/Cargo.lock (sources spot check) · agent/rust-toolchain.toml · agent/src/main.rs · agent/tests/cli.rs · server/.dev.vars.example · server/.npmrc · server/biome.json · server/migrations/.gitkeep · server/package.json · server/pnpm-lock.yaml (overrides, importers, miniflare/ws/sharp/wrangler entries) · server/src/env.d.ts · server/src/index.ts · server/test/health.test.ts · server/tsconfig.json · server/vite.config.ts · server/vitest.config.ts · server/web/index.html · server/web/src/main.tsx · server/wrangler.jsonc · built server/web/dist/{client/.assetsignore, token_diary/wrangler.json, token_diary/index.js (grep)} · node_modules @cloudflare/vite-plugin dist (`.dev.vars` handling, fs.deny) · install-script scan of node_modules/.pnpm.
Docs read: AGENTS.md, docs/ARCHITECTURE-ESSENTIALS.md, docs/SECURITY.md, docs/TEAM.md (§Checks, §Project hard stops), docs/tasks/01-repo-scaffold-2026-12-04.md.

## CAN'T VERIFY
- The first real CI run, including runner rustup ≥ 1.28 for `rustup toolchain install` and the Windows/macOS jobs. The workflow has never run.
- Release dates of pinned npm and crate versions (≥ 7 days), because there is no npm or crates.io access in this review.
- `/api` routing at runtime in `vite dev` and on a deployed Worker.

## Outcomes (orchestrator, 2026-12-04)
- Low, cargo `--locked` in CI: fixed.
- Low, agent tests for `--version` and exit 2: fixed (3 tests).
- Low, unknown `/api/*` path gives a Worker 404, not HTML: test added and passing.
- Info items: noted, no change. `.dev.vars` copying only reaches `dist/token_diary/` (the Worker bundle), never `dist/client` (served assets).
