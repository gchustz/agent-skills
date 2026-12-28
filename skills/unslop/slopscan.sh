#!/bin/bash
# slopscan.sh: flag common AI-writing tells in text, one line per hit.
# Usage: slopscan.sh [FILE...]   (no FILE, or "-", reads stdin)
# A hit is a prompt to look, not a verdict. Fenced code blocks and inline `code` are skipped
# (an inline span that wraps onto the next line is not: it may give a false hit).
# Exit: 0 no hits, 1 hits, 2 usage, read or pattern error. SLOPSCAN_PATTERNS overrides the list.
set -u

here=$(cd "$(dirname "$0")" && pwd)
patterns=${SLOPSCAN_PATTERNS:-$here/patterns.tsv}

case "${1:-}" in
  -h|--help) sed -n '2,6p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
  -?*) echo "slopscan: unknown option $1" >&2; exit 2 ;;
esac
[ -f "$patterns" ] && [ -r "$patterns" ] || { echo "slopscan: cannot read $patterns" >&2; exit 2; }
rules=$(grep -c -v -E '^(#|[[:space:]]*$)' "$patterns")
[ "${rules:-0}" -gt 0 ] || { echo "slopscan: no patterns in $patterns" >&2; exit 2; }
[ $# -eq 0 ] && set -- -

work=$(mktemp -d "${TMPDIR:-/tmp}/slopscan.XXXXXX") || exit 2
trap 'rm -rf "$work"' EXIT

# Prose only: blank out fenced code blocks and inline code spans, keeping line numbers.
# A fence opens with 3+ backticks or tildes (indented too, as in list items) and closes only
# on a run of the same character at least as long, with nothing after it. An inline span
# closes on the next backtick run of the same length. Both rules are CommonMark's.
prose() {
  awk '
  function spans(s,    out, i, n, rest, j, m, found) {
    out = ""
    while ((i = index(s, "`")) > 0) {
      out = out substr(s, 1, i - 1); s = substr(s, i)
      match(s, /^`+/); n = RLENGTH; rest = substr(s, n + 1); found = 0
      while ((j = index(rest, "`")) > 0) {
        match(substr(rest, j), /^`+/); m = RLENGTH
        if (m == n) { found = 1; s = substr(rest, j + m); break }
        rest = substr(rest, j + m)
      }
      if (!found) { out = out substr(s, 1, n); s = substr(s, n + 1) }
    }
    return out s
  }
  {
    sub(/\r$/, "")
    if (match($0, /^[ \t]*(```+|~~~+)/)) {
      run = substr($0, RSTART, RLENGTH); sub(/^[ \t]*/, "", run)
      # A backtick run followed by another backtick on the line is inline code, not a fence.
      if (!fence && substr(run, 1, 1) == "`" && index(substr($0, RSTART + RLENGTH), "`")) { print spans($0); next }
      if (!fence) { fence = 1; fch = substr(run, 1, 1); flen = length(run); print ""; next }
      rest = substr($0, RSTART + RLENGTH)
      if (substr(run, 1, 1) == fch && length(run) >= flen && rest ~ /^[ \t]*$/) { fence = 0; print ""; next }
    }
    if (fence) { print ""; next }
    print spans($0)
  }' "$1"
}

hits=0
n=0
for f in "$@"; do
  n=$((n + 1))
  if [ "$f" = - ]; then
    name=stdin
    cat > "$work/in.$n" || exit 2
  else
    name=$f
    [ -f "$f" ] && [ -r "$f" ] || { echo "slopscan: cannot read $f" >&2; exit 2; }
    cp "$f" "$work/in.$n" || exit 2
  fi
  prose "$work/in.$n" > "$work/text.$n" || exit 2
  sed -E 's/\[[^]]*\](\([^)]*\)|\[[^]]*\])/[link]/g' "$work/text.$n" > "$work/nolinks.$n" || exit 2

  while IFS=$'\t' read -r category mode regex advice || [ -n "${category:-}" ]; do
    case "$category" in ''|\#*) continue ;; esac
    text=$work/text.$n
    case "$mode" in
      w) opts=-Eiwn ;;
      i) opts=-Ein ;;
      c) opts=-En ;;
      l) opts=-En; text=$work/nolinks.$n ;;
      *) echo "slopscan: bad mode '$mode' in $patterns" >&2; exit 2 ;;
    esac
    out=$(grep "$opts" -- "$regex" "$text")
    rc=$?
    [ $rc -eq 1 ] && continue
    [ $rc -eq 0 ] || { echo "slopscan: bad pattern in $patterns: $regex" >&2; exit 2; }
    while IFS= read -r hit; do
      line=${hit%%:*}
      text=${hit#*:}
      text=$(printf '%s' "$text" | sed 's/^[[:space:]]*//' | cut -c1-90)
      printf '%s\t%s:%s: %s | %s\n' "$line" "$name" "$line" "$advice" "$text"
    done <<< "$out"
  done < "$patterns" > "$work/hits.$n"
  sort -t "$(printf '\t')" -k1,1n "$work/hits.$n" | cut -f2-
  hits=$((hits + $(wc -l < "$work/hits.$n")))
done

[ "$hits" -eq 0 ] && exit 0
exit 1
