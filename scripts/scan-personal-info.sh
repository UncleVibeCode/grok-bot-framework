#!/usr/bin/env bash
# scan-personal-info.sh — fail if personal details or secrets appear in this repository.
#
# Intended to run before every push to a public mirror, and after pulling a
# framework release into a local copy.
#
# Usage:
#   scripts/scan-personal-info.sh            # scan the working tree (tracked and untracked, not ignored)
#   scripts/scan-personal-info.sh --history  # also scan every commit reachable in this repository
#                                            # (file contents and commit messages; author metadata is not scanned)
#
# Denylist selection:
#   1. PERSONAL_INFO_DENYLIST, if set, names the private list to use.
#      A missing or unreadable configured file is an error, not a fallback.
#   2. Otherwise use scripts/personal-info-denylist.local.txt, if present.
#   3. If neither exists, warn and use scripts/personal-info-denylist.example.txt.
#   Keep your own list local and never commit it. The local file is gitignored.
#
# Copyright holder:
#   The name on the LICENSE line "Copyright (c) <year> <holder>" is allowed
#   only on that line. PERSONAL_INFO_ALLOW_HOLDER optionally overrides the
#   allowed name. Other occurrences of that name are still scanned.
#
# Checks:
#   1. Patterns in the selected denylist (case-insensitive).
#   2. Generic patterns: email addresses, private IPv4 addresses, UUIDs.
#   3. Secrets: gitleaks if installed, otherwise a regex fallback for common token formats.
#
# Exit status: 0 = clean, 1 = findings, 2 = usage or setup error.

set -uo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
example="$root/scripts/personal-info-denylist.example.txt"
history=0
case "${1:-}" in
  "") ;;
  --history) history=1 ;;
  *) echo "usage: $0 [--history]" >&2; exit 2 ;;
esac

if [ -n "${PERSONAL_INFO_DENYLIST:-}" ]; then
  denylist="$PERSONAL_INFO_DENYLIST"
  [ -f "$denylist" ] && [ -r "$denylist" ] || {
    echo "PERSONAL_INFO_DENYLIST does not name a readable file" >&2
    exit 2
  }
elif [ -f "$root/scripts/personal-info-denylist.local.txt" ]; then
  denylist="$root/scripts/personal-info-denylist.local.txt"
  [ -r "$denylist" ] || { echo "local denylist is not readable" >&2; exit 2; }
else
  denylist="$example"
  echo "WARNING: no personal denylist found; using the generic example list and generic checks only. Add your own private local list before relying on this scan." >&2
fi
[ -f "$denylist" ] && [ -r "$denylist" ] || { echo "denylist not found or unreadable" >&2; exit 2; }

cd "$root" || exit 2
findings=0

mapfile -t patterns < <(grep -v -E '^[[:space:]]*(#|$)' "$denylist")

holder="${PERSONAL_INFO_ALLOW_HOLDER:-}"
if [ -z "$holder" ] && [ -f LICENSE ]; then
  holder="$(sed -n -E 's/^Copyright \(c\) [0-9]{4}(-[0-9]{4})? (.+)$/\2/p' LICENSE | head -n 1)"
fi

mask_holder() {
  HOLDER="$holder" perl -pe '
    BEGIN { $h = $ENV{"HOLDER"}; }
    if (defined $h && length $h) {
      s/^([+-]?)(Copyright \(c\) [0-9]{4}(?:-[0-9]{4})? )\Q$h\E\r?/${1}${2}[copyright holder]/;
    }
  '
}

# Files to scan: tracked plus untracked, excluding ignored files.
# Include scanner scripts and denylist examples so unexpected personal data is caught.
mapfile -t files < <(git ls-files --cached --others --exclude-standard | grep -v -x 'scripts/personal-info-denylist.example.txt')

scan_text() { # $1 = label, stdin = text
  local label="$1" text
  text="$(cat)"
  local p
  for p in "${patterns[@]}"; do
    local hits
    hits="$(printf '%s\n' "$text" | grep -n -i -E -- "$p" || true)"
    if [ -n "$hits" ]; then
      printf '%s\n' "$hits" | sed "s|^|[$label] denylist /$p/: |"
      findings=1
    fi
  done
  local generic=(
    'email|[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}'
    'private-ip|\b(10\.[0-9]{1,3}|192\.168|172\.(1[6-9]|2[0-9]|3[01])|100\.(6[4-9]|[7-9][0-9]|1[01][0-9]|12[0-7]))\.[0-9]{1,3}\.[0-9]{1,3}\b'
    'uuid|\b[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}\b'
  )
  local g name re hits
  for g in "${generic[@]}"; do
    name="${g%%|*}"; re="${g#*|}"
    hits="$(printf '%s\n' "$text" | grep -n -E -- "$re" || true)"
    if [ -n "$hits" ]; then
      printf '%s\n' "$hits" | sed "s|^|[$label] $name: |"
      findings=1
    fi
  done
}

for f in "${files[@]}"; do
  [ -f "$f" ] || continue
  # Skip binary files.
  if grep -Iq . "$f" 2>/dev/null; then
    if [ "$f" = "LICENSE" ]; then
      scan_text "$f" < <(mask_holder < "$f")
    else
      scan_text "$f" < "$f"
    fi
  fi
done

if [ "$history" -eq 1 ]; then
  # Commit author and committer identity lines are git metadata, not file content.
  # Mask only the copyright holder on LICENSE copyright lines, including historical versions.
  scan_text "history" < <(git log --all -p --format='%H%n%s%n%b' -- . ':!scripts/personal-info-denylist.example.txt' | mask_holder)
fi

# Secrets.
if command -v gitleaks >/dev/null 2>&1; then
  if ! gitleaks dir --redact --no-banner . ; then
    echo "[secrets] gitleaks found potential secrets in the working tree"
    findings=1
  fi
  if [ "$history" -eq 1 ]; then
    if ! gitleaks git --redact --no-banner --log-opts='--all' . ; then
      echo "[secrets] gitleaks found potential secrets in history"
      findings=1
    fi
  fi
else
  secret_re='(ghp_[A-Za-z0-9]{20,}|gho_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|glpat-[A-Za-z0-9_-]{20,}|xai-[A-Za-z0-9]{20,}|sk-[A-Za-z0-9_-]{20,}|AKIA[0-9A-Z]{16}|-----BEGIN [A-Z ]*PRIVATE KEY-----|tskey-[A-Za-z0-9-]{10,}|xox[baprs]-[A-Za-z0-9-]{10,}|eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,})'
  hits=""
  for f in "${files[@]}"; do
    [ -f "$f" ] || continue
    h="$(grep -n -E -- "$secret_re" "$f" 2>/dev/null | sed "s|^|$f:|" || true)"
    [ -n "$h" ] && hits="$hits$h" && hits="$hits"$'\n'
  done
  if [ "$history" -eq 1 ]; then
    h="$(git log --all -p | grep -n -E -- "$secret_re" || true)"
    [ -n "$h" ] && hits="$hits$h" && hits="$hits"$'\n'
  fi
  if [ -n "$(printf '%s' "$hits" | tr -d '[:space:]')" ]; then
    printf '%s' "$hits" | sed 's|^|[secrets] |'
    findings=1
  fi
fi

if [ "$findings" -eq 0 ]; then
  echo "scan-personal-info: clean"
  exit 0
fi
echo "scan-personal-info: FAILED"
exit 1
