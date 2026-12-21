---
name: shape
description: "Pre-kickoff idea grilling and direction shaping. Reality-checks raw ideas against existing tools and constraints, probes underlying motivation via brief conversation, and ends in either a clean Kill or a concise rough.md ready for the kickoff skill."
---

# Shape (Pre-Kickoff — Idea Grilling)

Use **before `kickoff`** when an idea is still raw, fuzzy, or unproven (no `rough.md` yet) and you want to pressure-test whether it is worth building and what general direction fits best.
Do **not** use once you already have a committed `rough.md` or for routine features/fixes — go straight to `kickoff` (Gear 0) or Gear 1 / Gear 2 (`AGENTS.md`).

## Hard Rules

1. **Never do `kickoff`'s work.** Do not write production code, prototypes (`prototype/preview.html`), repo scaffolding, `CONTEXT.md`, `DIRECTION.md`, or `SLICES.md`. Do not run multi-field v1 scoping questionnaires (UI layouts, output formats, schemas, slice plans).
2. **Kill-friendly / anti-sycophancy.** Treating an idea as *"not worth building — drop it or use tool X"* is a first-class successful outcome. Never talk the user into building something low-ROI or high-maintenance.
3. **Conversational pacing.** Ask **1–2 sharp, open questions per turn** reacting to what the user actually said. Never dump a checklist form.
4. **Park for Kickoff.** Whenever a concrete v1 detail, UX flow, or edge case surfaces during brainstorming, do **not** interrogate it — park it as a bullet under `Open Questions for Kickoff` and stay focused on *why / whether / which direction*.

---

## Step 1 — Reality Check & Directions

Before elaborating on features, ground the raw idea in reality:

1. Check existing open-source / built-in tools, recent platform or protocol gotchas, and relevant local hardware/environment constraints (use web search and local workspace checks when helpful).
2. Present **1–3 workable directions** *plus* an explicit **"use/adapt existing tool X / don't build"** option, highlighting honest trade-offs and the biggest dealbreaker or maintenance trap up front.
3. Stop and ask 1–2 focused questions — do **not** assume the user is ready to commit to v1.

---

## Step 2 — Grill the Pure Idea

Through brief back-and-forth conversation, surface the user's underlying thoughts rather than just their literal first prompt. Probe whichever tensions are most unclear:

- **Pain vs. Curiosity:** Is this fixing a recurring annoyance, or mainly an excuse to tinker/learn a capability? (Both are valid, but they lead to very different shapes.)
- **Outcome vs. Mechanism:** What do you actually want at the end — the final artifact, a live experience, or removing one specific friction point?
- **The 80% Test:** If existing tool X or a tiny workaround already gets 80% there, what missing 20% still bothers you enough to build?
- **Effort & Maintenance Ceiling:** Is this a 1-hour throwaway script, a daily personal utility, or something worth maintaining when upstream APIs change?

Mirror back contradictions or unspoken trade-offs plainly so the user can react and clarify what they actually care about.

---

## Step 3 — Explicit Go / Kill Gate

Wait for the user's explicit verdict before writing anything:

- **Kill / Reuse:** If the idea isn't worth building, stop cleanly (noting the best existing tool or workaround if relevant) and end the workflow.
- **Go → Write `rough.md` (≤ ~35 lines):** Only when the user explicitly confirms a direction feels worth pursuing, distill the conversation into `rough.md` (in the target directory the user chooses, or current directory if confirmed) with exactly these 5 compact sections:
  1. **Intent & Why Now** — Underlying motivation/pain and what "worth the effort" looks like.
  2. **Build vs. Reuse Finding** — Existing tools/workarounds checked and the specific gap left.
  3. **Chosen Direction** — One short paragraph on the selected shape, plus one line noting rejected directions and why.
  4. **Hard Constraints & Gut Non-Goals** — Dealbreakers discovered in chat (hardware, privacy, effort cap, things explicitly unwanted).
  5. **Open Questions for Kickoff** — Intentionally deferred v1, UX, and boundary questions for `kickoff` Phase 1 to grill.

### Handoff & Stop

- Report `rough.md` created and suggest the next step: `"run 'kickoff' and read rough.md"`.
- **Stop.** Never auto-invoke `kickoff` or start Phase 1 interrogation in the same turn unless the user explicitly asks.
