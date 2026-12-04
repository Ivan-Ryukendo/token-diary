# Deploy

Every step that changes a live system asks the user first.

## Environments
| Name | URL | Database | Holds real data? | Who deploys |
|---|---|---|---|---|
| local | http://localhost:8787 | local D1 (`.wrangler/`) | no (fixtures) | any agent |
| owner | `token-diary.<subdomain>.workers.dev` (TBD at first deploy) | D1 `token-diary` in owner's account | yes | owner, after asking |
| community | each self-hoster's workers.dev | their own D1 | yes (theirs) | themselves via Deploy button |

## Domains (every allowlist uses all of these)
- Owner production: TBD at first deploy (ask the user). Custom domain: none planned.
- The dashboard and API share one origin, so no CORS allowlist is needed. The Rainmeter skin is not a browser, so it needs no CORS.

## Release steps
1. Checks green on the `feat/*` branch; user merges to `main`.
2. Migrations: `pnpm wrangler d1 migrations list token-diary --remote`, show the pending SQL, dry-run locally, then `... apply --remote` (ask first).
3. `pnpm deploy` (wrangler deploy), ask first. Smoke check: login, `/api/summary`, one agent sync.
4. Agent release: user pushes tag `vX.Y.Z` (ask first) → cargo-dist workflow publishes binaries.

## Rollback
- Worker: `wrangler rollback` to the previous version.
- Migrations: forward-only. Write a new fixing migration; D1 Time Travel can restore the DB to a timestamp (free tier: 7 days).

## Secrets
- `DASHBOARD_PASSWORD`, `SESSION_SECRET`: Worker secrets (`wrangler secret put` or Cloudflare UI); locally in `.dev.vars` (gitignored).
- Device token: agent config file on each PC.
