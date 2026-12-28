#!/usr/bin/env bash
# Freshness and safety check for a project bible (see the bible-template README, "What the check looks at").
#
#   bible-check.sh <bible.md> [repo]
#
# [repo] is the git repo whose changes the bible records; default: the repo the bible file is in.
# Checks, in order:
#   1. Required sections are present (read first, status, rules, decisions, open items, keeping current, changelog).
#   2. No secret-looking values or IPv4 addresses other than loopback (only line numbers are printed, never values).
#      A line that is a known false positive can end with the marker  bible-check: ok
#   3. The newest changelog date is not older than the newest commit to the watched paths.
#   4. Every commit to the watched paths since "Check from:" changed the bible in the same commit, or is named
#      in it by short commit id ("a1b2c3d") or inside a range ("a1b2c3d..e4f5a6b", both ends included).
#      Older changelog rows may live next to the bible in <name>-history.md; a commit named there counts too.
#      The other checks do not read that file.
# The bible's "Watched paths:" line (default ".") and "Check from:" line (default: the bible's first commit date)
# set the scope. Commits that changed only the bible are never counted.
# Env: BIBLE_REF (default HEAD; e.g. origin/main checks what is pushed, and the bible is read from that ref when it
#      lives in the same repo), BIBLE_TZ (default America/Los_Angeles; dates are compared in this zone).
# Exit: 0 all good, 1 something to fix (listed), 2 could not run.
set -uo pipefail

