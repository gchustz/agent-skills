#!/bin/bash
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd -P)
sol=$root/skills/sol-review/sol-review.sh
neon=$root/skills/neon-problem-solver/neon-solve.sh
tmp=$(mktemp -d)
tmp=$(cd "$tmp" && pwd -P)
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp/home" TMPDIR="$tmp/tmp" GIT_CONFIG_GLOBAL="$tmp/config" GIT_CONFIG_NOSYSTEM=1
export NEON_WORK_DIR="$tmp/work trees"
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_COMMON_DIR GIT_OBJECT_DIRECTORY GIT_ALTERNATE_OBJECT_DIRECTORIES
unset SOL_REVIEW_MODEL SOL_REVIEW_TIMEOUT SOL_REVIEW_EFFORT NEON_MODEL NEON_TIMEOUT
mkdir "$HOME" "$TMPDIR" "$tmp/bin"
git config --global user.name Test
git config --global user.email test@example.invalid
repo="$tmp/test project"
git init -q -b main "$repo"
echo baseline > "$repo/input"
git -C "$repo" add input
git -C "$repo" commit -qm baseline
echo 'Check the parser.' > "$tmp/brief.md"

cat > "$tmp/bin/codex" <<'FAKE'
#!/bin/bash
set -eu
printf '%s\n' "$@" > "$TMPDIR/review.args"
cat > "$TMPDIR/review.prompt"
while [ "$#" -gt 0 ]; do
    if [ "$1" = -o ]; then report=$2; break; fi
    shift
done
case "${SCENARIO:-}" in
    race) echo concurrent > "$TMPDIR/new.md" ;;
    fail) echo partial > "$report"; exit 1 ;;
    sleep) exec sleep 20 ;;
esac
echo '## Verdict' > "$report"
FAKE
cat > "$tmp/bin/agy" <<'FAKE'
#!/bin/bash
set -eu
printf '%s\n' "$@" > "$TMPDIR/solve.args"
pwd -P > "$TMPDIR/worktree"
test -z "${CODEX_THREAD_ID:-}"
test "$(cat input)" = baseline
echo candidate >> input
case "${SCENARIO:-}" in
    fail) exit 1 ;;
    sleep) exec sleep 20 ;;
esac
git add input
git commit -qm update -m 'Verified: none'
echo draft > unfinished
echo 'Done with the parser.'
FAKE
chmod +x "$tmp/bin/codex" "$tmp/bin/agy"
export PATH="$tmp/bin:$PATH"
cd "$repo"
test "$(command -v agy)" = "$tmp/bin/agy"
test "$(command -v codex)" = "$tmp/bin/codex"
expect() {
    local want=$1 actual=0
    shift
    "$@" > "$tmp/out" 2>&1 || actual=$?
    if [ "$actual" -ne "$want" ]; then
        cat "$tmp/out" >&2
        echo "Expected $want, got $actual from $*" >&2
        exit 1
    fi
}

expect 2 "$sol" --base missing
expect 2 "$sol" --commit HEAD --uncommitted
expect 2 "$sol" --files
expect 2 "$sol" --base HEAD --timeout 0
echo "ok: invalid review scope and timeout refused"
expect 0 "$sol" --base main --brief "$tmp/brief.md" --focus errors --model reviewer --out "$tmp/result file"
grep -qx '## Verdict' "$tmp/result file"
grep -qx '## Verdict' "$tmp/out"
grep -q 'Check the parser' "$TMPDIR/review.prompt"
grep -q 'git diff main...HEAD' "$TMPDIR/review.prompt"
grep -q errors "$TMPDIR/review.prompt"
for arg in exec --sandbox read-only --ephemeral reviewer; do grep -Fxq -- "$arg" "$TMPDIR/review.args"; done
echo "ok: read-only review receives the chosen model, focus and brief"
expect 0 "$sol" --commit HEAD
grep -q 'git show HEAD' "$TMPDIR/review.prompt"
expect 0 "$sol" --files input other -C "$repo"
grep -q 'input other' "$TMPDIR/review.prompt"
expect 0 "$sol" --uncommitted
grep -q 'git diff --cached' "$TMPDIR/review.prompt"
echo "ok: commit, files and working tree scopes"
echo original > "$tmp/result file"
expect 2 "$sol" --base HEAD --out "$tmp/result file"
grep -qx original "$tmp/result file"
ln -s "$tmp/absent" "$tmp/link"
expect 2 "$sol" --base HEAD --out "$tmp/link"
test -L "$tmp/link"
test ! -e "$tmp/absent"
echo "ok: existing files and dangling links preserved"
SCENARIO=race expect 3 "$sol" --base HEAD --out "$TMPDIR/new.md"
grep -qx concurrent "$TMPDIR/new.md"
echo "ok: a report path created during review is preserved"
SCENARIO=fail expect 3 "$sol" --uncommitted --out "$tmp/failed"
test ! -e "$tmp/failed"
SCENARIO='sleep' expect 124 "$sol" --uncommitted --timeout 1 --out "$tmp/expired"
test ! -e "$tmp/expired"
echo "ok: failure and timeout leave no requested report"

expect 2 "$neon" -C "$repo"
expect 2 "$neon" --brief "$tmp/brief.md" --base missing
expect 2 "$neon" --brief "$tmp/brief.md" --timeout 0
test ! -e "$NEON_WORK_DIR"
echo "ok: invalid requests create no worktrees"
before=$(git rev-parse HEAD)
echo local > input
CODEX_THREAD_ID=parent GIT_INDEX_FILE=$tmp/other expect 0 "$neon" --brief "$tmp/brief.md" --model solver --timeout 0060
wt=$(cat "$TMPDIR/worktree")
test "$wt" != "$repo"
test "$(git rev-parse HEAD)" = "$before"
test "$(cat input)" = local
test ! -e unfinished
test ! -e "$tmp/other"
grep -q '^neon/' <<< "$(git -C "$wt" branch --show-current)"
grep -q candidate "$wt/input"
echo "ok: separate worktree uses committed code and preserves local edits"
grep -q 'Check the parser' "$TMPDIR/solve.args"
for arg in --sandbox --disable-slash-commands solver 60s; do grep -Fxq -- "$arg" "$TMPDIR/solve.args"; done
grep -q 'Done with the parser' "$tmp/out"
grep -q 'UNVERIFIED' "$tmp/out"
grep -q '?? unfinished' "$tmp/out"
echo "ok: model, sandbox, deadline, report and pending work"
SCENARIO=fail expect 3 "$neon" --brief "$tmp/brief.md"
SCENARIO='sleep' expect 124 "$neon" --brief "$tmp/brief.md" --timeout 1
wt=$(cat "$TMPDIR/worktree")
grep -q candidate "$wt/input"
test "$(git -C "$wt" rev-parse HEAD)" = "$before"
echo "ok: failure and timeout preserve work without committing it"
