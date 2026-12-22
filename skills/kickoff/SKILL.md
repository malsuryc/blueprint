---
name: kickoff
description: "Gear 0 greenfield inception workflow for complex new projects or major subsystems. Interrogates a rough brief (e.g. rough.md), builds and iterates an interactive HTML prototype for UI/interactive work, and distills stabilized decisions into CONTEXT.md, DIRECTION.md, and an ephemeral vertical SLICES.md plan so implementation never one-shots from a spec."
---

# Kickoff (Gear 0 — Greenfield Inception)

Use **once** at the start of a complex new project or major greenfield subsystem (e.g. `"run 'kickoff' and read rough.md"`).
If the idea is still raw (no `rough.md` and no committed direction yet), run the `shape` skill first to reality-check, grill the core idea, and either kill it or distill `rough.md` before starting Kickoff.
Do **not** use for routine features, bug fixes, or single-slice changes — those belong in Gear 1 / Gear 2 (`AGENTS.md`).

Kickoff is **separate from `init-agentic`** and works in either order:
- Run `init-agentic` before Kickoff → Kickoff fills in the scaffolded `CONTEXT.md` and `DIRECTION.md`.
- Run Kickoff first → `init-agentic` later preserves your `CONTEXT.md` and `DIRECTION.md` (existing files are skipped unless `--force` is passed).

## Hard Rules

1. **No production code during Kickoff.** Do not create application source trees, install packages, or one-shot an implementation from the brief. The only code written during Kickoff is a throwaway, zero-dependency interactive prototype (`prototype/preview.html`) in Phase 2.
2. **Honest debate, no rubber-stamping.** Treat Phase 1 as adversarial design review, not a polite intake form. Never accept the user's first answers uncritically and jump straight to the Inception Brief or prototype. Call out contradictions, hidden complexity, and disguised scope creep with an explicit, opinionated take.
3. **Enforce phase gates.** Never silently advance from Phase 1 → Phase 2 → Phase 3, and never start implementing Slice 1 at the end of Phase 3. Wait for explicit user confirmation at each gate.
4. **No bloated PRDs or ticket dumps.** Do not generate multi-document specs or granular task backlogs. Distill everything into `CONTEXT.md`, `DIRECTION.md`, and a compact `SLICES.md` (5–8 vertical slices).
5. **Prototype is an oracle, not production architecture.** Treat `prototype/preview.html` as the concrete reference for flows, states, and feel — never blindly copy prototype shortcuts into production code.

---

## Phase 1 — Interrogate & Stress-Test the Brief

1. Read the user's input file (e.g. `rough.md`) and any existing repo docs (`AGENTS.md`, `CONTEXT.md`, `DIRECTION.md`). Treat any `Open Questions for Kickoff` in `rough.md` as starting leads, not the whole agenda.
2. **Hunt for load-bearing risks — skip generic checklist trivia.** Do not waste turns on surface filler unless genuinely blocking. Target the decisions that will break the architecture, data model, or UX if guessed wrong:
   - **Contradictions & hidden complexity taxes:** Where do two requirements fight each other, or where does a casual ask quietly drag in heavy v1 machinery (sync, auth, conflict resolution, persistence, background jobs, recovery)?
   - **Source of truth, domain nouns & invariants:** What state is authoritative, which concepts could be conflated, and what state transitions are illegal?
   - **Ugliest real-world failure & edge states:** Cold-start/empty state, partial failure, stale/offline data, bad input, and undo/recovery paths.
   - **Ruthless v1 cut & primary flow:** What single end-to-end journey proves the core bet, and what tempting pieces already in the brief should be *cut* from v1?
   - **Hard boundaries:** Irreversible runtime/platform, external dependency, or latency/hardware constraints.
3. **Debate conversationally (do not run a 1-shot option form):**
   - Ask **2–4 sharp, concrete questions** per turn tied to specific tensions in the brief, stating your honest read or preferred cut where relevant so the user has a real stance to push back against.
   - Avoid multi-choice option menus for design trade-offs (reserve structured options only for simple factual constraints like target runtime/platform).
   - **Mandatory challenge pass:** After the user replies, do **not** immediately summarize and offer Phase 2. React critically to what they just chose:
     - Flag any tension or contradiction between their answers (or with `rough.md`).
     - Name the concrete cost of their choice (*"Picking X means v1 has to handle Y — worth paying, or should we simplify to Z?"*).
     - Push back if v1 still smells bloated or a failure mode was hand-waved.
   - **Convergence gate (not a fixed round count):** Keep debating until no major contradictions, unexamined failure modes, or scope traps remain (typically 2–3 focused exchanges). Do **not** debate visual layout or micro-interactions in prose — explicitly punt visual/UX feel to Phase 2.
