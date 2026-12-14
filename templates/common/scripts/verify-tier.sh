#!/usr/bin/env bash
set -euo pipefail

# Path-aware Verification Tier Router.
# Reads declarative rules from scripts/tiers.conf:
#   TIER_ID|LABEL|GLOB_CSV|COMMAND

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
CONF_FILE="${SCRIPT_DIR}/tiers.conf"

DRY_RUN=0
RUN_ALL=0
LIST_ONLY=0
BASE_REF=""
EXPLICIT_TIER=""
EXPLICIT_FILES=""

usage() {
  cat <<'EOF'
Usage: scripts/verify-tier.sh [options]

Options:
  --dry-run            Show changed files and matched tiers without executing commands
  --base <ref>         Diff against git ref (e.g. origin/main, HEAD~1) + working tree
  --files <a,b,...>    Route an explicit comma-separated list of repo-relative file paths
  --tier <id>          Execute one specific tier ID directly (e.g. --tier 2)
  --all                Execute every tier defined in scripts/tiers.conf
  --list               List configured tiers and exit
  -h, --help           Show this help
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run) DRY_RUN=1; shift ;;
    --all) RUN_ALL=1; shift ;;
    --list) LIST_ONLY=1; shift ;;
    --base) BASE_REF="${2:-}"; shift 2 ;;
    --tier) EXPLICIT_TIER="${2:-}"; shift 2 ;;
    --files) EXPLICIT_FILES="${2:-}"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
done

if [[ ! -f "${CONF_FILE}" ]]; then
  echo "[verify-tier] Missing config file: ${CONF_FILE}" >&2
  exit 1
fi

cd "${REPO_ROOT}"

# Resolve matched tiers using Python stdlib for accurate ** glob matching.
PLAN_JSON="$(
  python3 - "${CONF_FILE}" "${RUN_ALL}" "${LIST_ONLY}" "${BASE_REF}" "${EXPLICIT_TIER}" "${EXPLICIT_FILES}" <<'PY'
import fnmatch
import json
import pathlib
import subprocess
import sys

conf_path, run_all, list_only, base_ref, explicit_tier, explicit_files = sys.argv[1:7]
run_all = run_all == "1"
list_only = list_only == "1"

tiers = []
for raw in pathlib.Path(conf_path).read_text(encoding="utf-8").splitlines():
    line = raw.strip()
    if not line or line.startswith("#"):
        continue
    parts = [p.strip() for p in line.split("|", 3)]
    if len(parts) != 4:
        print(f"Malformed tiers.conf line: {raw}", file=sys.stderr)
        sys.exit(2)
    tid, label, globs_csv, cmd = parts
    globs = [g.strip() for g in globs_csv.split(",") if g.strip()]
    tiers.append({"id": tid, "label": label, "globs": globs, "cmd": cmd})

if list_only:
    print(json.dumps({"mode": "list", "files": [], "tiers": tiers}))
    sys.exit(0)

if explicit_tier:
    selected = [t for t in tiers if t["id"] == explicit_tier]
    if not selected:
        print(f"Unknown tier ID: {explicit_tier}", file=sys.stderr)
        sys.exit(2)
    print(json.dumps({"mode": "tier", "files": [], "tiers": selected}))
    sys.exit(0)

if run_all:
    print(json.dumps({"mode": "all", "files": [], "tiers": tiers}))
    sys.exit(0)

def git_lines(args):
    res = subprocess.run(["git"] + args, capture_output=True, text=True)
    if res.returncode != 0:
        return []
    return [ln.strip() for ln in res.stdout.splitlines() if ln.strip()]

if explicit_files:
    changed = [f.strip() for f in explicit_files.split(",") if f.strip()]
