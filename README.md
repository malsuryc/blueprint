# Agentic Project Blueprint

Reusable starter kit and mechanical guardrail layer for fast, agentic-led development (2-Gear workflow).

## Philosophy: The 2-Gear Workflow (+ Optional Gear 0 Kickoff)

Avoid heavyweight multi-document waterfall ceremonies (`grill -> PRD -> tickets`) for routine work. Keep persistent invariants in three small files (`AGENTS.md`, `CONTEXT.md`, `DIRECTION.md`) and shift gears by risk:

- **Pre-Kickoff — Idea Shaping (optional, for raw greenfield ideas before committing):**
  Via the `shape` skill: reality-checks existing tools/constraints, grills the underlying motivation in conversation, and ends in either a clean **Kill / Reuse** or a concise `rough.md` ready for `kickoff`.
- **Gear 0 — Greenfield Kickoff (optional, one-time for complex new projects/subsystems):**
  Separate from `init-agentic`, via the `kickoff` skill (e.g. prompt `"run 'kickoff' and read rough.md"`):
  `Brief (rough.md)` -> `Interrogated Spec` -> `Interactive HTML Prototype (prototype/preview.html, UI projects)` -> `Distill into CONTEXT.md + DIRECTION.md + ephemeral SLICES.md` -> hand off to Gear 1/2 piece by piece (never one-shot from a spec).
- **Brownfield Feature / Wave Scoping (`adhoc` skill):**
  For post-v1 features or multi-slice waves in an existing repo: grounds ideas in `DIRECTION.md`, `CONTEXT.md`, and current code/runtime reality, grills scope & cuts conversationally, and either **Kills / Parks** the idea or locks a static `Active Milestone` (Goal, `Done when` stop point, Out of scope, and approved `Up Next` slices) into `NEXT.md`.
- **Gear 1 — Fast Slice (default, ~80% of work):**
  `Prompt` -> *(4-line Task Contract if multi-file)* -> `Vertical Slice` -> `./scripts/verify-tier.sh` -> `handoff` (single commit + `NEXT.md`).
- **Gear 2 — Hardened Slice (~20% — cross-cutting, stateful/schema/ABI, or parallel worktrees):**
  Gear 1 + fresh-context blocker-only `code-review` (max 1 re-review pass) before running `handoff`.
- **Session Handoff (`handoff` skill + rolling `NEXT.md`):**
  Keep one mission per session (Shaping/Triage ≠ Slice coding). Close any slice with `handoff` to check git hygiene, preserve the locked `Active Milestone` in a strictly capped **≤ 40-line `NEXT.md`** baton (never laundering unapproved suggestions into `Up Next`), and either emit a 1-line starter prompt for the next approved slice or **stop cleanly at Milestone Complete**.

## Global vs. Project-Local Edge Tools

- **Global (`~/.agents/skills/`)**: keep minimal (8 core on-demand skills: `domain-modeling`, `tdd`, `code-review`, `hf-cli`, `shape`, `kickoff`, `adhoc`, `handoff`).
- **Global MCPs (`~/.config/Code/User/mcp.json`, `~/.copilot/mcp-config.json`)**: keep empty. VS Code's built-in browser handles Playwright/screenshots natively.
- **Project-local (`.vscode/mcp.json`, `.agents/skills/verify-*/SKILL.md`)**: scope domain MCPs (MATLAB, Dart, Supabase, Linear, Figma) and verification skills strictly to the repos that need them.

## Usage

Bootstrap a new or existing project:

```bash
/home/yhc/Projects/blueprint/bin/init-agentic <target-dir> --stack <minimal|web|systems|flutter|python|matlab>
```

Options:
- `--stack <name>` — choose a `scripts/tiers.conf` + `.vscode/mcp.json` + `.vscode/tasks.json` preset under `templates/stacks/` (default: `minimal`).
- `--name <project-name>` — project display name for doc headers (default: target directory basename).
- `--install-hooks` — run `git config core.hooksPath .githooks` inside the target repo (if it is a git repo).
- `--upgrade-engine` — update **only** the 4 engine files (`scripts/verify-tier.sh`, `scripts/agent-guardrail.py`, `.github/hooks/guardrails.json`, `.githooks/pre-push`) in an existing repo without touching project docs (`AGENTS.md`, `CONTEXT.md`, `DIRECTION.md`, `tiers.conf`, `.vscode/*`).
- `--force` — overwrite existing template files (by default existing files are preserved).