4. Once the load-bearing tensions are genuinely resolved, summarize the locked-in decisions, accepted trade-offs, invariants, and explicit non-goals as a concise **Inception Brief** (≤ 25 lines) and stop for confirmation.
5. **UI check before Phase 2:**
   - If the project has an interactive UI or visual workflow → proceed to **Phase 2** upon confirmation.
   - If the project is **non-UI** (pure CLI, library, backend service, numerical/math pipeline) → explicitly ask the user to confirm **skipping Phase 2** and proceeding directly to **Phase 3**.

---

## Phase 2 — Interactive HTML Prototype *(UI / Interactive Projects)*

1. Create a single, self-contained, zero-dependency HTML file at `prototype/preview.html` (inline CSS + vanilla JS, realistic mock data, no build step or package installs).
   - Keeping it at `prototype/preview.html` avoids clashing with production `index.html` and keeps `scripts/verify-tier.sh` from triggering code tiers during prototyping.
2. Cover the **core flows, layout, and key states** (happy path, empty state, error/edge state) with real interactivity so clicking through stress-tests the mental model. Prioritize flow clarity and feel over pixel-perfect polish.
3. Ask the user to inspect/click through `prototype/preview.html` (e.g. via VS Code's built-in browser), **explicitly calling out any flow that felt awkward, overcrowded, or exposed an unresolved edge case while building it**, and iterate rapidly until the flows and feel are right.
4. **Hard gate:** Do not move to Phase 3 until the user confirms the prototype feels right (or explicitly approves graduating to Phase 3).

---

## Phase 3 — Distill & Hand Off to Gear 1 / Gear 2

Distill every stabilized decision into the repository's durable files:

1. **`CONTEXT.md`** — Ubiquitous domain vocabulary only (canonical terms, invariants, and what each concept is *not* confused with). Keep implementation details out; follow `domain-modeling` conventions.
2. **`DIRECTION.md`** — Goal (2–3 sentences), System Boundaries, Evidence & Honesty Policy (known constraints/failure modes), and **Explicit Non-Goals** locked in during Phase 1–2.
3. **`SLICES.md`** *(ephemeral greenfield roadmap — replace with rolling `NEXT.md` via `handoff` once initial build lands)* — Break the build into **5–8 thin vertical slices** so implementation happens piece by piece and never one-shots from a spec. Include:
   - Header note: *"Ephemeral greenfield slice plan. Execute one slice per session (Gear 1 / Gear 2 or VS Code Agents Worktree), closing each with `handoff`. Replace with rolling `NEXT.md` once the initial build lands."*
   - For each slice:
     - **Slice N — Name** (one concrete end-to-end vertical capability; Slice 1 is always the walking skeleton + Tier 1 verification gate).
     - **Prototype ref:** Specific screen/flow/state in `prototype/preview.html` (or `N/A` if Phase 2 was skipped).
     - **Task Contract seed:** Outcome, Smallest slice, Non-goals, Stop condition (including which `scripts/tiers.conf` or `verify-app` check it wires/runs).
     - **Execution:** `serial` (blocks later slices) or `parallelizable` (safe to run in a separate VS Code Agents Worktree once prerequisites land).
4. **`.agents/skills/verify-app/SKILL.md` *(if present)*:** Replace placeholder checks with concrete smoke assertions / viewports / invariants learned in Phases 1–2.

### Handoff & Stop

- Report the files created/updated.
- If `AGENTS.md` / `scripts/verify-tier.sh` are not present yet, remind the user they can run `init-agentic . --stack <stack>` (which will preserve `CONTEXT.md` and `DIRECTION.md`).
- Present **Slice 1** ready for execution in a fresh session (ending with `handoff`) — then **stop**. Do not begin coding Slice 1 in the same turn unless the user explicitly asks.

---

## Drift Recovery Rule (During Subsequent Slices)

If an early implementation slice drifts far from `prototype/preview.html` or `DIRECTION.md`, or starts stacking workarounds against its own abstractions:
1. Stop patching the drifted code.
2. Harvest the newly discovered constraints or non-goals into `DIRECTION.md` / `CONTEXT.md` (and adjust `SLICES.md` if needed).
3. Discard the drifted worktree/branch and restart the slice cleanly from the updated context.
