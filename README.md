# Agentic Project Blueprint

Reusable starter kit and mechanical guardrail layer for fast, agentic-led development (2-Gear workflow).

## Philosophy: The 2-Gear Workflow

Avoid heavyweight multi-document waterfall ceremonies (`grill -> PRD -> tickets`) for routine work. Keep persistent invariants in three small files (`AGENTS.md`, `CONTEXT.md`, `DIRECTION.md`) and shift gears by risk:

- **Gear 1 — Fast Slice (default, ~80% of work):**
  `Prompt` -> *(4-line Task Contract if multi-file)* -> `Vertical Slice` -> `./scripts/verify-tier.sh` -> `Done`.
- **Gear 2 — Hardened Slice (~20% — cross-cutting, stateful/schema/ABI, or parallel worktrees):**
  Gear 1 + fresh-context blocker-only `code-review` (max 1 re-review pass) before committing.

## Global vs. Project-Local Edge Tools

- **Global (`~/.agents/skills/`)**: keep minimal (4 core on-demand skills: `domain-modeling`, `tdd`, `code-review`, `hf-cli`).
- **Global MCPs (`~/.config/Code/User/mcp.json`, `~/.copilot/mcp-config.json`)**: keep empty. VS Code's built-in browser handles Playwright/screenshots natively.
- **Project-local (`.vscode/mcp.json`, `.agents/skills/verify-*/SKILL.md`)**: scope domain MCPs (MATLAB, Dart, Supabase, Linear, Figma) and verification skills strictly to the repos that need them.

## Usage

Bootstrap a new or existing project:

```bash
/home/yhc/Projects/blueprint/bin/init-agentic <target-dir> --stack <minimal|web|systems|flutter|python|matlab>
```

Options:
- `--stack <name>` — choose a `scripts/tiers.conf` + `.vscode/mcp.json` preset (default: `minimal`).
- `--name <project-name>` — project display name for doc headers (default: target directory basename).
- `--install-hooks` — run `git config core.hooksPath .githooks` inside the target repo (if it is a git repo).
- `--force` — overwrite existing template files (by default existing files are preserved).

Optional PATH symlink so you can run `init-agentic` anywhere:

```bash
ln -sfn /home/yhc/Projects/blueprint/bin/init-agentic ~/.local/bin/init-agentic
```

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
| `.agents/skills/verify-app/SKILL.md` | Starter template for a project-local verification skill |

## Self-Test

```bash
./tests/test-blueprint.sh
```
