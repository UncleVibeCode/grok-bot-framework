#!/usr/bin/env bash
# run-keeper.sh — run one headless Grok Build Keeper session and check the result.
#
# Usage:
#   run-keeper.sh              one manual Keeper run
#   run-keeper.sh --self-test  short read-only check before enabling a schedule
#   run-keeper.sh --scheduled  used by cron or systemd; requires a passed self-test
#
# The scheduled Keeper is off by default. Edit the paths below.
# Keep LOG_DIR, LOCK_FILE, and STATUS_FILE outside the repositories, or gitignore them,
# so the run's own files do not make the close check fail.
# Recommended status location: ~/keeper/LAST_RUN.json, outside every repository.
# This script never commits the status file or anything else.
# Uses -p with the prompt read from a file. Do not also pass --prompt-file:
# Grok Build 2.0 rejects -p combined with --prompt-file.

set -uo pipefail

KEEPER_DIR="${KEEPER_DIR:-$HOME/keeper}"          # folder holding KEEPER.md and keeper-prompt.md
WORK_DIR="${WORK_DIR:-$HOME/keeper}"            # directory the session runs in
LOG_DIR="${LOG_DIR:-$KEEPER_DIR/logs}"
LOCK_FILE="${LOCK_FILE:-$KEEPER_DIR/.keeper.lock}"
STATUS_FILE="${STATUS_FILE:-$KEEPER_DIR/LAST_RUN.json}"  # never committed; see above
KEEPER_INTERVAL_DAYS="${KEEPER_INTERVAL_DAYS:-7}"      # weekly by default
MAX_TURNS="${MAX_TURNS:-60}"
GROK_BIN="${GROK_BIN:-grok}"

mode=normal
case "$#:${1:-}" in
  0:) ;;
  1:--self-test) mode=self-test ;;
  1:--scheduled) mode=scheduled ;;
  1:-h|1:--help)
    echo "Usage: run-keeper.sh [--self-test | --scheduled]"
    exit 0 ;;
  *)
    echo "Unknown arguments. Usage: run-keeper.sh [--self-test | --scheduled]" >&2
    exit 2 ;;
esac

