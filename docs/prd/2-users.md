# Users
Neighbours: [index](../PRD.md) | [previous](1-problem.md) | [next](3-scope.md)

- **Owner (admin):** deploys the Worker, pairs devices, names them ("PC1", "Family PC"), and invites family/team members (each gets their own login). P1.
- **Family members:** adults (user, 2026-12-04). Each uses one or more named devices and opens the dashboard on a PC or phone to see who's active and what limit is left. Each has a member login (P1).
- **Team (office) use, P1 (user, 2026-12-04, Q35):** a small team shares one or more AI subscriptions on office PCs. The admin wants per-person usage, share of each account's limit and efficiency signals, so they can see tokens aren't wasted.
- **People:** a person owns devices, or a (device + OS user) login. On a shared login, `token-diary whoami <name>` switches the active person (user, Q36).
- **Roles:** admin (all, manages devices/people/settings) and member (own login via invite link). The admin picks the deployment mode: private or transparent (user, Q37).
- **Community self-hosters:** strangers who find the public repo, click Deploy to Cloudflare, download the agent and pair PCs. They need a visual README and setup in under 10 min. Platforms: Windows, macOS, Linux.
