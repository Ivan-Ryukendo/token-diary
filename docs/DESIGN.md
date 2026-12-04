# Design: token-diary

Read before any frontend work. Status: draft. It locks only after the user approves a mockup (task 03).

## Direction
Style: to be picked from 3 mockup variants (user, 2026-12-04):
1. Calm dark, data-dense (Linear/Vercel-like), with a light mode.
2. Minimal light: white space, soft colours, very readable for non-technical family.
3. Playful/warm: rounded cards, friendly colours, emoji presence (🟢 active).
The first screen must answer at a glance: "Who's using it right now?" and "How much limit is left?" Avoid: clutter, tiny charts on phones, dark patterns.

## Design system (picked per project)
- Base: Astryx (`@astryxdesign/core` + `@astryxdesign/theme-*` + `@stylexjs/stylex`; `@astryxdesign/cli` dev). Theme chosen with the direction. Never the bare `astryx` npm package. No Tailwind (user, 2026-12-04).
- Charts: Recharts.
- Add-ons allowed when a task needs them: NumberFlow (animated numbers, reduced-motion aware), clsx.
- Decorative (opt-in per screen): none planned.
- Tools: Emil's `prototype` for the mockup switcher (after its install is approved).
- Never: Vaul (unmaintained).

## Tokens
Filled when the mockup is approved (from the Astryx theme).
| Token | Light | Dark | Use |
|---|---|---|---|
| `--bg` | | | page background |
| `--fg` | | | body text |
| `--accent` | | | primary action |
| `--active` | | | presence "active" |
| `--warn` | | | limit ≥ 80 %, other-account badge |

Type scale: TBD. Spacing scale: TBD. Radius: TBD.
Motion: 150–250 ms, ease-out on enter; presence pulse and gauge fill are disabled under `prefers-reduced-motion`.

## Layout and ergonomics
- Mobile-first: one column on phones; device cards + limit gauges above the fold.
- Screens: Overview (presence + limits + today), Usage (charts: day, device, tool × provider × model, project), Devices (pair, rename, revoke, opt-outs), Settings (plan budgets, widget keys, logout). Login page.
- `/widget`: compact, ~300×200, no navigation.

## Components
- DeviceCard: name, presence dot, tool, project, session title, last activity, account badge.
- LimitGauge: % used, reset countdown, source label (live / estimate), per-device share bar.
- UsageChart: stacked bars by day; group by device | tool | model.
- PairDialog: shows the 6-digit code + countdown + the copyable setup command.

## Accessibility floors
- Contrast: WCAG AA in light and dark
- Touch targets: at least 44 to 48 px
- Every motion respects `prefers-reduced-motion`
- Real states: loading, empty (no devices yet → pairing CTA), error (server unreachable, endpoint stale)
- Presence is not shown by colour alone (dot + text "Active"/"Idle")

## Approved mockups
| Task | Path | Approved |
|---|---|---|
