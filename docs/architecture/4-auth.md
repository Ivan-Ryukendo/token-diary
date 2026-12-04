# Auth and permissions (P1)
Neighbours: [index](../ARCHITECTURE.md) | [previous](3-data-model.md) | [next](5-testing.md)

Rules: default deny via Hono middleware per route group. Three credentials, never interchangeable:
1. **Dashboard session:** `POST /api/login` compares `DASHBOARD_PASSWORD` (Worker secret) in constant time and sets a cookie `HttpOnly; Secure; SameSite=Strict`, HMAC-signed with `SESSION_SECRET`, with a 30-day expiry. Login attempts are rate-limited (per IP, stored in D1). State-changing routes require the cookie + `Content-Type: application/json` (CSRF guard with SameSite=Strict).
2. **Device token:** 32 random bytes, base64url, returned once by `/api/pair` and stored on the PC in the user config dir with user-only file permissions. The server keeps SHA-256 only. Ingest only. Revoked → 401.
3. **Widget key:** random, hash stored, read-only `GET /api/widget` only. Revocable from the dashboard.

Pairing code: 6 digits from a CSPRNG, hash stored, 10-min expiry, single use, 5 wrong attempts → code invalidated. `/api/pair` is rate-limited.
Future (P2): viewer logins scoped to devices.
