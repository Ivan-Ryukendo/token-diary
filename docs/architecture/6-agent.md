# Agent: collectors, sync, autostart (P1)
Neighbours: [index](../ARCHITECTURE.md) | [previous](5-testing.md) | [next](7-limits-prices.md)

Rules: one binary `token-diary`. Idle RAM ~5 MB, no busy loops. Never sends tokens, keys or prompt text. Opt-outs are applied before send.

- **CLI (clap):** `setup --server --code --name`, `status`, `sync --once`, `uninstall`, `run` (the background mode started by autostart).
- **Config:** `<user config dir>/token-diary/config.toml` (server URL, device token, opt-outs). `state.json` holds per-file cursors (byte offset / last row id) so each event is read once.
- **Autostart:** Windows Task Scheduler "at logon" task (current user, no admin); macOS `~/Library/LaunchAgents/*.plist`; Linux systemd `--user` unit. `uninstall` removes it.
- **Watcher:** `notify` on each tool's log root. On a change: read new lines/rows, mark presence active, queue events. Flush every ~30 s or 200 events, with exponential backoff on network errors. The queue is persisted so nothing is lost offline.
- **Collector trait:** `fn roots() -> Vec<PathBuf>`, `fn read_new(cursor) -> (Vec<Event>, cursor)`, `fn account() -> Option<Account>`. One module per tool: `claude_code`, `codex`, `opencode` (SQLite + legacy JSON), `kilo` (VS Code globalStorage JSON + CLI SQLite), `pi`. SQLite is opened read-only (`rusqlite` bundled, WAL-safe).
- **Session title:** first user prompt truncated to 60 chars on the agent; the full text never leaves the agent's memory.
- **Person:** every event carries `os_user` (current OS login name). `token-diary whoami <name>` / `whoami --clear` sets a person override in local state, sent with events until cleared.
- **Account:** Claude: account ID/email from the local Claude config. Codex: from its auth/config file if present (ID/email only).
