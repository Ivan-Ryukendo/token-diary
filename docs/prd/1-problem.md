# Problem and positioning
Neighbours: [index](../PRD.md) | [next](2-users.md)

- The owner uses Claude on several devices, and family members use the same Claude account on their own PCs. Nobody can see who is using it now or who burned the 5-hour or weekly limit (idea, user 2026-12-04).
- Main goal: household coordination. Before heavy work, check who is active and how much limit is left, so you can wait instead of interrupting someone else's 5-hour window (user, 2026-12-04).
- Positioning: free, self-hosted, household-first. Existing tools (TokenTracker, tokscale, codeburn, ccusage) are single-machine or charge for sync. None offers live "who's active now" or shared per-account limits across devices (user, 2026-12-04).
- Private by design: each household deploys its own Worker in its own Cloudflare account. The project never sees anyone's data (user, 2026-12-04).
- Name: token-diary (user, 2026-12-04).
