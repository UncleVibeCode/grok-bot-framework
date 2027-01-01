#!/usr/bin/env bash
# run-keeper.sh — run one headless Grok Build Keeper session and check the result.
#
# Started by cron or a systemd timer. Edit the paths below.
# Keep LOG_DIR and LOCK_FILE outside the repositories, or gitignore them,
# so the run's own logs do not make the close check fail.
# Uses -p with the prompt read from a file. Do not also pass --prompt-file:
# Grok Build 2.0 rejects -p combined with --prompt-file.

set -uo pipefail

KEEPER_DIR="${KEEPER_DIR:-$HOME/keeper}"          # folder holding KEEPER.md and keeper-prompt.md
WORK_DIR="${WORK_DIR:-$HOME/keeper}"            # directory the session runs in
LOG_DIR="${LOG_DIR:-$KEEPER_DIR/logs}"
LOCK_FILE="${LOCK_FILE:-$KEEPER_DIR/.keeper.lock}"
MAX_TURNS="${MAX_TURNS:-60}"
GROK_BIN="${GROK_BIN:-grok}"

mkdir -p "$LOG_DIR"
stamp="$(date +%Y%m%d-%H%M%S)"
out="$LOG_DIR/keeper-$stamp.json"
err="$LOG_DIR/keeper-$stamp.err"

# Only one Keeper run at a time.
exec 9>"$LOCK_FILE"
if command -v flock >/dev/null 2>&1; then
  flock -n 9 || { echo "Keeper is already running; skipping." >&2; exit 0; }
fi

prompt="$(cat "$KEEPER_DIR/keeper-prompt.md")"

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
# approval cancels the run. On the test machine, a session tried a farm MCP tool.
# Web fetches and searches are denied too: a fetch that needs approval
# cancels the run. Keeper checks releases with git tags on the local copy's origin.
# Keep write access to Grok Build's own state folder so long runs can compact.
# Adjust these rules to your repositories, and test with one run by hand.
"$GROK_BIN" -p "$prompt" \
  --cwd "$WORK_DIR" \
  --output-format json \
  --permission-mode dontAsk \
  --max-turns "$MAX_TURNS" \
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
  is_error="$(jq -r 'if has("is_error") then .is_error else "missing" end' "$out" 2>/dev/null || echo unreadable)"
fi

if [ "$code" -ne 0 ] || [ "$is_error" = "true" ] || [ "$is_error" = "missing" ] || [ "$is_error" = "unreadable" ] || [ "$is_error" = "unknown" ]; then
  echo "Keeper run failed or could not be confirmed (exit $code, is_error $is_error). See $out and $err" >&2
  exit 1
fi

# Verify the close gate in the working directory and any other repositories
# Keeper maintains. Set CHECK_REPOS to a colon-separated list to include more.
# Never auto-commit leftovers here: they may contain secrets or another session's work.
check_left=0
IFS=: read -r -a repos <<< "$WORK_DIR${CHECK_REPOS:+:$CHECK_REPOS}"
for repo in "${repos[@]}"; do
  if git -C "$repo" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    if ! status="$(git -C "$repo" status --porcelain 2>>"$err")"; then
      echo "Keeper close check failed: could not read git status in $repo" >&2
      check_left=1
    elif [ -n "$status" ]; then
      echo "Keeper close check failed: uncommitted work remains in $repo. Not safe to close." >&2
      printf '%s\n' "$status" >&2
      check_left=1
    fi
    top="$(git -C "$repo" rev-parse --show-toplevel)"
    if ! git -C "$top" ls-files --error-unmatch HANDOFF.md >/dev/null 2>&1; then
      echo "Keeper close check failed: no committed HANDOFF.md in $top" >&2
      check_left=1
    fi
  elif [ "$repo" != "$WORK_DIR" ]; then
    echo "Keeper close check failed: $repo is not a git repository" >&2
    check_left=1
  else
    echo "Note: $WORK_DIR is not a git repository; set WORK_DIR or CHECK_REPOS to check the Keeper's repositories." >&2
  fi
done
if [ "$check_left" -ne 0 ]; then
  exit 1
fi

echo "Keeper run finished. Result: $out"
