#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "${TMP}"' EXIT

echo "1. Testing init-agentic across all stacks..."
for stack in minimal web systems flutter python matlab; do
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
  python3 -m json.tool "${dir}/.github/hooks/guardrails.json" >/dev/null
  grep -q "Demo ${stack}" "${dir}/AGENTS.md"
  test "$(git -C "${dir}" config core.hooksPath)" = ".githooks"
  "${dir}/scripts/verify-tier.sh" --list >/dev/null
done
echo "   OK: all 6 stacks scaffold cleanly with valid JSON and git hooks."

echo "2. Testing verify-tier.sh path routing..."
web_dir="${TMP}/proj-web"
out_docs="$("${web_dir}/scripts/verify-tier.sh" --dry-run --files "README.md,AGENTS.md")"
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

echo "ALL BLUEPRINT TESTS PASSED."
