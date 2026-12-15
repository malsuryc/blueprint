#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp -d)"
SOCK="wt-test-$$"

cleanup() {
  tmux -L "${SOCK}" kill-server 2>/dev/null || true
  rm -rf "${TMP}"
}
trap cleanup EXIT

export WT_TMUX_SOCKET="${SOCK}"

REPO="${TMP}/demo-repo"
mkdir -p "${REPO}/src" "${REPO}/node_modules/fake-pkg"
echo "v1" > "${REPO}/node_modules/fake-pkg/marker.txt"
echo "export const x = 1;" > "${REPO}/src/app.ts"

git init -q -b main "${REPO}"
git -C "${REPO}" config user.email "test@example.com"
git -C "${REPO}" config user.name "Test User"
echo "node_modules/" > "${REPO}/.gitignore"

"${ROOT}/bin/init-agentic" "${REPO}" --stack minimal --name "Demo Repo" >/dev/null
cat <<'EOF' > "${REPO}/scripts/tiers.conf"
1|App unit check|src/**|test -f src/app.ts
EOF

git -C "${REPO}" add -A
git -C "${REPO}" commit -q -m "init"

cd "${REPO}"

echo "1. Testing parallel wt-agent spawn + Btrfs CoW node_modules isolation..."
"${ROOT}/bin/wt-agent" spawn slice-a "Implement feature A" --no-attach --cmd "echo running-a; sleep 30" >/dev/null
"${ROOT}/bin/wt-agent" spawn slice-b "Implement feature B" --no-attach --cmd "echo running-b; sleep 30" >/dev/null

WT_A="${TMP}/demo-repo.worktrees/slice-a"
WT_B="${TMP}/demo-repo.worktrees/slice-b"
test -d "${WT_A}"
test -d "${WT_B}"
test -f "${WT_A}/node_modules/fake-pkg/marker.txt"

# Mutate node_modules inside worktree A and ensure main repo is untouched.
echo "mutated-in-a" > "${WT_A}/node_modules/fake-pkg/marker.txt"
test "$(cat "${REPO}/node_modules/fake-pkg/marker.txt")" = "v1"
echo "   OK: worktrees created in parallel with isolated node_modules."

echo "2. Testing wt-agent status..."
status_out="$("${ROOT}/bin/wt-agent" status)"
echo "${status_out}" | grep -q "slice-a"
echo "${status_out}" | grep -q "slice-b"
echo "${status_out}" | grep -q "agent/slice-a"
echo "   OK: status reports active worktrees and tmux windows."

echo "3. Testing dirty worktree clean protection..."
echo "uncommitted" > "${WT_B}/src/dirty.ts"
if "${ROOT}/bin/wt-agent" clean slice-b 2>/dev/null; then
  echo "FAIL: clean should refuse dirty worktree without --force" >&2
  exit 1
fi
"${ROOT}/bin/wt-agent" clean slice-b --delete-branch --force >/dev/null
test ! -d "${WT_B}"
echo "   OK: dirty clean guard + --force verified."

echo "4. Testing wt-agent verify, review, land --merge, and bench-report..."
echo "export const a = 42;" > "${WT_A}/src/a.ts"
git -C "${WT_A}" add src/a.ts
git -C "${WT_A}" commit -q -m "feat: add a"

verify_out="$("${ROOT}/bin/wt-agent" verify slice-a)"
echo "${verify_out}" | grep -q "Tier 1"
review_out="$("${ROOT}/bin/wt-agent" review slice-a)"
echo "${review_out}" | grep -q "src/a.ts"
"${ROOT}/bin/wt-agent" land slice-a --merge >/dev/null

test -f "${REPO}/src/a.ts"
test ! -d "${WT_A}"
if git -C "${REPO}" show-ref --verify --quiet "refs/heads/agent/slice-a"; then
  echo "FAIL: agent/slice-a branch should have been deleted after merge" >&2
  exit 1
fi

bench_out="$("${ROOT}/bin/wt-agent" bench-report)"
echo "${bench_out}" | grep -q "| slice-a |"
echo "${bench_out}" | grep -q "| merge |"
echo "   OK: verify, review, land --merge, cleanup, and bench-report verified."

echo "ALL WT-AGENT TESTS PASSED."
