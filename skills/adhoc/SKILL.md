---
name: adhoc
description: "Brownfield feature and post-v1 milestone scoping workflow. Grounds new ideas or next-wave features in existing repo reality (DIRECTION.md, CONTEXT.md, code), grills scope and trade-offs conversationally, and either kills/parks the idea or locks a static Active Milestone with a hard stop point into NEXT.md."
---

# Adhoc (Brownfield Feature & Wave Scoping)

Use in an **existing repository** (post-v1 or brownfield) when exploring a new feature, planning a 1–4 slice milestone, or turning fuzzy *"what should we build next?"* thoughts into a locked, bounded scope **before** running slice sessions with `handoff`.
Do **not** use for greenfield projects without a codebase (use `shape` → `kickoff`), or for obvious single-file bug fixes (execute Gear 1 directly).

## Hard Rules

1. **No production code during `adhoc`.** This is a scoping and shaping mission, never slice execution. Do not edit application source files, install tools/packages, or start implementing Item 1 in the same session.
2. **Kill-friendly & anti-creep.** Telling the user *"don't build this — existing mechanism X already covers 80%"* or *"this conflicts with `DIRECTION.md` Non-Goal Y — drop it or explicitly amend `DIRECTION.md` first"* is a first-class successful outcome.
3. **Conversational pacing.** Ask **1–2 sharp, concrete questions per turn** grounded in repo evidence. Never dump a generic checklist form.
4. **Never lock unapproved items.** Only slices the user explicitly approves may enter `Up Next` in `NEXT.md`. Speculative suggestions, future nice-to-haves, and externally blocked tasks (e.g. *"once model/tool X is installed"*) stay strictly in `Discovered Landmines / Parked`.

---

## Step 1 — Ground in Repo Reality

Before proposing directions, verify the actual state of the repository:

1. Read `CONTEXT.md`, `DIRECTION.md` (especially `Explicit Non-Goals` and `Evidence & Honesty Policy`), `NEXT.md` (if present), and `git log -n 8 --oneline`.
2. Inspect the relevant code touchpoints and verify external runtime/environment prerequisites (e.g., whether referenced local models, binaries, or services actually exist) so the plan does not rely on missing assumptions.
3. Present a concise reality check:
   - What already exists, what contradicts `DIRECTION.md`, and any missing prerequisites or stale docs.
   - **1–3 concrete scope options** *plus* an explicit **"don't build / tiny workaround"** option, stating honest maintenance costs and trade-offs.
4. Stop and ask 1–2 focused questions — do **not** write `NEXT.md` yet.

---

## Step 2 — Grill Scope, Cuts & Stop Point

Through brief back-and-forth (typically 1–2 exchanges), lock down the load-bearing boundaries:

- **Core outcome vs. creep:** What specific pain or capability makes this wave worth doing, and what adjacent temptations are explicitly **Out of scope**?
- **Static Stop Point (`Done when`):** What concrete observable end-state finishes this milestone so `handoff` halts and hands back to the user instead of continuing indefinitely?
- **Prerequisite honesty:** If a slice depends on manual external setup (installing a CLI/model or editing another repo), either park it until ready or make the prerequisite an explicit pre-flight check — never bury a blocked dependency inside `Up Next`.
- **Escalation check:** If the proposed feature introduces a major new interactive UI workflow or brand-new subsystem, recommend graduating to `kickoff` Phase 2 (`prototype/preview.html`) instead of locking directly into `NEXT.md`.

---

## Step 3 — Explicit Go / Kill Gate → Lock `NEXT.md` & Stop

Wait for the user's explicit verdict before writing anything:

- **Kill / Park:** If the idea isn't worth pursuing now, optionally add a 1-line note under `Discovered Landmines / Parked` (if `NEXT.md` exists) and stop cleanly.
- **Go → Write/Refresh `NEXT.md` (≤ 40 lines):** Only after explicit user confirmation of the milestone goal, stop point, and slice list, write `NEXT.md` at the repo root using the shared `handoff` schema:

```markdown
# Next Horizon (Rolling — keep <= 40 lines)

## Active Milestone
- Goal: <static 1-line objective>
- Done when: <hard stop condition where execution halts>
- Out of scope: <explicit guard against scope creep>

## Current State
- Shipped: <brief baseline from current repo>
- Gaps: <real runtime, env, or unrun check gaps, if any>

## Up Next
1. **<Approved slice title>** (`Gear 1|2`, `serial|parallelizable`) — <1-line outcome, key file/entry point, and concrete boundary>.
2. **<Approved slice title>** (`Gear 1|2`, `serial|parallelizable`) — <1-line outcome, key file/entry point, and concrete boundary>.

## Discovered Landmines / Parked
- <concrete landmine, deferred idea, or externally blocked follow-up>
```

Rules when locking `NEXT.md`:
- Keep **1–4 explicitly approved slices** in `Up Next` and verify `wc -l NEXT.md <= 40`.
- Move any unapproved brainstorm items or externally blocked work out of `Up Next` and into `Discovered Landmines / Parked`.
- If this session explicitly amended an architectural boundary, default, or non-goal, update `DIRECTION.md` (or `CONTEXT.md`) in the same step so durable docs stay truthful.

### Handoff & Stop

- Report `NEXT.md` locked (with line count ≤ 40) and whether `DIRECTION.md` / `CONTEXT.md` was updated (flagging uncommitted doc changes if not asked to commit).
- Print **one copy-pasteable starter prompt** for Item 1:
  - For Gear 1:
    `Read NEXT.md and execute item 1 (Gear 1). After ./scripts/verify-tier.sh passes, run handoff (commit slice + NEXT.md).`
  - For Gear 2:
    `Read NEXT.md and execute item 1 (Gear 2). After ./scripts/verify-tier.sh and blocker-only code-review pass, run handoff (commit slice + NEXT.md).`
  - Note whether Item 1 should run serially or is safe in a fresh **VS Code Agents Worktree**.
- **Stop.** Never start implementing Item 1 in the same session unless the user explicitly asks.
