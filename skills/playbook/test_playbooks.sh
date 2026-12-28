#!/bin/bash
set -u
dir=${1:-$(cd "$(dirname "$0")" && pwd)}
fail=0
ok() { echo "ok: $1"; }
bad() { echo "FAIL: $1"; fail=1; }

listed=$(awk '
    /^description: >/ { on = 1; next }
    on && /^$/ { next }
    on && /^  / { printf "%s ", $0; next }
    on { exit }
' "$dir/SKILL.md" | sed -n 's/.*Playbooks: *\(.*\)\. *$/\1/p' | tr ',' '\n' | sed 's/^ *//; s/ *$//' | grep -v '^$' | sort)
found=$(for f in "$dir"/*.md; do
    [ -e "$f" ] || continue
    b=$(basename "$f" .md)
    [ "$b" = SKILL ] || printf '%s\n' "$b"
done | sort)

[ -n "$listed" ] && ok "the description lists playbooks" || bad "the description has no \"Playbooks: a, b.\" list at its end"
for p in $found; do
    printf '%s\n' "$listed" | grep -qxF -- "$p" && ok "$p is listed" || bad "$p.md is not named in the description"
done
for p in $listed; do
    printf '%s\n' "$found" | grep -qxF -- "$p" && ok "$p has a file" || bad "the description names $p, but $p.md is missing"
done

exit $fail
