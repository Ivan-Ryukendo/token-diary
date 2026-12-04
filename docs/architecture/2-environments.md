# Environments and deploy flow (P1)
Neighbours: [index](../ARCHITECTURE.md) | [previous](1-overview.md) | [next](3-data-model.md)

- **local:** `wrangler dev` with local D1 (`.wrangler/`), `.dev.vars` for `DASHBOARD_PASSWORD` + `SESSION_SECRET` (gitignored; `.dev.vars.example` committed). Agent points at `http://localhost:8787`.
- **owner's deployment:** the owner's Cloudflare account, `token-diary.<subdomain>.workers.dev`. Holds real household data. Deploy only after asking (see `../DEPLOY.md`).
- **community deployments:** the Deploy to Cloudflare button (`wrangler.jsonc` declares the D1 binding + assets; migrations applied by the deploy flow). Secrets are set by the user in the Cloudflare UI.
- CI (GitHub Actions): checks on every push/PR. Release workflow (tags `v*`) runs cargo-dist for agent binaries. No CI deploys to anyone's account.