usage() { echo "usage: $(basename "$0") <bible.md> [repo]"; exit 2; }
[[ $# -ge 1 && $# -le 2 ]] || usage
BIBLE="$1"
[[ -f "$BIBLE" ]] || { echo "bible-check: no such file: $BIBLE"; exit 2; }
BIBLE_ABS="$(cd "$(dirname "$BIBLE")" && pwd)/$(basename "$BIBLE")"
REF="${BIBLE_REF:-HEAD}"
export TZ="${BIBLE_TZ:-America/Los_Angeles}"

if [[ $# -eq 2 ]]; then
  REPO="$(git -C "$2" rev-parse --show-toplevel 2>/dev/null)" || { echo "bible-check: not a git repo: $2"; exit 2; }
else
  REPO="$(git -C "$(dirname "$BIBLE_ABS")" rev-parse --show-toplevel 2>/dev/null)" \
    || { echo "bible-check: $BIBLE is not inside a git repo; give the repo as the second argument"; exit 2; }
fi
git -C "$REPO" rev-parse -q --verify "$REF^{commit}" >/dev/null || { echo "bible-check: no commit '$REF' in $REPO"; exit 2; }

# Path of the bible inside REPO, if it is there (empty when the bible lives in another repo).
REL=""
case "$BIBLE_ABS" in "$REPO"/*) REL="${BIBLE_ABS#"$REPO"/}" ;; esac

if [[ -n "$REL" && "$REF" != "HEAD" ]]; then
  text="$(git -C "$REPO" show "$REF:$REL" 2>/dev/null)" || { echo "bible-check: $REL is not on $REF (push it first)"; exit 2; }
  where="$REF:$REL"
  history="$(git -C "$REPO" show "$REF:${REL%.md}-history.md" 2>/dev/null)"
else
  text="$(cat "$BIBLE_ABS")"
  where="$BIBLE"
  history="$(cat "${BIBLE_ABS%.md}-history.md" 2>/dev/null)"
fi
named_in="$text"$'\n'"$history"   # used only for "is this commit named" (check 4)

problems=()

# 1. Required sections (any heading level 2-3 whose text contains one of the words).
headings="$(grep -E '^#{2,3} ' <<<"$text" | tr '[:upper:]' '[:lower:]')"
check_section() {  # <label> <regex>
  grep -qE "$2" <<<"$headings" || problems+=("missing section: $1 (a heading containing \"${2//|/\" or \"}\")")
}
check_section "read this first" 'read this first'
check_section "status, live vs planned" 'status|live vs planned|current phase|work in progress'
check_section "rules" 'rules'
check_section "decisions log" 'decision'
check_section "open items" 'open items'
check_section "keeping this current" 'keeping (this |it )?current'
check_section "changelog" 'changelog'

# 2. Secret-looking values and IPv4 addresses. Print the line number and kind only.
secret_patterns=(
  'IPv4 address|\b(25[0-5]|2[0-4][0-9]|1?[0-9]?[0-9])(\.(25[0-5]|2[0-4][0-9]|1?[0-9]?[0-9])){3}\b'
  'private key|-----BEGIN [A-Z ]*PRIVATE KEY'
  'GitHub token|\b(gh[pousr]_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,})'
  'GitLab token|\bglpat-[A-Za-z0-9_-]{20,}'
  'Slack token or webhook|\bxox[abposr]-[A-Za-z0-9-]{10,}|hooks\.slack\.com/services/'
  'Discord webhook link|discord(app)?\.com/api/webhooks/[0-9]+'
  'AWS access key|\bAKIA[0-9A-Z]{16}\b'
  'Google API key|\bAIza[0-9A-Za-z_-]{35}\b'
  'API key (sk-...)|\bsk-[A-Za-z0-9_-]{24,}'
  'JSON web token|\beyJ[A-Za-z0-9_-]{10,}\.eyJ[A-Za-z0-9_-]{10,}\.'
  'password in a link|[a-z]+://[^/[:space:]:@]+:[^/[:space:]@]+@'
)
# Loopback and "any" addresses (127.x.x.x, 0.0.0.0) are not private facts: blanked before the scan.
scan="$(grep -vn 'bible-check: ok' <<<"$text" | sed -E 's/^([0-9]*):/\1\t/; s/\b127(\.[0-9]{1,3}){3}\b|\b0\.0\.0\.0\b/LOOPBACK/g')"
for entry in "${secret_patterns[@]}"; do
  kind="${entry%%|*}"; re="${entry#*|}"
  lines="$(grep -E -e "$re" <<<"$scan" | cut -f1 | paste -sd, -)"
  [[ -n "$lines" ]] && problems+=("possible secret ($kind) on line(s) $lines: remove it; write the name of the secret or host and where it lives instead")
done

# Watched paths and floor date from the bible.
field() { grep -m1 -E "^[[:space:]>*-]*\**$1:\**" <<<"$text" | sed -E "s/^[^:]*:\**[[:space:]]*//; s/[\`*]//g; s/[[:space:]]+$//"; }
watched="$(field 'Watched paths')"; [[ -n "$watched" ]] || watched="."
floor="$(field 'Check from' | grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2}' | head -1)"
if [[ -z "$floor" && -n "$REL" ]]; then
  floor="$(git -C "$REPO" log "$REF" --diff-filter=A --date=format-local:%F --format=%ad -- "$REL" 2>/dev/null | tail -1)"
fi

pathspecs=()
read -r -a wp <<<"$watched"
for p in "${wp[@]}"; do pathspecs+=("$p"); done
[[ -n "$REL" ]] && pathspecs+=(":(exclude)$REL")

# Changelog section: from the "changelog" heading to the next heading of the same or a higher level.
changelog="$(awk '
  /^#+ / { lvl = length($1)
           if (inlog && lvl <= start) inlog = 0
           if (tolower($0) ~ /changelog/) { inlog = 1; start = lvl; next } }
  inlog' <<<"$text")"
newest_log="$(grep -E '^\|' <<<"$changelog" | grep -oE '\b20[0-9]{2}-[0-9]{2}-[0-9]{2}\b' | sort | tail -1)"

total=0; missing=()
if [[ -z "$floor" ]]; then
  echo "note: no \"Check from:\" date and the bible is not committed in $REPO; commit checks skipped"
else
  # 3 + 4. Commits to the watched paths since the floor (bible-only commits excluded by the pathspec).
  commits="$(git -C "$REPO" log "$REF" --no-merges --since="$floor 00:00" --abbrev=7 \
             --date=format-local:%F --format='%h%x09%ad%x09%s' -- "${pathspecs[@]}" 2>/dev/null)"
  newest_commit="$(cut -f2 <<<"$commits" | grep -E '^[0-9]' | sort | tail -1)"
  if [[ -n "$newest_commit" ]]; then
    if [[ -z "$newest_log" ]]; then
      problems+=("the changelog has no dated rows, but the watched paths changed on $newest_commit")
    elif [[ "$newest_log" < "$newest_commit" ]]; then
      problems+=("the newest changelog row is $newest_log, but the watched paths changed on $newest_commit: add a row")
    fi
  fi

  # Commit ids named in the bible or its history file: every 7-character prefix of a hex word, plus every commit
  # inside an a..b range.
  declare -A seen=()
  while read -r h; do [[ -n "$h" ]] && seen["${h:0:7}"]=1; done < <(grep -oE '\b[0-9a-f]{7,40}\b' <<<"$named_in" | sort -u)
  while IFS=. read -r a _ b; do
    [[ -z "$a" || -z "$b" ]] && continue
    seen["${a:0:7}"]=1
    while read -r h; do seen["$h"]=1; done < <(git -C "$REPO" rev-list --abbrev-commit --abbrev=7 "$a..$b" 2>/dev/null)
  done < <(grep -oE '\b[0-9a-f]{7,40}\.\.[0-9a-f]{7,40}\b' <<<"$named_in" | sort -u)

  while IFS=$'\t' read -r sha date subj; do
    [[ -z "$sha" ]] && continue
    total=$((total + 1))
    if [[ -n "$REL" ]] && git -C "$REPO" show --name-only --format= "$sha" -- "$REL" | grep -qxF "$REL"; then
      continue   # the bible changed in the same commit
    fi
    [[ -n "${seen[$sha]:-}" ]] || missing+=("$sha $date ${subj:0:100}")
  done <<<"$commits"
  if [[ ${#missing[@]} -gt 0 ]]; then
    problems+=("${#missing[@]} of $total commit(s) to the watched paths since $floor did not update the bible and are not named in it:")
    for m in "${missing[@]}"; do problems+=("    $m"); done
    problems+=("  fix: add a changelog row naming each commit id (a short row is fine)")
  fi
fi

if [[ ${#problems[@]} -eq 0 ]]; then
  echo "bible current: $where"
  echo "  sections present, no secret-looking values; $total commit(s) to [$watched] since ${floor:-?} all recorded; newest changelog row ${newest_log:-none}"
  exit 0
fi
echo "bible needs attention: $where"
printf '  - %s\n' "${problems[@]}" | sed -E 's/^  - (    |  fix)/  \1/'
exit 1