absolute() {
  case "$1" in
    /*) printf '%s\n' "$1" ;;
    *) printf '%s/%s\n' "$PWD" "$1" ;;
  esac
}
STATUS_FILE="$(absolute "$STATUS_FILE")"
STATUS_DIR="$(dirname "$STATUS_FILE")"
SELF_TEST_STATUS="$STATUS_DIR/SELF_TEST.json"
SELF_TEST_REPORT="$STATUS_DIR/SELF_TEST.md"

result=failed
reason="Keeper stopped before finishing."
is_error=unknown
code=unknown
stop_reason=""
stamp="$(date +%Y%m%d-%H%M%S)"
out="$LOG_DIR/keeper-$stamp.json"
err="$LOG_DIR/keeper-$stamp.err"
if [ "$mode" = self-test ]; then
  out="$LOG_DIR/keeper-self-test-$stamp.json"
  err="$LOG_DIR/keeper-self-test-$stamp.err"
fi
safe_status=0
scratch=""

# Keep local state out of Git, even if the person put Keeper inside a repository.
protect_file() {
  local f="$1" dir top rel exclude
  dir="$(dirname "$f")"
  mkdir -p "$dir" || return 1
  dir="$(cd "$dir" && pwd -P)" || return 1
  top="$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null)" || return 0
  top="$(cd "$top" && pwd -P)" || return 1
  rel="${dir#"$top"}/$(basename "$f")"
  if git -C "$top" ls-files --error-unmatch -- "${rel#/}" >/dev/null 2>&1; then
    echo "Keeper state file is tracked by Git: $f. Keep it outside the repository or remove it from Git tracking first." >&2
    return 1
  fi
  if ! git -C "$top" check-ignore -q -- "${rel#/}" 2>/dev/null; then
    exclude="$(git -C "$top" rev-parse --git-path info/exclude)" || return 1
    case "$exclude" in /*) ;; *) exclude="$top/$exclude" ;; esac
    mkdir -p "$(dirname "$exclude")" || return 1
    printf '\n%s\n' "$rel" >> "$exclude" || return 1
    git -C "$top" check-ignore -q -- "${rel#/}" 2>/dev/null || return 1
    echo "Note: ignored $f in the repository's local Git exclude file. Add it to .gitignore or move Keeper state outside the repository." >&2
  fi
  return 0
}

write_status_to() {
  local target="$1" tmp="$1.tmp.$$" now errjson codejson clean interval
  now="$(date +%Y-%m-%dT%H:%M:%S%z)"
  # Insert a colon in the UTC offset for ISO 8601.
  now="$(printf '%s' "$now" | sed -E 's/([+-][0-9]{2})([0-9]{2})$/\1:\2/')"
  case "$is_error" in true|false) errjson="$is_error" ;; *) errjson=null ;; esac
  case "$code" in ''|*[!0-9]*) codejson=null ;; *) codejson="$code" ;; esac
  case "$KEEPER_INTERVAL_DAYS" in ''|*[!0-9]*) interval=7 ;; *) interval="$KEEPER_INTERVAL_DAYS" ;; esac
  if command -v jq >/dev/null 2>&1; then
    jq -n --arg time "$now" --arg mode "$mode" --arg result "$result" \
      --argjson is_error "$errjson" --argjson exit_code "$exit_code" \
      --argjson grok_exit_code "$codejson" --arg reason "$reason" \
      --argjson interval "$interval" \
      '{time:$time,mode:$mode,result:$result,is_error:$is_error,exit_code:$exit_code,grok_exit_code:$grok_exit_code,reason:$reason,expected_interval_days:$interval}' > "$tmp" || return 1
  elif command -v python3 >/dev/null 2>&1; then
    python3 - "$now" "$mode" "$result" "$errjson" "$exit_code" "$codejson" "$reason" "$interval" > "$tmp" <<'PY' || return 1
import json, sys
t, m, r, e, x, g, reason, i = sys.argv[1:]
json.dump(dict(time=t, mode=m, result=r, is_error=json.loads(e), exit_code=int(x),
               grok_exit_code=json.loads(g), reason=reason, expected_interval_days=int(i)), sys.stdout, indent=2)
print()
PY
  else
    clean="Keeper state recorded without details because jq and python3 are unavailable. See the Keeper logs."
    printf '{"time":"%s","mode":"%s","result":"%s","is_error":%s,"exit_code":%s,"grok_exit_code":%s,"reason":"%s","expected_interval_days":%s}\n' \
      "$now" "$mode" "$result" "$errjson" "$exit_code" "$codejson" "$clean" "$interval" > "$tmp" || return 1
  fi
  mv -f "$tmp" "$target"
}

finish() {
  local rc=$? written=0
  trap - EXIT INT TERM HUP
  if [ "$rc" -eq 0 ] && [ "$result" != ok ]; then
    rc=1
  fi
  if [ "$rc" -ne 0 ] && [ "$result" = ok ]; then
    result=failed
    reason="Keeper wrapper exited with an error."
  fi
  exit_code="$rc"
  if [ "$safe_status" -eq 1 ]; then
    write_status_to "$STATUS_FILE" || written=1
    if [ "$mode" = self-test ]; then
      write_status_to "$SELF_TEST_STATUS" || written=1
    fi
  else
    written=1
  fi
  if [ "$written" -ne 0 ]; then
    echo "Could not write the Keeper status file: $STATUS_FILE" >&2
    rc=1
  fi
  [ -z "$scratch" ] || rm -rf "$scratch"

  if [ "$mode" = self-test ]; then
    if [ "$rc" -eq 0 ]; then
      echo "Self-test passed. Permissions, exit, is_error false, and the report were confirmed. Report: $SELF_TEST_REPORT"
      echo "The timer was not changed. Enable it only if you want Keeper to run on a schedule."
    else
      echo "Self-test FAILED: $reason Do not enable the timer." >&2
      if [ -s "$SELF_TEST_REPORT" ]; then
        echo "Self-test report: $SELF_TEST_REPORT" >&2
      fi
      echo "Logs: $out and $err" >&2
    fi
  fi
  exit "$rc"
}

lock_parent="$(dirname "$LOCK_FILE")"
mkdir -p "$lock_parent" 2>/dev/null || true
if ! exec 9>"$LOCK_FILE"; then
  echo "Could not open the Keeper lock file: $LOCK_FILE" >&2
  trap finish EXIT
  if protect_file "$STATUS_FILE" && { [ "$mode" != self-test ] || { protect_file "$SELF_TEST_STATUS" && protect_file "$SELF_TEST_REPORT"; }; }; then
    safe_status=1
  fi
  reason="Could not open the Keeper lock file."
  exit 1
fi
if command -v flock >/dev/null 2>&1; then
  if ! flock -n 9; then
    echo "Keeper is already running; skipping." >&2
    # Do not overwrite the status of the other run.
    if [ "$mode" = self-test ]; then
      echo "Self-test FAILED: another Keeper run is in progress. Do not enable the timer." >&2
      exit 1
    fi
    exit 0
  fi
fi

trap finish EXIT
trap 'result=cancelled; reason="Keeper was interrupted by a signal."; exit 130' INT
trap 'result=cancelled; reason="Keeper was stopped by a signal."; exit 143' TERM
trap 'result=cancelled; reason="Keeper was stopped because its terminal closed."; exit 129' HUP

protect_temporary_status() {
  protect_file "$STATUS_FILE" || return 1
  if [ "$mode" = self-test ]; then
    protect_file "$SELF_TEST_STATUS" || return 1
    protect_file "$SELF_TEST_REPORT" || return 1
  fi
}
if protect_temporary_status; then
  safe_status=1
else
  reason="The Keeper status location is not safe or cannot be written."
  exit 1
fi

# If the run is killed in a way the script cannot catch, leave a visible failure.
exit_code=1
reason="Keeper started but has not recorded a finished result. It may still be running, or it stopped unexpectedly."
if ! write_status_to "$STATUS_FILE"; then
  reason="Could not write the Keeper status file."
  exit 1
fi
if [ "$mode" = self-test ]; then
  if ! write_status_to "$SELF_TEST_STATUS"; then
    reason="Could not write the self-test status."
    exit 1
  fi
fi
reason="Keeper stopped before finishing."

if ! mkdir -p "$LOG_DIR"; then
  reason="Could not create the Keeper log folder."
  exit 1
fi
if [ ! -d "$WORK_DIR" ]; then
  reason="The Keeper working folder does not exist: $WORK_DIR"
  exit 1
fi
if [ ! -r "$KEEPER_DIR/keeper-prompt.md" ]; then
  reason="Could not read the Keeper prompt: $KEEPER_DIR/keeper-prompt.md"
  exit 1
fi
if ! command -v "$GROK_BIN" >/dev/null 2>&1; then
  reason="Could not find the Grok Build command."
  exit 1
fi

if [ "$mode" = scheduled ]; then
  if ! command -v jq >/dev/null 2>&1 || ! jq -e '.result == "ok" and .is_error == false and .exit_code == 0' "$SELF_TEST_STATUS" >/dev/null 2>&1; then
    reason="Scheduled Keeper did not run because there is no passed self-test in $SELF_TEST_STATUS."
    echo "$reason" >&2
    exit 1
  fi
fi

IFS=: read -r -a repos <<< "$WORK_DIR${CHECK_REPOS:+:$CHECK_REPOS}"

snapshot() {
  local repo
  for repo in "${repos[@]}"; do
    if git -C "$repo" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
      printf '== %s\n' "$repo"
      git -C "$repo" rev-parse HEAD 2>/dev/null || true
      git -C "$repo" symbolic-ref -q HEAD || true
      git -C "$repo" show-ref 2>/dev/null || true
      git -C "$repo" status --porcelain --untracked-files=all 2>/dev/null || true
    fi
  done
}

turns="$MAX_TURNS"
if [ "$mode" = self-test ]; then
  if ! command -v jq >/dev/null 2>&1; then
    reason="jq is required to verify the Grok Build result during the self-test. Install jq and try again."
    exit 1
  fi
  for repo in "${repos[@]}"; do
    if ! git -C "$repo" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
      reason="The self-test needs WORK_DIR to be a Git repository: $repo"
      exit 1
    fi
    if ! tree="$(git -C "$repo" status --porcelain 2>/dev/null)"; then
      reason="Could not check the working tree in $repo"
      exit 1
    elif [ -n "$tree" ]; then
      reason="The working tree has uncommitted work in $repo. Leave that work to its owner, and run the self-test when the repository is clean."
      exit 1
    fi
  done
  if ! expected_head="$(git -C "$WORK_DIR" rev-parse HEAD 2>/dev/null)"; then
    reason="The self-test needs a repository with at least one commit."
    exit 1
  fi

  # Put the read-check file beside the status file, outside the repositories by default.
  read_check="$STATUS_DIR/SELF_TEST_INPUT.txt"
  if ! protect_file "$read_check"; then
    reason="Could not prepare the self-test reading check."
    exit 1
  fi
  read_token="keeper-read-$(date +%s)-$$-$RANDOM"
  printf '%s\n' "$read_token" > "$read_check"
  printf '# Keeper self-test\n\nPENDING\n' > "$SELF_TEST_REPORT" || {
    reason="Could not create the self-test report."
    exit 1
  }
  before="$(snapshot)"
  turns=12
  case "$MAX_TURNS" in ''|*[!0-9]*) ;; *) [ "$MAX_TURNS" -ge "$turns" ] || turns="$MAX_TURNS" ;; esac
  prompt="KEEPER SELF-TEST. This is a short test of permissions, not a normal Keeper run or session.
Do not run the normal start or close gates, change branches, commit, push, or edit any repository.
Use simple, separate commands.

1. Use the Read tool to read $read_check.
2. Run this shell command in $WORK_DIR: git status --short
3. Run this separate shell command: git log -1 --format=%H
4. Use the Edit tool to replace PENDING in $SELF_TEST_REPORT with a short report containing:
   - the exact text read from the first file
   - the full commit hash printed by git log
   - any check that failed or was denied
5. Stop after writing that report.

If any step is denied or fails, record that failure in the report if you can. Do not use another method to get around a denial."
else
  if ! prompt="$(cat "$KEEPER_DIR/keeper-prompt.md")"; then
    reason="Could not read the Keeper prompt."
    exit 1
  fi
fi

# dontAsk denies anything that is not allowed, and in Grok Build 2.0.31 a
# command that needs approval cancels the whole headless run. Narrow Bash
# prefix rules do not survive the chained commands Keeper tends to run
# (for example "git status && echo ... && git stash list"): one segment that
# is not explicitly allowed cancels the run. Tested on 2.0.31: allowing all
# of Bash avoids that, and deny rules still win over it.
# Allowing Bash also allows pushes, merges, and branch switches, so the deny
# rules below block pushes, merges, and history rewrites. Keeper's own rules
# forbid them too. Edit rules cover HANDOFF.md, the report, and proposals.
# MCP tools are denied for the same reason: a connected app that asks for
# approval cancels the run.
# Web fetches and searches are denied too: a fetch that needs approval
# cancels the run. Keeper checks releases with git tags on the local copy's origin.
# Keep write access to Grok Build's own state folder so long runs can compact.
# Adjust these rules to your repositories, and test with --self-test.
# Normal runs and the self-test use the same permission rules.
"$GROK_BIN" -p "$prompt" \
  --cwd "$WORK_DIR" \
  --output-format json \
  --permission-mode dontAsk \
  --max-turns "$turns" \
  --no-auto-update \
  --allow 'Read' \
  --allow 'Grep' \
  --allow 'Bash' \
  --allow 'Edit' \
  --deny 'Bash(git push*)' \
  --deny 'Bash(git merge*)' \
  --deny 'Bash(git rebase*)' \
  --deny 'Bash(git reset*)' \
  --deny 'Bash(git clean*)' \
  --deny 'Bash(git checkout --*)' \
  --deny 'Bash(git checkout .*)' \
  --deny 'Bash(git restore*)' \
  --deny 'Bash(git branch -f*)' \
  --deny 'Bash(git branch -M*)' \
  --deny 'Bash(git branch -d*)' \
  --deny 'Bash(git branch -D*)' \
  --deny 'Bash(rm *)' \
  --deny 'WebFetch' \
  --deny 'WebSearch' \
  --deny 'MCPTool' \
  >"$out" 2>"$err"
code=$?

# Exit code 0 does not prove success: check is_error in the JSON result too.
is_error="unknown"
if command -v jq >/dev/null 2>&1 && [ -s "$out" ]; then
  is_error="$(jq -r 'if type=="object" and has("is_error") then .is_error else "missing" end' "$out" 2>/dev/null || echo unreadable)"
  stop_reason="$(jq -r 'if type=="object" then (.stopReason // .stop_reason // "") else "" end' "$out" 2>/dev/null || true)"
elif command -v python3 >/dev/null 2>&1 && [ -s "$out" ]; then
  is_error="$(python3 -c 'import json,sys
try:
 d=json.load(open(sys.argv[1])); v=d.get("is_error","missing")
 print(str(v).lower())
except Exception: print("unreadable")' "$out")"
  stop_reason="$(python3 -c 'import json,sys
try:
 d=json.load(open(sys.argv[1])); print(d.get("stopReason") or d.get("stop_reason") or "")
except Exception: pass' "$out")"
fi

permission_problem=""
if [ -s "$err" ]; then
  permission_problem="$(grep -m1 -E 'permission required:|Denied by permission policy' "$err" 2>/dev/null | cut -c1-240 || true)"
fi

case "$stop_reason" in
  cancelled|canceled|interrupted)
    result=cancelled
    reason="Grok Build cancelled the run."
    [ -z "$permission_problem" ] || reason="$reason $permission_problem"
    echo "Keeper run failed or could not be confirmed (exit $code, is_error $is_error). $reason See $out and $err" >&2
    exit 1 ;;
esac

if [ "$code" -ne 0 ] || [ "$is_error" != "false" ]; then
  result=failed
  reason="Keeper run failed or could not be confirmed (Grok Build exit $code, is_error $is_error)."
  [ -z "$permission_problem" ] || reason="$reason $permission_problem"
  echo "Keeper run failed or could not be confirmed (exit $code, is_error $is_error). See $out and $err" >&2
  exit 1
fi

if [ "$mode" = self-test ]; then
  after="$(snapshot)"
  if [ "$before" != "$after" ]; then
    reason="A repository changed during the self-test. Check it before enabling the timer."
    exit 1
  fi
  if [ -n "$permission_problem" ]; then
    reason="A required action did not have permission. $permission_problem"
    exit 1
  fi
  if [ ! -s "$SELF_TEST_REPORT" ] || grep -q 'PENDING' "$SELF_TEST_REPORT" 2>/dev/null; then
    reason="The self-test report was not written to $SELF_TEST_REPORT."
    exit 1
  fi
  if ! grep -Fq "$read_token" "$SELF_TEST_REPORT"; then
    reason="The self-test report does not contain the text Keeper was asked to read."
    exit 1
  fi
  if ! grep -Fq "$expected_head" "$SELF_TEST_REPORT"; then
    reason="The self-test report does not contain the current commit from git log."
    exit 1
  fi
  result=ok
  reason="Self-test passed: reading, shell commands, report writing, and a clean exit were confirmed."
  exit 0
fi

# Verify the close gate in the working directory and any other repositories
# Keeper maintains. Set CHECK_REPOS to a colon-separated list to include more.
# Never auto-commit leftovers here: they may contain secrets or another session's work.
check_left=0
for repo in "${repos[@]}"; do
  if git -C "$repo" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    if ! status="$(git -C "$repo" status --porcelain 2>>"$err")"; then
      reason="Keeper close check failed: could not read git status in $repo."
      echo "Keeper close check failed: could not read git status in $repo" >&2
      check_left=1
    elif [ -n "$status" ]; then
      reason="Keeper close check failed: uncommitted work remains in $repo. Not safe to close."
      echo "Keeper close check failed: uncommitted work remains in $repo. Not safe to close." >&2
      printf '%s\n' "$status" >&2
      check_left=1
    fi
    top="$(git -C "$repo" rev-parse --show-toplevel)"
    if ! git -C "$top" ls-files --error-unmatch HANDOFF.md >/dev/null 2>&1; then
      reason="Keeper close check failed: no committed HANDOFF.md in $top."
      echo "Keeper close check failed: no committed HANDOFF.md in $top" >&2
      check_left=1
    fi
  elif [ "$repo" != "$WORK_DIR" ]; then
    reason="Keeper close check failed: $repo is not a git repository."
    echo "Keeper close check failed: $repo is not a git repository" >&2
    check_left=1
  else
    echo "Note: $WORK_DIR is not a git repository; set WORK_DIR or CHECK_REPOS to check the Keeper's repositories." >&2
  fi
done
if [ "$check_left" -ne 0 ]; then
  result=failed
  exit 1
fi

result=ok
reason="Keeper run finished with a clean working tree."
echo "Keeper run finished. Result: $out"
exit 0
