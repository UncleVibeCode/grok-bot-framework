#!/usr/bin/env bash
# run-keeper.sh — run one headless Grok Build Keeper session and check the result.
#
# Started by cron or a systemd timer. Edit the paths below.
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

# dontAsk silently denies anything without an explicit allow rule.
# Allow only what Keeper needs, and keep write access to Grok Build's own
# state folder so long runs can compact. Deny rules always win over allow rules.
# Adjust these rules to your repositories, and test with one run by hand.
"$GROK_BIN" -p "$prompt" \
  --cwd "$WORK_DIR" \
  --output-format json \
  --permission-mode dontAsk \
  --max-turns "$MAX_TURNS" \
  --no-auto-update \
  --allow 'Read' \
  --allow 'Grep' \
  --allow 'Bash(git status*)' \
  --allow 'Bash(git log*)' \
  --allow 'Bash(git diff*)' \
  --allow 'Bash(git fetch*)' \
  --allow 'Bash(scripts/scan-personal-info.sh*)' \
  --deny 'Bash(git push --force*)' \
  --deny 'Bash(git push -f*)' \
  --deny 'Bash(git reset --hard*)' \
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

echo "Keeper run finished. Result: $out"
