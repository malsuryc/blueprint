# Agent Guidelines — {{PROJECT_NAME}}

Read [CONTEXT.md](CONTEXT.md) for ubiquitous domain terminology and [DIRECTION.md](DIRECTION.md) for architectural boundaries and non-goals.

## Workflow (2-Gear Model)

- **Gear 0 — Greenfield Kickoff (complex new projects/subsystems only):** for raw ideas without a brief, run `shape` first to kill it or distill `rough.md`; then run `kickoff` (interrogated brief -> interactive prototype for UI -> distilled `CONTEXT.md`, `DIRECTION.md`, and ephemeral `SLICES.md`); never one-shot from a spec.
- **Gear 1 — Fast Slice (default):** for single-slice features, fixes, or prototypes, implement directly and run `./scripts/verify-tier.sh`.
- **Gear 2 — Hardened Slice (multi-file, stateful, ABI/schema, or parallel worktrees):**
  1. State a **4-line Task Contract** before editing:
     - **Outcome** — concrete capability or behavior that now works end-to-end.
     - **Smallest slice** — first representative path, route, or invariant to verify.
     - **Non-goals** — adjacent ideas explicitly kept out of scope.
     - **Stop condition** — exact verification tier + review/preview check where work stops.
  2. Run a fresh-context, **blocker-only** `code-review` (max 1 re-review pass) after verification passes.

## Design Discipline

- **Restraint over chrome:** push back against speculative abstractions, premature layers, and decorative UI clutter that do not serve a concrete mechanism in [DIRECTION.md](DIRECTION.md).
- **Evidence before optimization:** verify correctness on deterministic fixtures before tuning performance or expanding scope.

## Mechanical Verification (Tier Router)

Do not guess which checks to run. Run the path-aware Tier Router driven by [scripts/tiers.conf](scripts/tiers.conf):

```bash
./scripts/verify-tier.sh              # auto-run tiers matching current git diff + untracked files
./scripts/verify-tier.sh --dry-run    # preview which tiers would trigger
./scripts/verify-tier.sh --all        # run every tier (pre-release / cross-cutting)
```

Optional local git guardrail (blocks accidental pushes to `main` and runs the Tier Router before push):

```bash
git config core.hooksPath .githooks
```

## Repo-Specific Rules

<!-- Add only concrete, non-obvious invariants and footguns here. Prune rules that become enforced by linters/tests/hooks. -->
