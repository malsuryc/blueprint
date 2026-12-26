#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "${TMP}"' EXIT

echo "1. Testing init-agentic across all discovered stacks..."
stack_count=0
for stack_path in "${ROOT}/templates/stacks"/*; do
  [ -d "${stack_path}" ] || continue
  stack="$(basename "${stack_path}")"
  stack_count=$((stack_count + 1))
  dir="${TMP}/proj-${stack}"
  git init -q "${dir}"
  "${ROOT}/bin/init-agentic" "${dir}" --stack "${stack}" --name "Demo ${stack}" --install-hooks >/dev/null
  test -f "${dir}/AGENTS.md"
  test -f "${dir}/CONTEXT.md"
  test -f "${dir}/DIRECTION.md"
  test -x "${dir}/scripts/verify-tier.sh"
  test -x "${dir}/scripts/agent-guardrail.py"
  test -x "${dir}/.githooks/pre-push"
  python3 -m json.tool "${dir}/.vscode/mcp.json" >/dev/null
  python3 -m json.tool "${dir}/.vscode/tasks.json" >/dev/null
  python3 -m json.tool "${dir}/.github/hooks/guardrails.json" >/dev/null
  python3 - "${dir}/.vscode/tasks.json" <<'PY'
import json, sys
data = json.loads(open(sys.argv[1], encoding="utf-8").read())
tasks = data.get("tasks", [])
assert tasks and any(t.get("inAgents") is True for t in tasks), "Expected at least one inAgents: true task"
PY
  grep -q "Demo ${stack}" "${dir}/AGENTS.md"
  test "$(git -C "${dir}" config core.hooksPath)" = ".githooks"
  "${dir}/scripts/verify-tier.sh" --list >/dev/null
done
test "${stack_count}" -ge 6
echo "   OK: all ${stack_count} discovered stacks scaffold cleanly with valid JSON, Agents tasks, and git hooks."

echo "1b. Testing init-agentic --upgrade-engine preserves project docs..."
upg_dir="${TMP}/proj-web"
echo "# CUSTOM PROJECT RULE" >> "${upg_dir}/AGENTS.md"
echo "# CUSTOM TIER COMMENT" >> "${upg_dir}/scripts/tiers.conf"
echo "# stale engine" > "${upg_dir}/scripts/verify-tier.sh"
"${ROOT}/bin/init-agentic" "${upg_dir}" --upgrade-engine >/dev/null
grep -q "CUSTOM PROJECT RULE" "${upg_dir}/AGENTS.md"
grep -q "CUSTOM TIER COMMENT" "${upg_dir}/scripts/tiers.conf"
grep -q "Path-aware Verification Tier Router" "${upg_dir}/scripts/verify-tier.sh"
test -x "${upg_dir}/scripts/verify-tier.sh"
echo "   OK: --upgrade-engine refreshed engine files while preserving AGENTS.md and tiers.conf."

echo "2. Testing verify-tier.sh path routing..."
web_dir="${TMP}/proj-web"
out_docs="$("${web_dir}/scripts/verify-tier.sh" --dry-run --files "README.md,AGENTS.md,NEXT.md,rough.md,SLICES.md,prototype/preview.html")"
echo "${out_docs}" | grep -q "Docs/meta-only change"

out_core="$("${web_dir}/scripts/verify-tier.sh" --dry-run --files "src/core/parser.ts")"
echo "${out_core}" | grep -q "Tier 1"
if echo "${out_core}" | grep -q "Tier 2"; then
  echo "FAIL: Tier 2 should not trigger for src/core/parser.ts" >&2
  exit 1
fi

out_ui="$("${web_dir}/scripts/verify-tier.sh" --dry-run --files "src/ui/panel.css")"
echo "${out_ui}" | grep -q "Tier 1"
echo "${out_ui}" | grep -q "Tier 2"
echo "   OK: path-aware tier routing verified."

echo "3. Testing agent-guardrail.py deny & allow decisions..."
python3 - "${web_dir}/scripts/agent-guardrail.py" "${web_dir}" <<'PY'
import json, subprocess, sys

script, cwd = sys.argv[1], sys.argv[2]

def run(payload):
    res = subprocess.run(
        ["python3", script],
        input=json.dumps(payload),
        text=True,
        capture_output=True,
        check=True,
    )
    return json.loads(res.stdout)

# Denied commands
for cmd in [
    "git push origin main",
    "git push --force origin feat/x",
    "rm -rf /",
    "rm -rf ~",
    "git reset --hard HEAD~1",
    "git clean -fdx",
    "supabase db push --linked",
]:
    dec = run({"toolName": "bash", "toolArgs": {"command": cmd}, "cwd": cwd})
    assert dec.get("permissionDecision") == "deny", f"Expected deny for {cmd!r}, got {dec}"

# VS Code snake_case payload format
dec_vscode = run({"tool_name": "Bash", "tool_input": {"command": "git push origin master"}, "cwd": cwd})
assert dec_vscode.get("permissionDecision") == "deny", f"Expected deny for snake_case payload, got {dec_vscode}"

# Allowed commands (no false positives)
for cmd in [
    "git push origin feat/my-slice",
    "git push --force-with-lease origin feat/my-slice",
    "ALLOW_MAIN_PUSH=1 git push origin main",
    "supabase db push --local",
    "git commit -m 'docs: block git push --force and git reset --hard'",
    "echo 'rm -rf /'",
    "npm test && npx tsc --noEmit",
]:
    dec = run({"toolName": "bash", "toolArgs": {"command": cmd}, "cwd": cwd})
    assert dec == {}, f"Expected allow for {cmd!r}, got {dec}"

print("   OK: guardrail deny/allow cases verified.")
PY

echo "4. Testing audit-agentic CLI..."
"${ROOT}/bin/audit-agentic" --days 7 >/dev/null
echo "   OK: audit-agentic runs cleanly."

echo "5. Testing shape/kickoff/adhoc/handoff skills and AGENTS.md line budget..."
test -f "${ROOT}/skills/shape/SKILL.md"
grep -q "^name: shape$" "${ROOT}/skills/shape/SKILL.md"
grep -q "rough.md" "${ROOT}/skills/shape/SKILL.md"
grep -q "Open Questions for Kickoff" "${ROOT}/skills/shape/SKILL.md"
test -f "${ROOT}/skills/kickoff/SKILL.md"
grep -q "^name: kickoff$" "${ROOT}/skills/kickoff/SKILL.md"
grep -q "prototype/preview.html" "${ROOT}/skills/kickoff/SKILL.md"
grep -q "SLICES.md" "${ROOT}/skills/kickoff/SKILL.md"
test -f "${ROOT}/skills/adhoc/SKILL.md"
grep -q "^name: adhoc$" "${ROOT}/skills/adhoc/SKILL.md"
grep -q "Active Milestone" "${ROOT}/skills/adhoc/SKILL.md"
grep -q "Done when" "${ROOT}/skills/adhoc/SKILL.md"
grep -q "NEXT.md" "${ROOT}/skills/adhoc/SKILL.md"
test -f "${ROOT}/skills/handoff/SKILL.md"
grep -q "^name: handoff$" "${ROOT}/skills/handoff/SKILL.md"
grep -q "Active Milestone" "${ROOT}/skills/handoff/SKILL.md"
grep -q "Milestone Complete" "${ROOT}/skills/handoff/SKILL.md"
grep -q "NEXT.md" "${ROOT}/skills/handoff/SKILL.md"
grep -q "40" "${ROOT}/skills/handoff/SKILL.md"
grep -q "NEXT.md" "${ROOT}/templates/common/AGENTS.md"
grep -q "adhoc" "${ROOT}/templates/common/AGENTS.md"
grep -q "handoff" "${ROOT}/templates/common/AGENTS.md"
agents_lines="$(wc -l < "${ROOT}/templates/common/AGENTS.md")"
test "${agents_lines}" -lt 50
echo "   OK: shape, kickoff, adhoc & handoff skills valid and AGENTS.md is ${agents_lines} lines (< 50)."

echo "ALL BLUEPRINT TESTS PASSED."
