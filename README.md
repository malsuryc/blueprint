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
- `--stack <name>` — choose a `scripts/tiers.conf` + `.vscode/mcp.json` + `.vscode/tasks.json` preset under `templates/stacks/` (default: `minimal`).
- `--name <project-name>` — project display name for doc headers (default: target directory basename).
- `--install-hooks` — run `git config core.hooksPath .githooks` inside the target repo (if it is a git repo).
- `--upgrade-engine` — update **only** the 4 engine files (`scripts/verify-tier.sh`, `scripts/agent-guardrail.py`, `.github/hooks/guardrails.json`, `.githooks/pre-push`) in an existing repo without touching project docs (`AGENTS.md`, `CONTEXT.md`, `DIRECTION.md`, `tiers.conf`, `.vscode/*`).
- `--force` — overwrite existing template files (by default existing files are preserved).

Optional PATH symlinks so you can run `init-agentic`, `audit-agentic`, and `wt-agent` anywhere:

```bash
ln -sfn /home/yhc/Projects/blueprint/bin/init-agentic ~/.local/bin/init-agentic
ln -sfn /home/yhc/Projects/blueprint/bin/audit-agentic ~/.local/bin/audit-agentic
ln -sfn /home/yhc/Projects/blueprint/bin/wt-agent ~/.local/bin/wt-agent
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

## Parallel Worktree Orchestration (`wt-agent` + `tmux`)

Run multiple isolated Copilot CLI agents on the same repository using `git worktree` + `tmux` (one session `wt-<repo>`, one window per slice, Btrfs CoW reflink cloning for `node_modules`):

```bash
wt-agent spawn fix-parser "Fix edge case in parser" --no-attach
wt-agent spawn add-tests  "Add boundary tests for PDA" --no-attach
wt-agent attach                 # Shift+Left/Right switches agents; Alt+Arrows switches panes
wt-agent status                 # Overview of branches, commits ahead, dirty files, tmux state
wt-agent review fix-parser --ai # Runs verify-tier.sh + diff stat + fresh-context blocker review
wt-agent land fix-parser        # Verifies, merges into base, and cleans up worktree + window
wt-agent bench-report           # Emits Markdown timing table for benchmarking
```

See [BENCHMARK.md](BENCHMARK.md) for the VS Code Chat vs. `tmux` + `wt-agent` benchmark protocol and scorecard.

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
