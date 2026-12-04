# Provider log research (2026-12-04, secondhand sources; verify on a real install before coding each collector)

| Provider | Where usage lives | Format | Notes |
|---|---|---|---|
| Claude Code | ~/.claude/projects/<proj>/*.jsonl | JSONL, usage per assistant msg + model | Account info in ~/.claude.json; limits via undocumented OAuth usage endpoint |
| Codex | ~/.codex/sessions/**/*.jsonl | JSONL, token_count events | Logs include its own rate-limit % |
| OpenCode | ~/.local/share/opencode/opencode.db (1.2+); older: storage/message/<session>/*.json | SQLite (WAL) or JSON files | Override OPENCODE_DATA_DIR / XDG_DATA_HOME; cost often stored as 0 |
| Kilo Code (VS Code) | <VSCode globalStorage>/kilocode.kilo-code/tasks/<id>/ui_messages.json | JSON, tokens in api_req_started entries | Per-OS path differs |
| Kilo Code (CLI) | ~/.local/share/kilo/kilo.db (`kilo db path`) | SQLite | KILO_DB / XDG_DATA_HOME override |
| Pi (pi-coding-agent) | ~/.pi/agent/sessions/<cwd>/*.jsonl ($PI_CODING_AGENT_DIR) | JSONL tree (id/parentId), usage incl. cost per assistant msg | Field names vary across versions |

Prior art (learn from, don't copy): tokscale (github.com/junhoyeo/tokscale), codeburn (github.com/getagentseal/codeburn), ccusage. All are local-only; none does multi-device + live presence + shared limits.

T3 Code: no shipped usage tracker found; open PR pingdotgg/t3code#1732 "display provider usage limits in settings" (unconfirmed status). It probes providers for limit snapshots, the same idea as our limits poll.

## TokenTracker (github.com/xiufengsun/TokenTracker), checked 2026-12-04
- MIT, ~2.3k stars, very active (v1.5.41, 2026-12-03). Node 20 CLI + local server (localhost:7680), JS dashboard.
- Tracks ~31-48 tools (Claude Code, Codex, Cursor, Gemini CLI, OpenCode, Copilot, Cline, Roo, Kilo?, ...). Collection: hooks (Claude SessionEnd, Codex notify), plugins (OpenCode), passive log/SQLite readers, quota checks with local creds, LiteLLM prices.
- Apps: macOS menu bar (Swift, WKWebView), Windows tray (WebView2), Linux tray (WebKitGTK). 4 desktop widgets: Usage, Activity Heatmap, Top Models, Usage Limits.
- Multi-device: JSON export/import, or PAID hosted cloud sync (~$4.99/mo); self-host = "technical preview" (has cloudflare/ + migrations/ folders). Optional PostHog/Sentry telemetry.
- Gap vs our idea: free self-hosted household server, live "who is active now" per device, shared per-account limits across devices.

## Widget platforms
- Windows: Rainmeter (most popular, skins, v4.5.x 2026); Win11 Widgets board is closed/limited; GadgetPack (legacy gadgets).
- macOS: Übersicht (HTML widgets, runs shell commands); native WidgetKit.
- Linux: KDE Plasma plasmoids.
