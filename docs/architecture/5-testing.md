# Testing (P1)
Neighbours: [index](../ARCHITECTURE.md) | [previous](4-auth.md) | [next](6-agent.md)

- Worker: Vitest with `@cloudflare/vitest-pool-workers` (real workerd + local D1 with migrations applied). Must cover: auth on every route (401/403 paths), pairing expiry/reuse, ingest validation + dedupe, summary aggregation, price validation fallback.
- Agent: `cargo test`. Each collector is tested against fixture files in `agent/tests/fixtures/<tool>/`, which are synthetic or redacted. Never read real home dirs in tests: the collector takes a root path parameter.
- Dashboard: typecheck + build. Visual checks with break-ui/review-animations at the frontend gate.
- E2E smoke (manual, release card): local `wrangler dev` + agent against fixture roots.
