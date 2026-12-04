# Task 02: Skill vetting + installs, oc pin (2026-12-04)

Branch `feat/02-skills` from `main`. Status: planning.
Rules: `docs/ARCHITECTURE-ESSENTIALS.md` and `docs/TEAM.md` hard stops apply; psgs `security.md` §Supply chain.

## Decisions (user, 2026-12-04)
1. Install Emil Kowalski's skills: `emil-design-eng`, `prototype`, `break-ui`, `review-animations` (via `npx skills add emilkowalski/skills --skill <name>`), each only after its scan verdict and a yes.
2. Use `oc` via npx, pinned to the newest release ≥ 7 days old, `IMPER_DOWNLOAD_LIBCURL=0`.
3. Already installed and kept: psgs, ponytail, design-taste-frontend, astryx (the plugin skill). Run the supply-chain scan on taste + astryx too (Adopt-style rescan).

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

## Not in scope
- npm/cargo project dependencies (task 01).
