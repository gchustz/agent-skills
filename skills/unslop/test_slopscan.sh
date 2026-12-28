#!/bin/bash
set -u
here=$(cd "$(dirname "$0")" && pwd)
scan=$here/slopscan.sh
tmp=$(mktemp -d "${TMPDIR:-/tmp}/slopscan-test.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
fail=0
ok() { echo "ok: $1"; }
bad() { echo "FAIL: $1"; fail=1; }

printf 'Ran the suite on the test runner: 40 of 40 pass.\nThe cache saves 8 minutes.\n' > "$tmp/clean.md"
out=$("$scan" "$tmp/clean.md"); rc=$?
[ $rc -eq 0 ] && [ -z "$out" ] && ok "clean text: exit 0, no output" || bad "clean text: rc=$rc out=$out"

cat > "$tmp/slop.md" <<'TXT'
Great question! Let me know if this helps.
We should delve into the intricate interplay here.
It's not just faster, it's better.
The fix — a one-line change.
This serves as the base. It should work now.
## Results Of The Big Run
- **Speed:** Speed went up.
TXT
out=$("$scan" "$tmp/slop.md"); rc=$?
[ $rc -eq 1 ] && ok "slop: exit 1" || bad "slop: rc=$rc"
for want in "slop.md:1: chatbot phrase" "slop.md:2: AI vocabulary" "slop.md:3: negative parallelism" \
            "slop.md:4: em dash" "slop.md:5: copula avoidance" "slop.md:5: hedge" \
            "slop.md:6: title case heading" "slop.md:7: label restates its line"; do
  case "$out" in *"$want"*) ok "finds $want" ;; *) bad "missing $want in: $out" ;; esac
done

printf 'The cache is not just faster, but smaller.\nIt is not ready just yet.\nIt supports not only v1.2 but also v1.3.\nYou cannot just skip this, but you can defer it.\n' > "$tmp/notjust.md"
out=$("$scan" "$tmp/notjust.md")
case "$out" in *"notjust.md:1: negative parallelism"*"notjust.md:3: negative parallelism"*) ok "finds not just X, but Y, also across a version number" ;; *) bad "not just X, but Y: $out" ;; esac
[ "$(printf '%s\n' "$out" | grep -c .)" -eq 2 ] && ok "no hit on a plain not ... just or on cannot just" || bad "extra hit in notjust.md: $out"

printf -- '- **Goal:** what were we trying to accomplish?\n1. **Memory cap:** the limit is in bytes.\n- **Speed:** Speed went up.\n- **Lifetime:** a box idle for 6 h is deleted.\n- **Approach:** A simple fix.\n- **Tests:** Test each platform.\n- **Impact:** I ran the suite.\n- **Memory cap:** Memory is capped at 256 MB.\n- **IPv6:** IPv6 support is on.\n- **IPv6:** IPv4 stays on too.\n- **Read-only:** Read the report.\n- **Sam\047s call:** Sam decides.\n- **Read-only:** Read-only access.\n- **Users\047 settings:** Users settings sync.\n- **Users\047 settings:** Users\047 settings sync.\n' > "$tmp/labels.md"
out=$("$scan" "$tmp/labels.md")
case "$out" in *"labels.md:3: label restates its line"*"labels.md:8: label restates its line"*"labels.md:9: label restates its line"*"labels.md:13: label restates its line"*"labels.md:15: label restates its line"*) ok "finds a label whose first word starts its line, with digits, a hyphen or an apostrophe" ;; *) bad "restating label: $out" ;; esac
[ "$(printf '%s\n' "$out" | grep -c .)" -eq 5 ] && ok "a label that names its item passes, also when the line starts with part of its first word" || bad "extra hit in labels.md: $out"

printf 'Merged in #85 today.\nMR !12 is ready.\nSee [ai #85](https://example.test/pulls/85).\nStep #1 is done and the colour is #1a2b3c.\nRead [PR #85 adds caching](https://example.test/pulls/85).\nRead [PR #85 adds caching][pr85].\n' > "$tmp/links.md"
out=$("$scan" "$tmp/links.md")
case "$out" in *"links.md:1: bare PR or issue number"*"links.md:2: bare PR or issue number"*) ok "finds bare #85 and !12" ;; *) bad "bare numbers: $out" ;; esac
[ "$(printf '%s\n' "$out" | grep -c .)" -eq 2 ] && ok "linked numbers, a step number and a hex colour pass" || bad "extra hit in links.md: $out"

