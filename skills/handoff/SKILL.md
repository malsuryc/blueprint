---
name: handoff
description: "End-of-session closeout and single-mission handoff workflow. Audits git/verification hygiene, preserves locked Active Milestone scope in a strictly capped (<= 40 lines) rolling NEXT.md baton, stops cleanly at milestone completion, and outputs a 1-line starter prompt when approved work remains."
---

# Handoff (Single-Mission Session Closeout)

Use at the end of **any** Triage/Research, Gear 1/Gear 2 Slice, or Debug session (e.g. `"handoff"`, `"commit and handoff"`, or embedded in a slice's opening stop condition).
Its job is to cleanly close the current mission so the next fresh session starts with full situational awareness in one short prompt — without re-paying the old chat's token history or letting scope drift.

## Hard Rules

1. **No new feature work or research.** Do not start implementing the next slice, fix unrelated bugs you just noticed, or launch speculative web searches. Record newly spotted issues in `NEXT.md` under `Discovered Landmines / Parked`.
2. **Strict `NEXT.md` budget (≤ 40 lines).** `NEXT.md` is a rolling tactical baton, never a changelog, PRD, or backlog dump. Delete completed items every handoff — completed history belongs in `git log`.
3. **Never launder unapproved ideas into `Up Next`.** Preserve `Active Milestone` (`Goal`, `Done when`, `Out of scope`) verbatim across slices. Only **explicitly user-approved slices** belong in `Up Next`. Unapproved agent suggestions, future nice-to-haves, and externally blocked tasks (e.g. `"when model/tool X is installed"`) go strictly under `Discovered Landmines / Parked`.
4. **Honest git & verification hygiene.** Never silently commit unverified code, and never finish a coding session without surfacing uncommitted or unverified changes.

---

## Step 1 — Audit Git & Verification Hygiene

1. Run `git status --short` and `git log -n 5 --oneline`.
2. **If code files were changed or created:**
   - Confirm `./scripts/verify-tier.sh` passed for the current tree (run it if not yet verified after the last edit).
   - If the user asked to commit (e.g. `"run handoff (commit slice + NEXT.md)"` or `"commit and handoff"`), wait until Step 2 finishes updating `NEXT.md` (and any `DIRECTION.md` sync) so verified code + handoff docs land in **one clean commit** (unless code was already committed prior to `handoff`).
   - If the user did *not* explicitly ask to commit, flag the uncommitted files clearly in the final summary so the user does not accidentally leave a dirty working tree across sessions.
3. **If this was a Triage / Research session:** confirm no accidental stray edits remain in tracked source files.

---

## Step 2 — Refresh Rolling `NEXT.md` (≤ 40 lines)

Read existing `NEXT.md` (if present), `SLICES.md` (if present), and `DIRECTION.md` (if present), then write or update `NEXT.md` at the repo root using **only these 4 sections** and **≤ 40 total lines**:

```markdown
# Next Horizon (Rolling — keep <= 40 lines)

## Active Milestone
- Goal: <static 1-line objective locked via adhoc or explicit user approval>
- Done when: <concrete stop condition where execution halts>
- Out of scope: <explicit guard against scope creep>

## Current State
- Shipped: <what just landed / verified>
- Gaps: <live runtime, env, or unrun check gaps, if any>

## Up Next
1. **<Slice title>** (`Gear 1|2`, `serial|parallelizable`) — <1-line outcome + key file/entry point>.
2. **<Slice title>** (`Gear 1|2`, `serial|parallelizable`) — <1-line outcome + key file/entry point>.

## Discovered Landmines / Parked
- <concrete bug, API/hardware gotcha, or parked/blocked idea with file:line ref>
```

Rules for maintaining `NEXT.md`:
- Keep **max 3–5 approved items** in `Up Next` and **max 3–5 bullets** in `Discovered Landmines / Parked`.
- Remove finished items immediately; verify line count (`wc -l NEXT.md <= 40`).
- **Keep `Active Milestone` static:** Copy the existing `Active Milestone` unchanged while approved slices remain. If no `Active Milestone` exists yet, only queue items the user explicitly confirmed in this session (never pad `Up Next` with speculative recommendations; suggest `adhoc` for multi-slice planning).
- **Milestone-Complete stop state:** When `Up Next` becomes empty or the `Done when` stop condition is met, replace `Active Milestone` with `- Status: Complete — run \`adhoc\` to scope the next milestone.` and set `Up Next` to `- (none)`.
- **Greenfield graduation:** If `SLICES.md` exists and all initial slices are complete, delete `SLICES.md` and mark `Active Milestone` complete (do not invent post-v1 `Up Next` items without user confirmation or `adhoc`).
- **Sync stale permanent truths:** If this session uncovered a permanent architectural boundary, new non-goal, or invalidated an explicit claim in `DIRECTION.md` (e.g. default model/runtime constraints) or `CONTEXT.md`, update that file directly rather than leaving contradictory prose behind.
- **Commit (if requested):** If verification passed and the user asked to commit, stage and commit the verified slice + updated `NEXT.md` (and any doc sync) cleanly in one commit. If code was already committed before `handoff`, commit `NEXT.md` as `docs: update NEXT.md handoff`.

---

## Step 3 — Emit Next-Session Starter Prompt (or Stop Gate)

1. Report concisely:
   - Git/commit status (clean commit hash, or explicit warning if uncommitted).
   - What changed in `NEXT.md` (line count confirmed ≤ 40) and whether `DIRECTION.md` / `CONTEXT.md` was synced.
2. **Branch on remaining approved scope:**
   - **If an approved item remains in `Up Next`:** Print **one copy-pasteable starter prompt** for the next fresh session targeting Item 1:
     - For Gear 1:
       `Read NEXT.md and execute item 1 (Gear 1). After ./scripts/verify-tier.sh passes, run handoff (commit slice + NEXT.md).`
     - For Gear 2:
       `Read NEXT.md and execute item 1 (Gear 2). After ./scripts/verify-tier.sh and blocker-only code-review pass, run handoff (commit slice + NEXT.md).`
     - Note whether Item 1 should run serially or is safe in a fresh **VS Code Agents Worktree**.
   - **If `Up Next` is empty / `Active Milestone` is complete:** Do **not** print an `"execute item 1"` starter prompt. Declare **Milestone Complete** and tell the user to run `adhoc` whenever they want to scope the next feature or wave.
3. **Stop.** State that this session's mission is complete and ready to close.
