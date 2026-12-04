# Acceptance script (P1)
Neighbours: [index](../PRD.md) | [previous](3-scope.md) | [next](5-success.md)

Agreed (user, 2026-12-04):
1. A fresh GitHub user follows the README: clicks Deploy to Cloudflare, sets a password, opens the dashboard. It works in under 10 min, including pairing one PC.
2. Two named devices (e.g. "PC1", "Family PC") paired. Usage from Claude Code on both appears per day with tokens, estimated cost, model and project/session title.
3. Dashboard shows the current Claude 5-hour %, weekly %, plan, reset times, "last updated", and each device's share.
4. While Claude Code (or Codex/OpenCode/Kilo/Pi) runs on Family PC, its card turns 🟢 within ~20 s. It goes ⚪ after inactivity.
5. A Codex, OpenCode, Kilo and Pi session (fixtures in CI; real install for manual check) shows up under the right tool × model provider × model.
6. A device logged into a different Claude account shows the ⚠️ badge.
7. Revoking a device makes its next ingest fail with 401.
8. Rainmeter skin shows active devices and limit % using a widget key.
9. Win/macOS/Linux binaries download from GitHub Releases and run `setup`.
10. Two people on one PC with separate OS logins are attributed separately; `whoami` switches attribution on a shared login.
11. In private mode, a member sees team limits and who's active, but not other people's sessions (enforced by the API, not only hidden in the UI). Transparent mode shows all.
12. Filters (harness/provider/model/device/person/account) change every chart and table consistently.
13. `psgs audit` done (or waived by the user) before the first public release.
