# Contributing to token-diary

Thanks for helping out. This guide keeps changes small, safe and easy to review.

## Before you start

- **Bug or idea?** Open an issue first, so we can agree on the approach before you write code.
- **Security problem?** Don't open a public issue. Follow the [security policy](.github/SECURITY.md).
- Read [AGENTS.md](AGENTS.md) for the architecture rules. For UI work, also read [docs/DESIGN.md](docs/DESIGN.md).

## Setup

You need Node.js with pnpm, and Rust. The Rust version is pinned in `agent/rust-toolchain.toml`, so rustup picks it up on its own.

```sh
git clone https://github.com/Ivan-Ryukendo/token-diary.git
cd token-diary

cd server && pnpm install && pnpm dev   # Worker + dashboard
cd ../agent && cargo run -- status      # Rust agent
```

Local secrets for the server go in `server/.dev.vars`. Copy `server/.dev.vars.example`. The real file is gitignored: never commit it.

## Making a change

1. Fork the repo and create a branch from `main`: `feat/<short-name>`, `fix/<short-name>` or `docs/<short-name>`.
2. Keep each pull request to one topic. Small PRs get reviewed faster.
3. Add or update tests for new behaviour.
4. Run the checks below. CI runs the same checks on Linux, Windows and macOS.
5. Open a pull request and say what changed and why. Add a screenshot for UI changes.

## Checks

```sh
# Server
pnpm -C server typecheck
pnpm -C server lint
pnpm -C server test
pnpm -C server build

# Agent
cargo fmt --manifest-path agent/Cargo.toml --check
cargo clippy --manifest-path agent/Cargo.toml -- -D warnings
cargo test --manifest-path agent/Cargo.toml
```

## Privacy rules (non-negotiable)

token-diary reads files that can hold very private data. Every change must keep these rules:

- The agent **never sends** OAuth tokens, API keys, or prompt or response text off the PC. New fields sent to the server must be on the allow-list in [docs/architecture/8-formats.md](docs/architecture/8-formats.md).
- Tests use the **fake fixture logs** in `agent/tests/fixtures/`, never your real `~/.claude`, `~/.codex` or similar folders. Don't commit real logs, even "redacted" ones.
- **No telemetry**, analytics or calls to any server other than the user's own deployment.
- Stay within the **Cloudflare free tier**: no paid features.
- Never weaken auth, validation or secret handling to make a test pass.

## Dependencies

Adding a dependency needs a reason in the PR. Pin exact versions. Prefer the standard library or a package already in use.

## Code style

- TypeScript: Biome formats and lints (`pnpm -C server format`).
- Rust: `rustfmt` and `clippy` with warnings as errors.
- Comment only the *why* the code can't show.

## Commit messages

Short imperative subject with a type prefix, for example `feat: pair devices with a 6-digit code` or `fix(agent): skip malformed JSONL lines`.

## License

By contributing, you agree that your contributions are licensed under the [MIT License](LICENSE).
