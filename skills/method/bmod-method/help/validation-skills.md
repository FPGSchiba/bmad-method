---
title: "Validation Skills in Detail"
when: "ux-audit vs retro; who reviews code"
tags: [validation, retrospective, ux-audit, usability, loom]
related: [method/review-choices, method/implementation-skills, method/artifact-lifetime, bmad-agent-ux-designer/ux-designer]
---

# Validation Skills in Detail

In this kit, building runs in Loom: mark the epic or story `loom: ready` in the planning repo.

| Reviewer | Scope | Who drives | Fixes |
|---|---|---|---|
| Sally (`ux-audit`) | Existing UI, prototype, or frontend codebase | Sally (UX Designer) | Bounded fix slices for Sofia |
| `bmad-retrospective` | Whole finished epic folder against `Done when` | Agents | Proposes action items & ADRs |

## When to use each

- **Sally (`ux-audit`):** Use when an existing UI, prototype, or frontend feels clunky or drifts from `DESIGN.md` / `EXPERIENCE.md`. Scores visual hierarchy, anti-slop craft, missing edge states, responsive/keyboard checks, and optional 3–5 goal-based usability tasks into bounded fix slices for Sofia.
- **`bmad-retrospective`:** Run once every epic ticket is `built`, `done`, or `dropped` (especially after unattended runs). Flags cross-story drift, duplication, and spec-vs-built gaps, writes `epic-<slug>-retrospective.md` + user-approved `adr-<slug>.md` files, and marks nothing `done` (Sofia closes the epic afterward).