else:
    seen = set()
    changed = []
    cmds = []
    if base_ref:
        cmds.append(["diff", "--name-only", f"{base_ref}...HEAD"])
        cmds.append(["diff", "--name-only", base_ref])
    else:
        has_head = subprocess.run(["git", "rev-parse", "--verify", "HEAD"], capture_output=True).returncode == 0
        if has_head:
            cmds.append(["diff", "--name-only", "HEAD"])
        else:
            cmds.append(["diff", "--name-only", "--cached"])
    cmds.append(["ls-files", "--others", "--exclude-standard"])
    for c in cmds:
        for f in git_lines(c):
            if f not in seen:
                seen.add(f)
                changed.append(f)

def matches_glob(path_str: str, pattern: str) -> bool:
    p = pathlib.PurePosixPath(path_str)
    # Match with PurePosixPath.match as well as expanded ** forms for 0-dir matches.
    if fnmatch.fnmatch(path_str, pattern):
        return True
    if "**/" in pattern:
        collapsed = pattern.replace("**/", "")
        if fnmatch.fnmatch(path_str, collapsed):
            return True
    if pattern.endswith("/**"):
        prefix = pattern[:-3].rstrip("/")
        if path_str == prefix or path_str.startswith(prefix + "/"):
            return True
    try:
        return p.match(pattern)
    except Exception:
        return False

selected = []
for t in tiers:
    hits = [f for f in changed if any(matches_glob(f, g) for g in t["globs"])]
    if hits:
        entry = dict(t)
        entry["matched_files"] = hits
        selected.append(entry)

print(json.dumps({"mode": "auto", "files": changed, "tiers": selected}))
PY
)"

if [[ "${LIST_ONLY}" == "1" ]]; then
  python3 - "${PLAN_JSON}" <<'PY'
import json, sys
plan = json.loads(sys.argv[1])
for t in plan["tiers"]:
    print(f"Tier {t['id']} — {t['label']}")
    print(f"  globs: {', '.join(t['globs'])}")
    print(f"  cmd:   {t['cmd']}")
PY
  exit 0
fi

TIER_COUNT="$(python3 -c 'import json, sys; print(len(json.loads(sys.argv[1])["tiers"]))' "${PLAN_JSON}")"
FILE_COUNT="$(python3 -c 'import json, sys; print(len(json.loads(sys.argv[1])["files"]))' "${PLAN_JSON}")"

if [[ "${TIER_COUNT}" == "0" ]]; then
  if [[ "${FILE_COUNT}" == "0" ]]; then
    echo "[verify-tier] Working tree is clean — no verification tiers triggered."
  else
    echo "[verify-tier] Docs/meta-only change (${FILE_COUNT} file(s)) — no code verification tier triggered."
  fi
  exit 0
fi

python3 - "${PLAN_JSON}" "${DRY_RUN}" <<'PY'
import json, sys
plan = json.loads(sys.argv[1])
dry = sys.argv[2] == "1"
prefix = "[verify-tier DRY-RUN]" if dry else "[verify-tier]"
if plan["files"]:
    print(f"{prefix} Inspected {len(plan['files'])} changed file(s).")
for t in plan["tiers"]:
    matched = t.get("matched_files", [])
    hit_info = f" ({len(matched)} match(es): {', '.join(matched[:4])}{'...' if len(matched) > 4 else ''})" if matched else ""
    print(f"{prefix} Tier {t['id']} — {t['label']}{hit_info}")
    print(f"  -> {t['cmd']}")
PY

if [[ "${DRY_RUN}" == "1" ]]; then
  exit 0
fi

# Execute each matched tier sequentially in repo root.
while IFS=$'\t' read -r tid label cmd; do
  echo ""
  echo "=== [Tier ${tid}] ${label} ==="
  START_TS="$(date +%s)"
  bash -c "${cmd}"
  END_TS="$(date +%s)"
  echo "=== [Tier ${tid}] PASS ($((END_TS - START_TS))s) ==="
done < <(
  python3 - "${PLAN_JSON}" <<'PY'
import json, sys
for t in json.loads(sys.argv[1])["tiers"]:
    print(f"{t['id']}\t{t['label']}\t{t['cmd']}")
PY
)
