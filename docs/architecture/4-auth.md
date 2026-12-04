# Auth and permissions (P1)
Neighbours: [index](../ARCHITECTURE.md) | [previous](3-data-model.md) | [next](5-testing.md)

Rules: default deny via Hono middleware per route group. Three credentials, never interchangeable:
1. **Dashboard session:** users are admin or member. The first admin is created from `ADMIN_PASSWORD` (Worker secret, username `admin`) on first login; members come from one-time invite links (token hash stored, 7-day expiry, single use). `POST /api/login` verifies PBKDF2 in constant time and sets a cookie `HttpOnly; Secure; SameSite=Strict`, HMAC-signed with `SESSION_SECRET`, with a 30-day expiry. Login attempts are rate-limited (per IP, stored in D1). State-changing routes require the cookie + `Content-Type: application/json` (CSRF guard with SameSite=Strict).
2. **Device token:** 32 random bytes, base64url, returned once by `/api/pair` and stored on the PC in the user config dir with user-only file permissions. The server keeps SHA-256 only. Ingest only. Revoked → 401.
3. **Widget key:** random, hash stored, read-only `GET /api/widget` only. Revocable from the dashboard.

Pairing code: 6 digits from a CSPRNG, hash stored, 10-min expiry, single use, 5 wrong attempts → code invalidated. `/api/pair` is rate-limited.
**Authorization (server-side, every query):** admin → everything. Member → own person's details always. Others' details only when `visibility_mode = transparent`. In private mode members get only aggregates: account limits, presence (name + active/idle + harness), and team totals. Session titles are omitted from every response when `show_titles = false`. Admin-only routes: devices, people, invites, settings, widget keys.
