# Direction 2 Benchmark Protocol — VS Code Chat vs. `tmux` + `wt-agent`

> **Status: Deprecated / Abandoned.** `wt-agent` has been retired in favor of VS Code Agents' native Worktree support. This document is kept for historical reference only.

Measure whether parallel worktrees + Copilot CLI actually beat your lean VS Code Copilot Chat setup on real work.

## Setup (One Batch = 3 Independent Real Tasks)

Pick one active repository (e.g. `mocr` or `HPC/diagrams`) with `scripts/verify-tier.sh` configured, and prepare **3 independent, small-to-medium slices** that do not touch the same files:
1. **Core / logic slice** (e.g., parser, kernel, or state-machine fix)
2. **Test / tooling slice** (e.g., fixture, edge-case tests, or CLI flag)
3. **UI / CSS slice** (e.g., layout tweak or component improvement)

### Run A — Baseline (Lean VS Code Copilot Chat)
Execute 3 comparable tasks sequentially in VS Code Chat. Record total wall-clock time, permission/clarification interruptions, and whether Tier checks passed on the first try.

### Run B — Parallel Worktrees (`tmux` + `wt-agent` + Copilot CLI)
From the repository root:

```bash
wt-agent spawn task-core  "<prompt 1>" --no-attach
wt-agent spawn task-tests "<prompt 2>" --no-attach
wt-agent spawn task-ui    "<prompt 3>" --no-attach
wt-agent attach
```

- Switch windows with `Shift+Left` / `Shift+Right` (active windows highlight in amber in the top bar).
- Move between agent pane (left) and verification shell pane (right) with `Alt+Left` / `Alt+Right`.
- Optional phone check-in: SSH over Tailscale and run `tmux attach -t wt-<repo>`.
- Check all worktrees at once: `wt-agent status`.
- Verify & review each slice before merging:
  ```bash
  wt-agent review task-core        # runs verify-tier.sh + diff stat
  wt-agent review task-core --ai   # adds fresh-context blocker-only review
  wt-agent land task-core --merge  # verifies, merges into base, cleans up
  ```
- Export auto-recorded run timings:
  ```bash
  wt-agent bench-report
  ```

## Scorecard

| Metric | Run A: VS Code Chat (Serial) | Run B: `tmux` + `wt-agent` (Parallel) | Notes |
| --- | ---: | ---: | --- |
| Total wall-clock time (3 verified commits) | | | |
| Human interruptions / permission approvals | | | If high in Run B, test `--sandbox` next |
| Merge conflicts / rework loops | | | |
| First-pass `verify-tier.sh` pass rate | / 3 | / 3 | |
| UI iteration comfort (1–5) | | | |

## Decision Rule After 1–2 Batches

- If **Run B wins on wall-clock & low rework** for core/test tasks while **Run A feels faster for visual UI**, adopt the hybrid split: VS Code Chat for live UI vibecoding, `wt-agent` for parallel backend/systems/test batches.
- If **permission approvals** are the main bottleneck in Run B, re-run with `wt-agent spawn ... --sandbox` (uses Copilot CLI's built-in Linux `bwrap` sandbox).
- If **`tmux` diff review / phone check-in** feels clunky compared to a web UI, test **T3 Code** driving the same official Copilot CLI via `--acp` as Run C.
