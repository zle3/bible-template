#!/usr/bin/env bash
# Start a project bible from the bible-guide template.
#
#   new-bible.sh <project-dir> [name]
#
# Copies template/bible.md to <project-dir>/design/<name>-bible.md if the project has a design/ folder, otherwise
# to <project-dir>/docs/<name>-bible.md (docs/ is created if needed). Fills in the name, today's date (Pacific) and
# the bible's path. Appends the "read the bible first" lines (template/agent-snippet.md, first block) to the
# project's AGENTS.md and/or CLAUDE.md if they exist. Never overwrites a file; running it twice changes nothing.
# Does not commit: review the new file, fill it in, then commit it with the AGENTS.md/CLAUDE.md change.
# Exit: 0 done (or nothing to do), 2 bad arguments or missing template.
set -euo pipefail

GUIDE="$(cd "$(dirname "$0")/.." && pwd)"
TEMPLATE="$GUIDE/template/bible.md"
SNIPPET="$GUIDE/template/agent-snippet.md"
MARK_START='<!-- bible-guide:project-file:start -->'
MARK_END='<!-- bible-guide:project-file:end -->'

usage() { echo "usage: $(basename "$0") <project-dir> [name]"; exit 2; }
[[ $# -ge 1 && $# -le 2 ]] || usage
[[ -d "$1" ]] || { echo "new-bible: no such folder: $1"; exit 2; }
[[ -f "$TEMPLATE" && -f "$SNIPPET" ]] || { echo "new-bible: template missing in $GUIDE/template"; exit 2; }

PROJECT="$(cd "$1" && pwd)"
raw_name="${2:-$(basename "$PROJECT")}"
# File-name form: lowercase, letters/digits/dashes only.
slug="$(tr '[:upper:]' '[:lower:]' <<<"$raw_name" | sed -E 's/[^a-z0-9]+/-/g; s/^-+//; s/-+$//')"
[[ -n "$slug" ]] || { echo "new-bible: name '$raw_name' has no usable letters"; exit 2; }
today="$(TZ=America/Los_Angeles date +%F)"

if [[ -d "$PROJECT/design" ]]; then folder=design; else folder=docs; fi
rel="$folder/$slug-bible.md"
target="$PROJECT/$rel"

# Escape a value for the right-hand side of a sed s|||.
esc() { sed -e 's/[\\|&]/\\&/g' <<<"$1"; }
fill() { sed -e "s|{{NAME}}|$(esc "$raw_name")|g" -e "s|{{DATE}}|$today|g" -e "s|{{BIBLE_PATH}}|$(esc "$rel")|g"; }

echo "Project: $PROJECT"
if [[ -e "$target" ]]; then
  echo "  kept     $rel (already exists, not overwritten)"
else
  mkdir -p "$PROJECT/$folder"
  fill <"$TEMPLATE" >"$target"
  echo "  created  $rel (name '$raw_name', date $today)"
fi

block="$(sed -n "\|$MARK_START|,\|$MARK_END|p" "$SNIPPET" | fill)"
found=0
for f in AGENTS.md CLAUDE.md; do
  p="$PROJECT/$f"
  [[ -f "$p" ]] || continue
  found=1
  if grep -qF "$MARK_START" "$p"; then
    echo "  kept     $f (already has the bible lines)"
  else
    { [[ -s "$p" && "$(tail -c1 "$p")" != "" ]] && echo; echo; printf '%s\n' "$block"; } >>"$p"
    echo "  appended the bible lines to $f"
  fi
done
if [[ $found -eq 0 ]]; then
  echo "  note     no AGENTS.md or CLAUDE.md in the project: paste the first block of"
  echo "           $SNIPPET into the project's agent instructions when it gets one"
fi

cat <<EOF
Next:
  1. Fill in $rel (every section; cite a source for each fact; no secrets, IPs or tokens).
  2. Set its "Watched paths:" line (last section) to the folders whose changes must be recorded.
  3. Commit the bible together with the AGENTS.md/CLAUDE.md change, then check it:
     $GUIDE/scripts/bible-check.sh $target
EOF
