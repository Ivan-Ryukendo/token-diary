# Design: token-diary

Read before any frontend work. Status: **locked** (user approved the task 03 round 2 mockup, 2026-12-04). Small UI changes are still allowed later. Record each one here.

## Direction
Style A: calm, dark and data-dense (Linear/Vercel-like). Dark is the default and light is a toggle (user, 2026-12-04). Styles B (minimal light) and C (playful) were dropped.
The first screen must answer at a glance: "Who's using it right now?" and "How much limit is left?" Avoid clutter, tiny charts on phones and dark patterns.

## Design system
- Base: Astryx (`@astryxdesign/core` + `@astryxdesign/theme-*` + `@stylexjs/stylex`; `@astryxdesign/cli` dev). Never the bare `astryx` npm package. No Tailwind (user, 2026-12-04).
- Theme mapping: start from Astryx's dark theme and override its colour, radius, spacing and type variables with the tokens below (StyleX `defineVars`/`createTheme`). The light theme gets the light column. Where Astryx has no matching variable, keep the token as a project StyleX var.
- Charts: Recharts, series colours `--s1`…`--s6`.
- Add-ons allowed when a task needs them: NumberFlow (reduced-motion aware), clsx.
- Never: Vaul (unmaintained).

## Tokens
Source of truth: the `:root` / `:root[data-mode="light"]` block in the approved mockup.
| Token | Dark (default) | Light | Use |
|---|---|---|---|
| `--bg` | `#0c0d10` | `#f6f7f9` | page background |
| `--surface` | `#14161a` | `#ffffff` | panels, cards |
| `--surface-2` | `#1b1e23` | `#f0f2f5` | nested cards, inputs |
| `--border` | `#2a2e35` | `#dfe2e7` | borders, dividers |
| `--track` | `#262a31` | `#e4e7ec` | gauge/bar tracks |
| `--fg` | `#e9eaee` | `#14161a` | body text |
| `--muted` | `#a0a5ae` | `#596070` | secondary text |
| `--accent` / `--accent-fg` / `--accent-soft` | `#82b6ff` / `#0c0d10` / `#172538` | `#1d5bd6` / `#ffffff` / `#e6eefc` | primary action, selection, focus (`--focus` = accent) |
| `--active` / `--active-soft` | `#46d49a` / `#12291f` | `#0b7a4b` / `#e3f5ec` | presence "active" |
| `--warn` / `--warn-soft` | `#f2b65a` / `#2e2410` | `#9a5800` / `#fdf1dc` | limit ≥ 80 %, other-account badge |
| `--danger` / `--danger-soft` / `--on-danger` | `#ff8a8a` / `#341a1c` / `#1a0b0b` | `#c42b2b` / `#fde7e7` / `#ffffff` | errors, revoke |
| `--s1`…`--s6` | `#82b6ff #46d49a #f2b65a #d6a2f7 #ff8a8a #6b7280` | `#2f6fe4 #0f8a5c #b7791f #8b4fd1 #d23c3c #7b8291` | chart series |

- Type: system UI sans (`ui-sans-serif, system-ui, "Segoe UI Variable Text", …`); numbers in mono (`ui-monospace, "Cascadia Mono", "SF Mono", …`), tabular. Scale: 11 / 12 / 13.5 (body) / 15 / 20 / 26 px.
- Spacing: 4 / 8 / 12 / 16 / 24 / 32 px (`--sp-1`…`--sp-6`).
- Radius: 8 px panels, 5 px controls, 999 px pills.
- Motion: 140–250 ms, ease-out on enter. The presence pulse, gauge fill and popover enter animation are all turned off under `prefers-reduced-motion`.

## Layout and ergonomics
- Mobile-first, one column on phones. On a phone the limits strip sits under the title, and the device cards come above the fold.
- Desktop: a sidebar nav with `G`+letter shortcuts, and an account switcher in the top bar.
- Screens: Overview, Usage, Accounts, People, Person detail, Session detail, Devices (+ pair dialog), Settings (admin only), Login, Invite, `/widget` (compact, ~300×200, no nav).
- The global filter bar has Harness, Provider, Model, Device, Person, Account and Range (7d/30d/90d). Filters live in the URL, and every chart and table follows them. Active filters show as removable chips.

## Components
- DeviceCard: name, presence dot + text, tool, project, session title, last activity, account badge.
- LimitGauge: % used, reset countdown, source label (live / estimate), per-device or per-person share bar.
- UsageChart: stacked bars by day, grouped by harness | provider | model | device | person | account.
- FilterPopover: a button opens a small translucent popover anchored under it (surface at 78 % opacity, backdrop blur, soft shadow). The popover is a compact list of option rows with a check mark, a "Clear" control in its header and a scrollable body (max 280 px). It closes on outside click or Esc, and Esc returns focus to the button. Rows are 36 px tall, or 44 px on touch screens. No bulky checkbox chips (user, 2026-12-04).
- PairDialog: shows the 6-digit code, a countdown and the copyable setup command.
- PeopleTable / PersonDetail: tokens, cost, sessions, active hours, cache-hit %, cost per session, window share, 14-day trend.

## Accessibility floors
- Contrast: WCAG AA in light and dark (94 token pairs checked).
- Touch targets: at least 44 px on touch screens.
- Every motion respects `prefers-reduced-motion`.
- Real states: loading, empty (no devices yet → pairing CTA), error (server unreachable, endpoint stale).
- Presence is never shown by colour alone (dot + "Active"/"Idle").
- Members in private mode see only their own data, enforced by the server. The UI only reflects it.

## Approved mockups
| Task | Path | Approved |
|---|---|---|
| 03 | `docs/design/mockups/03-dashboard/index.html` (style A, round 2 + filter popover) | user, 2026-12-04 |