Optional PATH and global skill symlinks so you can run `init-agentic`, `audit-agentic`, and the `shape` / `kickoff` / `adhoc` / `handoff` skills anywhere:

```bash
ln -sfn /home/yhc/Projects/blueprint/bin/init-agentic ~/.local/bin/init-agentic
ln -sfn /home/yhc/Projects/blueprint/bin/audit-agentic ~/.local/bin/audit-agentic
ln -sfn /home/yhc/Projects/blueprint/skills/shape ~/.agents/skills/shape
ln -sfn /home/yhc/Projects/blueprint/skills/kickoff ~/.agents/skills/kickoff
ln -sfn /home/yhc/Projects/blueprint/skills/adhoc ~/.agents/skills/adhoc
ln -sfn /home/yhc/Projects/blueprint/skills/handoff ~/.agents/skills/handoff
```

## Maintenance & Hygiene

- **Keep durable boundaries, prune prose as models improve:** keep mechanical checks (`tiers.conf`, `verify-tier.sh`, `agent-guardrail.py`), domain nouns (`CONTEXT.md`), and explicit non-goals (`DIRECTION.md`). Delete defensive prose rules in `AGENTS.md` when stronger models stop needing them (soft target: `< 50` lines).
- **Add new stacks by extraction:** create `templates/stacks/<stack>/{tiers.conf,mcp.json,tasks.json}` once proven on a real repo; `tests/test-blueprint.sh` auto-discovers every stack folder.
- **Upgrade existing repos safely:** run `init-agentic <repo> --upgrade-engine` to refresh engine files without touching project-owned docs.
- **Monthly 10-second usage audit:** run `audit-agentic --days 30` to verify global MCPs remain at `0` and identify unused global skills to archive.

## VS Code Agents Run Commands & Worktree Hooks

Each stack template ships a `.vscode/tasks.json` using VS Code Agents' native schema:
- `"inAgents": true` exposes tasks (such as `Verify changed tier` or `Start dev server`) in the Agents Run button.
- `"runOptions": { "runOn": "worktreeCreated" }` automatically runs dependency setup (`npm install`, `flutter pub get`, `uv sync`) whenever you start a **New Worktree** session in VS Code Agents.

## Parallel Worktrees (VS Code Agents) & Deprecated `wt-agent`

Use **VS Code Agents' native Worktree support** (paired with `.vscode/tasks.json`'s `"runOn": "worktreeCreated"` hook above) for isolated parallel slices.

> **Deprecated / Abandoned:** `bin/wt-agent` (`tmux` + Copilot CLI worktree orchestrator) and [BENCHMARK.md](BENCHMARK.md) are **abandoned** and superseded by VS Code Agents' built-in worktree workflow. Both files (and `tests/test-wt-agent.sh`) remain in this repository for historical reference only.

## What Gets Scaffolded

| File | Purpose |
| --- | --- |
| `AGENTS.md` | Lean repo rules, 4-line Task Contract, 2-Gear policy, and Tier Router pointer |
| `CONTEXT.md` | Ubiquitous domain vocabulary (update via `domain-modeling` when concepts solidify) |
| `DIRECTION.md` | Architectural boundaries, evidence/honesty policy, and explicit non-goals |
| `scripts/tiers.conf` | Declarative path-glob -> Verification Tier table |
| `scripts/verify-tier.sh` | Path-aware Tier Router (`--dry-run`, `--base <ref>`, `--tier <id>`, `--files`, `--all`) |
| `scripts/agent-guardrail.py` | Fail-closed Copilot `preToolUse` command guardrail |
| `.github/hooks/guardrails.json` | Official GitHub Copilot v1 hook wiring `scripts/agent-guardrail.py` |
| `.githooks/pre-push` | Blocks accidental direct push to `main`/`master` and runs `scripts/verify-tier.sh` |
| `.vscode/mcp.json` | Stack-scoped MCP config (empty by default for zero context bloat) |
| `.vscode/tasks.json` | VS Code Agents Run button tasks (`inAgents: true`) + `worktreeCreated` auto-setup |
| `.agents/skills/verify-app/SKILL.md` | Starter template for a project-local verification skill |

## Self-Test

```bash
./tests/test-blueprint.sh
./tests/test-wt-agent.sh
```
