# File structure

Read before creating any file or folder. A new top-level folder needs a line here first.

```
AGENTS.md                 agent instructions (source)
CLAUDE.md                 pointer to AGENTS.md
README.md                 visual public guide (task 15)             
LICENSE                   MIT
SECURITY.md               vulnerability reporting policy (task 15)
server/                   Cloudflare Worker + dashboard (one pnpm package)
  wrangler.jsonc          Worker, D1 binding, assets, cron            Backend
  package.json            scripts: dev, build, test, typecheck, lint, deploy, db:*
  migrations/             NNNN_name.sql (append-only)                 Backend
  src/                    Hono app: index.ts, routes/, auth/, middleware/, db/, lib/   Backend
  src/shared/             API payload types (imported by web/)         Backend
  test/                   Vitest (workers pool)                       Backend
  web/                    React + Vite dashboard + /widget page        Frontend
agent/                    Rust crate `token-diary`                    Backend
  src/                    main.rs, cli, config, sync, net, autostart, limits, collectors/<tool>.rs
  tests/fixtures/<tool>/  synthetic/redacted logs
widgets/rainmeter/        Rainmeter skin (.ini + resources)           Backend
.github/workflows/        ci.yml, release.yml (cargo-dist)            Backend
docs/                     indexes + area files; archive/ history; reference/ idea + research
docs/design/mockups/      approved HTML mockups                       Frontend
docs/assets/              README images/GIFs
docs/security/private/    security findings (gitignored)
.agents/skills/           installed skills (lock file at root)
```

## Naming
- TS: kebab-case files, camelCase symbols; tests `*.test.ts` in `server/test/`.
- Rust: snake_case modules; one collector per file under `collectors/`.
- Migrations: `NNNN_short_name.sql`, never edited after being applied remotely.
- Generated: `server/web/dist`, `.wrangler/`, `agent/target` (gitignored).

## Ownership
| Pattern | Side |
|---|---|
| `server/src/**`, `server/migrations/**`, `server/test/**`, `server/wrangler.jsonc`, `server/package.json` | Backend |
| `agent/**`, `widgets/**`, `.github/**` | Backend |
| `server/web/**`, `docs/design/**` | Frontend |
| `README.md`, `docs/assets/**` | Orchestrator (release wave) |
| `pnpm-lock.yaml` | owner set per task card |