printf 'Books were shelved.\nWe tested robustness.\n' > "$tmp/words.md"
"$scan" "$tmp/words.md" > /dev/null && ok "no partial-word hits" || bad "partial-word hit in words.md"

cat > "$tmp/code.md" <<'TXT'
Plain line.
```sh
leverage --robust   # in code, not prose
```
Call `leverage()` here.
Then we utilize it.
TXT
out=$("$scan" "$tmp/code.md")
case "$out" in *"code.md:6: fancy synonym"*) ok "line numbers kept after a fence" ;; *) bad "fence numbering: $out" ;; esac
[ "$(printf '%s\n' "$out" | grep -c .)" -eq 1 ] && ok "fenced and inline code skipped" || bad "code not skipped: $out"

printf '````md\n```sh\nWe leverage it.\n```\nStill code, utilize.\n````\nAfter: utilize.\n' > "$tmp/nested.md"
out=$("$scan" "$tmp/nested.md")
[ "$out" = "$(printf '%s\n' "$out" | grep "nested.md:7:")" ] && [ -n "$out" ] && ok "nested fences: only line 7 flagged" || bad "nested fences: $out"

out=$(printf 'Certainly! Done.\n' | "$scan"); rc=$?
[ $rc -eq 1 ] && case "$out" in stdin:1:*) true ;; *) false ;; esac && ok "reads stdin" || bad "stdin: rc=$rc $out"
"$scan" "$tmp/clean.md" "$tmp/slop.md" > /dev/null; [ $? -eq 1 ] && ok "several files" || bad "several files"
"$scan" "$tmp/missing.md" 2> /dev/null; [ $? -eq 2 ] && ok "missing file: exit 2" || bad "missing file"
printf 'x\ti\t(unclosed\tbroken\n' > "$tmp/bad.tsv"
SLOPSCAN_PATTERNS=$tmp/bad.tsv "$scan" "$tmp/clean.md" 2> /dev/null; [ $? -eq 2 ] && ok "bad pattern: exit 2" || bad "bad pattern"
SLOPSCAN_PATTERNS=$tmp "$scan" "$tmp/slop.md" 2> /dev/null; [ $? -eq 2 ] && ok "directory as pattern list: exit 2" || bad "directory as pattern list"
printf 'Intro.\r\n```\r\nleverage\r\n```\r\nWe utilize it.\r\n' > "$tmp/crlf.md"
out=$("$scan" "$tmp/crlf.md")
case "$out" in *"crlf.md:5: fancy synonym"*) ok "CRLF fence closes" ;; *) bad "CRLF fence: $out" ;; esac
printf '```opt``` is a flag.\nWe utilize it.\n' > "$tmp/span.md"
out=$("$scan" "$tmp/span.md")
case "$out" in *"span.md:2: fancy synonym"*) ok "inline triple-backtick span is not a fence" ;; *) bad "inline span opened a fence: $out" ;; esac
printf '````robust```` and ``leverage ` it`` here.\nA lone ` tick, then we utilize it.\n' > "$tmp/runs.md"
out=$("$scan" "$tmp/runs.md")
[ "$out" = "$(printf '%s\n' "$out" | grep "runs.md:2: fancy synonym")" ] && [ -n "$out" ] && ok "inline spans of any length skipped" || bad "inline spans: $out"
printf 'x\tw\tutilize\tplain word' > "$tmp/nonl.tsv"
SLOPSCAN_PATTERNS=$tmp/nonl.tsv "$scan" "$tmp/code.md" > /dev/null; [ $? -eq 1 ] && ok "last rule without newline" || bad "last rule without newline"
printf '# only a comment\n\n' > "$tmp/empty.tsv"
SLOPSCAN_PATTERNS=$tmp/empty.tsv "$scan" "$tmp/slop.md" 2> /dev/null; [ $? -eq 2 ] && ok "empty pattern list: exit 2" || bad "empty pattern list"
"$scan" --help | grep -q Usage && ok "--help" || bad "--help"

exit $fail
