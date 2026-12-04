# Security policy

## Reporting a vulnerability

Please **don't open a public issue** for security problems.

Report them privately through GitHub: open the repo's **Security** tab and choose **Report a vulnerability**. Include the steps to reproduce, the affected version or commit, and the impact you expect.

You should get a first reply within 7 days. Once a fix is released, we will credit you in the release notes, unless you would rather stay anonymous.

## Supported versions

token-diary hasn't had its first release yet. Once it has, security fixes go to the latest release only.

## Scope

In scope: the Cloudflare Worker and dashboard (`server/`), the Rust agent (`agent/`) and the widgets (`widgets/`). This includes any way the agent could send secrets or prompt text off a PC.

Out of scope: problems in Cloudflare itself, or in the AI tools whose logs token-diary reads.

The project's security rules and design are in [docs/SECURITY.md](../docs/SECURITY.md).
