# Tasks

Who builds what, in which order. One card per task in `tasks/`. Status lives in each card and in PROGRESS, not here. Cards for waves 1–4 are written when their wave starts.

| # | Card | Wave | Depends on | Done |
|---|---|---|---|---|
| 01 | `tasks/01-repo-scaffold-2026-12-04.md` | 0 | none | [ ] |
| 02 | `tasks/02-skills-vetting-2026-12-04.md` | 0 | none | [x] |
| 03 | `tasks/03-ui-mockups-2026-12-04.md` | 0 | 02 (prototype skill, optional) | [x] |
| 04 | `tasks/04-provider-formats-2026-12-04.md` | 0 | none | [ ] |
| 05 | D1 schema + migrations | 1 | 01, 04 | [ ] |
| 06 | Auth: login, pairing, device tokens, widget keys | 1 | 05 | [ ] |
| 07 | Ingest + summary API + prices cron | 1 | 06 | [ ] |
| 08 | Agent core: CLI, config, setup/pair, autostart, watcher, sync queue | 2 | 01, 06 contract | [ ] |
| 09 | Collectors: Claude Code + Codex (+ account detection) | 2 | 04, 08 | [ ] |
| 10 | Collectors: OpenCode + Kilo Code + Pi | 2 | 04, 08 | [ ] |
| 11 | Limits: Claude endpoint + estimate, Codex limits, plan | 2 | 07, 09 | [ ] |
| 12 | Dashboard screens (Overview, Usage, Devices, Settings, Login) | 3 | 07, DESIGN locked | [ ] |
| 13 | /widget page + Rainmeter skin | 3 | 07, 12 | [ ] |
| 14 | Release: cargo-dist workflow + Deploy to Cloudflare button | 4 | 08–13 | [ ] |
| 15 | Visual README, LICENSE, SECURITY.md policy, docs/assets | 4 | 14 | [ ] |
| 16 | `psgs audit` before first public release | 4 | 15 | [ ] |

## Rules for parallel lanes
- A lane edits only the files its card says it owns.
- Shared hot spots (`server/src/shared/` types, `pnpm-lock.yaml`, `Cargo.lock`, migrations, `wrangler.jsonc`, Hono router root) have one owner per task.
- One lane at a time touches the local D1.
- Frontend builds against the card's Contract, never backend source.
- Collector lanes (09, 10) may run in parallel: each owns only `agent/src/collectors/<tool>.rs` + its fixtures; `collectors/mod.rs` is owned by task 08 / the orchestrator.
