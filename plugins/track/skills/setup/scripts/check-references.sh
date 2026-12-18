#!/bin/sh
# Usage: check-references.sh <file holding ## References> <owner/repo of the current checkout>
# Prints "ok <path>" or "FAIL <reason>" per row; exits 1 on any FAIL or when there are no rows.

file=$1
here=$2
personal=$HOME/.claude/track.md
[ -f "$file" ] && [ -n "$here" ] || { echo "usage: $0 <file> <owner/repo>" >&2; exit 2; }

lower() { printf %s "$1" | tr '[:upper:]' '[:lower:]'; }

rows() { awk -v want="## $1" '/^## / { on = ($0 == want) } on && /^\|/ && !/^\| *(Repository|-)/' "$2" 2>/dev/null; }

repo_root() {
  if [ "$(lower "$1")" = "$(lower "$here")" ]; then
    git rev-parse --show-toplevel 2>/dev/null
  else
    rows Repositories "$personal" | awk -F'`' -v r="$(lower "$1")" 'tolower($2) == r && $4 ~ /^\// { print $4; exit }'
  fi
}

check() {
  repo=$1 match=$2 doc=$3
  [ -n "$repo" ] && [ -n "$match" ] && [ -n "$doc" ] || { echo "FAIL a cell is empty or not in backticks"; return 1; }
  case $doc in
    /*) [ "$file" -ef "$personal" ] || { echo "FAIL absolute Document outside ~/.claude/track.md: $doc"; return 1; } ;;
    *)
      case "/$doc/" in */../*) echo "FAIL .. segment: $doc"; return 1 ;; esac
      root=$(repo_root "$repo")
      [ -n "$root" ] || { echo "FAIL no checkout known for $repo: $doc"; return 1; }
      doc=$root/$doc ;;
  esac
  case ${doc##*/} in
    *[*?]*) found=$(find "${doc%/*}/" -maxdepth 1 -type f -name "${doc##*/}" 2>/dev/null | sort -V | tail -1) ;;
    *) found=$doc ;;
  esac
  [ -f "$found" ] || { echo "FAIL no such file: $doc"; return 1; }
  case $found in
    *.md | *.txt) ;;
    *)
      command -v pandoc >/dev/null || { echo "FAIL pandoc is not installed, needed for: $found"; return 1; }
      pandoc -t gfm "$found" >/dev/null 2>&1 || { echo "FAIL pandoc cannot read: $found"; return 1; } ;;
  esac
  echo "ok $found"
}

list=$(rows References "$file")
[ -n "$list" ] || { echo "FAIL no rows under ## References in $file"; exit 1; }

status=0
while IFS= read -r line; do
  check "$(printf %s "$line" | cut -s -d'`' -f2)" "$(printf %s "$line" | cut -s -d'`' -f4)" "$(printf %s "$line" | cut -s -d'`' -f6)" || status=1
done <<EOF
$list
EOF
exit $status
