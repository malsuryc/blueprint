---
name: handoff
description: "End-of-session closeout and single-mission handoff workflow. Audits git/verification hygiene, refreshes a strictly capped (<= 40 lines) rolling NEXT.md baton, and outputs a 1-line starter prompt for the next fresh session."
---

# Handoff (Single-Mission Session Closeout)

Use at the end of **any** Triage/Research, Gear 1/Gear 2 Slice, or Debug session (e.g. `"handoff"`, `"commit and handoff"`, or embedded in a slice's opening stop condition).
Its job is to cleanly close the current mission so the next fresh session starts with full situational awareness in one short prompt — without re-paying the old chat's token history.

## Hard Rules

1. **No new feature work or research.** Do not start implementing the next slice, fix unrelated bugs you just noticed, or launch speculative web searches. Record newly spotted issues in `NEXT.md` under `Discovered Landmines / Parked`.
2. **Strict `NEXT.md` budget (≤ 40 lines).** `NEXT.md` is a rolling tactical baton, never a changelog, PRD, or backlog dump. Delete completed items every handoff — completed history belongs in `git log`.
3. **Honest git & verification hygiene.** Never silently commit unverified code, and never finish a coding session without surfacing uncommitted or unverified changes.

---

## Step 1 — Audit Git & Verification Hygiene

1. Run `git status --short` and `git log -n 5 --oneline`.
2. **If code files were changed or created:**
   - Confirm `./scripts/verify-tier.sh` passed for the current tree (run it if not yet verified after the last edit).
   - If the user asked to commit (e.g. `"commit and handoff"` or `"commit and run handoff"` in the slice prompt) and verification passed, commit the verified slice cleanly using the repository's commit style.
   - If the user did *not* explicitly ask to commit, flag the uncommitted files clearly in the final summary so the user does not accidentally leave a dirty working tree across sessions.
3. **If this was a Triage / Research session:** confirm no accidental stray edits remain in tracked source files.

---

## Step 2 — Refresh Rolling `NEXT.md` (≤ 40 lines)

Read existing `NEXT.md` (if present) and `SLICES.md` (if present), then write or update `NEXT.md` at the repo root using **only these 3 sections** and **≤ 40 total lines**:

```markdown
# Next Horizon (Rolling — keep <= 40 lines)

## Current State
- Shipped: <what just landed / verified>
- Gaps: <live runtime, env, or unrun check gaps, if any>

## Up Next
1. **<Slice title>** (`Gear 1|2`, `serial|parallelizable`) — <1-line outcome + key file/entry point>.
2. **<Slice title>** (`Gear 1|2`, `serial|parallelizable`) — <1-line outcome + key file/entry point>.

## Discovered Landmines / Parked
- <concrete bug, API/hardware gotcha, or parked idea with file:line ref>
```

Rules for maintaining `NEXT.md`:
- Keep **max 3–5 items** in `Up Next` and **max 3–5 bullets** in `Discovered Landmines / Parked`.
- Remove finished items immediately; verify line count (`wc -l NEXT.md <= 40`).
- **Greenfield graduation:** If `SLICES.md` exists and all initial slices are complete, delete `SLICES.md` and carry only remaining post-v1 priorities into `NEXT.md`.
- **Permanent truths belong elsewhere:** If this session uncovered a permanent architectural boundary or non-goal, add a 1-line entry to `DIRECTION.md` (or `CONTEXT.md` for canonical domain terms) rather than keeping it forever in `NEXT.md`.
- If you committed code in Step 1, include `NEXT.md` in that commit (or commit `NEXT.md` as a small `docs: update NEXT.md handoff` commit if the code was already committed).

---

## Step 3 — Emit Next-Session Starter Prompt & Stop

1. Report concisely:
   - Git/commit status (clean commit hash, or explicit warning if uncommitted).
   - What changed in `NEXT.md` (line count confirmed ≤ 40).
2. Print **one copy-pasteable starter prompt** for the next fresh session targeting `Up Next` item 1:
   - For Gear 1:
     `Read NEXT.md and execute item 1 (Gear 1). After ./scripts/verify-tier.sh passes, commit and run handoff.`
   - For Gear 2:
     `Read NEXT.md and execute item 1 (Gear 2). After ./scripts/verify-tier.sh and blocker-only code-review pass, commit and run handoff.`
   - Note whether item 1 should run serially or is safe in a fresh **VS Code Agents Worktree**.
3. **Stop.** State that this session's mission is complete and ready to close.
