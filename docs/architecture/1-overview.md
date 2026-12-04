# System overview + API (P1)
Neighbours: [index](../ARCHITECTURE.md) | [next](2-environments.md)

Rules: one origin (the Worker) serves API + dashboard + widget page. JSON only. Every route is authenticated except `/api/login`, `/api/invites/accept` and `/api/pair`, which are rate-limited.

```
PC agent ──HTTPS──▶ Worker (Hono) ──▶ D1
                       │  ▲
   dashboard (React) ◀─┘  └── cron: LiteLLM prices
   Rainmeter skin ──widget key──▶ /api/widget
```

API (draft; the Contract in each card is authoritative):
- `POST /api/login` {username, password} → cookie. `POST /api/logout`. `POST /api/invites` (admin) → link; `POST /api/invites/accept` {token, username, password}.
- `GET/PATCH /api/people`, `/api/logins` (admin): map devices / OS users to people. `GET/PATCH /api/settings` (admin).
- `POST /api/pairing-codes` (session) → {code, expiresAt}.
- `POST /api/pair` {code, name, os, agentVersion} → {deviceId, token}. The token is shown once.
- `POST /api/ingest` (device token) {account?, events[], presence[], limits[]} → {accepted, duplicates}.
- `GET /api/summary?range=&harness=&provider=&model=&device=&person=&account=` (session) → presence, limits per account, usage aggregates, filtered and role-scoped. `GET /api/sessions/:id` (session, role-scoped).
- `GET/PATCH/DELETE /api/devices/:id` (session): rename, settings, revoke.
- `POST/DELETE /api/widget-keys` (session); `GET /api/widget` (widget key) → compact JSON; `/widget` page.
- Cron (Workers Cron Trigger, e.g. every 6 h): refresh prices.

Open risks: Workers free tier limits (100k req/day, 10 ms CPU per request). Keep ingest batches small and aggregate with SQL, not JS loops.
