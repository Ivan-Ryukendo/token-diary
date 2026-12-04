# Task 02: Skill vetting + installs, oc pin (2026-12-04)

Branch `feat/02-skills` from `main`. Status: done (2026-12-04).
Rules: `docs/ARCHITECTURE-ESSENTIALS.md` and `docs/TEAM.md` hard stops apply; psgs `security.md` §Supply chain.

## Decisions (user, 2026-12-04)
1. Install Emil Kowalski's skills: `emil-design-eng`, `prototype`, `break-ui`, `review-animations` (via `npx skills add emilkowalski/skills --skill <name>`), each only after its scan verdict and a yes.
2. Use `oc` via npx, pinned to the newest release ≥ 7 days old, `IMPER_DOWNLOAD_LIBCURL=0`.
3. Already installed and kept: psgs, ponytail, design-taste-frontend, astryx (the plugin skill). Run the supply-chain scan on taste + astryx too (Adopt-style rescan).
4. Emil skills pinned to commit 64eb3de (2026-11-15). The newest commit was under 7 days old. Installed by copying the exact files the orchestrator scanned: emil-design-eng, choreograph (a helper that two skills reference), break-ui, review-animations and prototype (user, 2026-12-04, Q42).
5. `oc` dropped: its optional deps download native binaries (impers → libcurl at runtime, koffi prebuilds at install), and the opt-out is undocumented. Web reads now use the host fetch and `gh api` (user, 2026-12-04, Q43).

## Phases
| Phase | Goal | Sides | Shippable alone? |
|---|---|---|---|
| 1 | Researcher scans each skill/package: hidden instructions, install scripts, source, maintainer, release age, archived? 3-line verdict each | none | yes |
| 2 | Orchestrator shows verdicts; installs each approved item; records versions in TEAM.md + skills-lock.json | none | yes |

## Lanes
| Lane | Role | Model, effort | Owns (only these) | Reads | Depends on |
|---|---|---|---|---|---|
| R1 | Researcher | haiku 5.5, low | none (findings only) | skill repos, npm metadata | none |
| O | Orchestrator | — | `.agents/skills/**`, `skills-lock.json`, `docs/TEAM.md` | R1 verdicts | R1 |

## Gates
| Gate | After | Checks | Extra |
|---|---|---|---|
| G1 | phase 2 | lock file pinned; TEAM.md updated | user yes per item |

## Hard stops
Any install without a yes; any skill that asks agents to read secrets, run commands or send data elsewhere → report, don't install.

## Security
- Checklist areas touched: 14 (agent-instruction injection), supply chain.
- Sensitive paths changed: none.
- Audit suggested after this task: no.
- Review summary: —

## Repeat on each environment
| Step | Environment | Done |
|---|---|---|
| none | | |

## Mockups
Asked: no.

## Contract
n/a.

## Status
- R1 (haiku): scanned 7 items. Emil files rescanned in full by the orchestrator at 64eb3de: no secret, shell or URL instructions; the only invisible character is a ZWJ inside an emoji test string. design-taste-frontend is clean. astryx has one command instruction (a global npm install; ask first). The astryx managed-block hash could not be verified.
- O: installed 5 skills (`.agents/skills/` + `.claude/skills/` symlinks, now gitignored as a folder), skills-lock.json updated, TEAM.md updated. G1: lock pinned, TEAM.md updated, user yes per item. Done.

## Not in scope
- npm/cargo project dependencies (task 01).
