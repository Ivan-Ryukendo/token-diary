# Progress

Status only, never a rule. Strict token mode: keep under ~5 KB; move older entries to `archive/PROGRESS-<date>.md`.

Active task: none (Wave 0 done 2026-12-04; next: Wave 1, task 05 D1 schema)

## Now
Wave 0 done: design locked, skills installed, log formats spec + fixtures, scaffold + CI, README/CONTRIBUTING/security policy. All Wave 0 branches combined into one branch and one PR to `main` (user, 2026-12-04); the per-task branches were deleted. Local tools live in `.tools/` (no C: installs); run `. .tools/env.sh` first.

## Done
- [x] Setup (grill, docs, wave plan)
- [x] Wave 0

## Decision log
- 2026-12-04: Full Setup grill Q1–Q31 (user). Owning docs: PRD, ARCHITECTURE, SECURITY, TEAM, DESIGN. Log: kept locally in gitignored `docs/private/`.
- 2026-12-04: Hook-based agent replaced by a tiny Rust background app (user, Q16).
- 2026-12-04: Build own instead of fork/contribute to TokenTracker (user, Q18).
- 2026-12-04: Astryx chosen as UI base, so Tailwind is dropped (user Q22 + orchestrator).

- 2026-12-04: Round 2 mockup approved, DESIGN.md locked; filter dropdowns are translucent anchored popovers (user).
- 2026-12-04: Style A dark picked. Team/office scope moved INTO v1: people, admin/member roles, private|transparent mode, filters, Accounts/People/Session screens (user, Q35–Q37). Owning docs: PRD 2/3/4, architecture 1/3/4/6, SECURITY.
- 2026-12-04: Wave 0 grill: synthetic fixtures now, redacted real samples deferred (Q38); Biome (Q39); Rust 1.100.1 (Q40); no public website in v1, the README is the landing page (Q41). Owning docs: cards 01, 04; ROADMAP.
- 2026-12-04: Q42 Emil skills at 64eb3de; Q43 oc dropped; Q44 deps approved; Q45 gnu toolchain + w64devkit in .tools; Q46 vitest-plugin swap + ws override (audit 0); Q47 privacy never-send rules in the 8-formats spec. Rule: nothing installed on C: (user).
- 2026-12-04: Public GitHub repo (user, Q48). Rule: no personal data ever goes to GitHub (user, Q49). History rewritten before the first push: author is the GitHub noreply address; idea and grill log moved to gitignored `docs/private/`; account-login details removed from SECURITY.md.
- 2026-12-04: One combined branch per wave, not one per task, on GitHub (user). Owning doc: ROADMAP git cycle.

## Session log
- 2026-12-04: psgs Setup: idea → 31-question grill → docs + wave plan.
- 2026-12-04: Task 03 mockups (2 rounds) → DESIGN.md locked.
- 2026-12-04: Wave 0 run with parallel lanes (04 research + fixtures, 01 scaffold in a worktree). Reviews: 04 pass with fixes (all fixed), 01 approve (3 Low fixed).
