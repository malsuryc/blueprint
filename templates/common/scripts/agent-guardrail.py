#!/usr/bin/env python3
"""Fail-closed GitHub Copilot preToolUse guardrail for shell commands.

Reads hook JSON from stdin (supports both camelCase CLI and snake_case VS Code
payloads) and writes a single JSON decision object to stdout:
  - {"permissionDecision": "deny", "permissionDecisionReason": "..."} to block
  - {} to allow default permission flow

Optional repo-local rules can be added in `.github/hooks/extra-deny.txt`
as `<regex><TAB><reason>` lines (`#` comments and blank lines ignored).
"""

from __future__ import annotations

import json
import pathlib
import re
import sys
from typing import Any

# Prefix matching start of a shell command segment (after start, newline, ;, &&, ||, |, or env vars).
CMD_START = r"(?:^|[;\n|&]\s*)(?:(?:[A-Za-z_][A-Za-z0-9_]*=\S+\s+)*)"

DEFAULT_RULES: list[tuple[re.Pattern[str], str]] = [
    (
        re.compile(
            CMD_START
            + r"git\s+(?:-[A-Za-z]\s+\S+\s+)*push\b(?![^\n;|&]*--force-with-lease)[^\n;|&]*(?:\s-f\b|\s--force\b)"
        ),
        "Force push without --force-with-lease is blocked. Use --force-with-lease on a feature branch.",
    ),
    (
        re.compile(
            CMD_START
            + r"git\s+(?:-[A-Za-z]\s+\S+\s+)*push\b[^\n;|&]*\s(?:origin\s+)?(?:HEAD:)?(?:main|master)\b"
        ),
        "Direct push to main/master is blocked by repo guardrail. Push to a feature branch, or set ALLOW_MAIN_PUSH=1 explicitly if intentional.",
    ),
    (
        re.compile(
            CMD_START
            + r"rm\s+[^\n;|&]*-(?:[A-Za-z]*r[A-Za-z]*f|[A-Za-z]*f[A-Za-z]*r)[^\n;|&]*\s(?:/(?:\s|$|\*)|~(?:/?(?:\s|$))|\$HOME(?:/?(?:\s|$))|\$\{HOME\}(?:/?(?:\s|$)))"
        ),
        "Destructive recursive rm targeting root or HOME is blocked.",
    ),
    (
        re.compile(CMD_START + r"git\s+(?:-[A-Za-z]\s+\S+\s+)*reset\s+--hard\b"),
        "git reset --hard is blocked by guardrail to avoid wiping uncommitted work. Ask the user or stash first.",
    ),
    (
        re.compile(CMD_START + r"git\s+(?:-[A-Za-z]\s+\S+\s+)*clean\s+[^\n;|&]*-[A-Za-z]*f[A-Za-z]*d"),
        "git clean -fd/-fdx is blocked by guardrail to avoid deleting untracked files.",
    ),
    (
        re.compile(
            CMD_START
            + r"supabase\s+db\s+push\b(?![^\n;|&]*--local\b)"
        ),
        "Non-local `supabase db push` is blocked by guardrail. Target --local or let a human run hosted migrations.",
    ),
]


def load_extra_rules(cwd: str) -> list[tuple[re.Pattern[str], str]]:
    extra_path = pathlib.Path(cwd) / ".github" / "hooks" / "extra-deny.txt"
    if not extra_path.is_file():
        return []
    rules: list[tuple[re.Pattern[str], str]] = []
    for raw in extra_path.read_text(encoding="utf-8").splitlines():
        line = raw.strip()
        if not line or line.startswith("#"):
            continue
        if "\t" in line:
            pattern, reason = line.split("\t", 1)
        else:
            pattern, reason = line, "Blocked by repository guardrail rule."
        rules.append((re.compile(pattern), reason.strip()))
    return rules


def extract_command(payload: dict[str, Any]) -> str:
    tool_name = str(payload.get("toolName") or payload.get("tool_name") or "").lower()
    if tool_name and tool_name not in {"bash", "powershell", "run_in_terminal", "shell"}:
        return ""
    args = payload.get("toolArgs")
    if args is None:
        args = payload.get("tool_input")
    if isinstance(args, str):
        try:
            args = json.loads(args)
        except json.JSONDecodeError:
            return args
    if isinstance(args, dict):
        return str(args.get("command") or args.get("cmd") or "")
    return ""


def evaluate(payload: dict[str, Any]) -> dict[str, str]:
    cmd = extract_command(payload)
    if not cmd:
        return {}

    cwd = str(payload.get("cwd") or ".")
    rules = DEFAULT_RULES + load_extra_rules(cwd)

    for pattern, reason in rules:
        if pattern.search(cmd):
            # Allow explicit user-approved override for main push only
            if "ALLOW_MAIN_PUSH=1" in cmd and "Direct push to main/master" in reason:
                continue
            return {
                "permissionDecision": "deny",
                "permissionDecisionReason": reason,
            }
    return {}


def main() -> int:
    raw = sys.stdin.read().strip()
    if not raw:
        print("{}")
        return 0
    try:
        payload = json.loads(raw)
    except json.JSONDecodeError as exc:
        print(
            json.dumps(
                {
                    "permissionDecision": "deny",
                    "permissionDecisionReason": f"Guardrail failed to parse hook payload: {exc}",
                }
            )
        )
        return 0

    if not isinstance(payload, dict):
        print("{}")
        return 0

    decision = evaluate(payload)
    print(json.dumps(decision))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
