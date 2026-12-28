#!/bin/bash
# Deep, read-only code review through codex exec. See SKILL.md.
# --out must be a new file.
#
#   sol-review.sh (--base REF | --commit SHA | --uncommitted | --files F...)
#                 [-C DIR] [--focus TEXT] [--brief FILE] [--out FILE]
#                 [--model ID] [--effort LEVEL] [--timeout SEC]
#
# Exit: 0 report written, 2 usage, 3 codex missing/failed, 124 timed out.
# Keep it bash 3.2 compatible (macOS /bin/bash).
set -uo pipefail
umask 077
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_COMMON_DIR GIT_OBJECT_DIRECTORY GIT_ALTERNATE_OBJECT_DIRECTORIES GIT_NAMESPACE GIT_PREFIX

usage() { sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//' >&2; exit 2; }

dir=. mode='' target='' focus='' brief='' brief_text='' out='' files=()
model=${SOL_REVIEW_MODEL:-}
effort=${SOL_REVIEW_EFFORT:-xhigh}
limit=${SOL_REVIEW_TIMEOUT:-3600}
while [ $# -gt 0 ]; do
    case "$1" in
    --base|--commit|--uncommitted|--files) [ -z "$mode" ] || usage ;;
    esac
    case "$1" in
    --base|--commit|-C|--focus|--brief|--out|--model|--effort|--timeout) [ -n "${2:-}" ] || usage ;;
    esac
    case "$1" in
    --base) mode=base target=${2:?--base needs a ref}; shift 2 ;;
    --commit) mode=commit target=${2:?--commit needs a sha}; shift 2 ;;
    --uncommitted) mode=uncommitted; shift ;;
    --files)
        mode=files; shift
        while [ $# -gt 0 ] && [ "${1#-}" = "$1" ]; do files+=("$1"); shift; done
        ;;
    -C) dir=${2:?-C needs a dir}; shift 2 ;;
    --focus) focus=${2:?}; shift 2 ;;
    --brief) brief=${2:?}; shift 2 ;;
    --out) out=${2:?}; shift 2 ;;
    --model) model=${2:?}; shift 2 ;;
    --effort) effort=${2:?}; shift 2 ;;
    --timeout) limit=${2:?}; shift 2 ;;
    -h | --help) usage ;;
    *) echo "sol-review: unknown argument: $1" >&2; usage ;;
    esac
done
[ -n "$mode" ] || { echo "sol-review: pick one of --base, --commit, --uncommitted, --files" >&2; usage; }
[ "$mode" != files ] || [ ${#files[@]} -gt 0 ] || { echo "sol-review: --files needs at least one path" >&2; exit 2; }
case "$limit" in '' | *[!0-9]* | ??????????*) usage ;; esac
limit=$((10#$limit))
[ "$limit" -gt 0 ] || usage
case "$effort" in '' | *[!a-zA-Z0-9_-]*) usage ;; esac
if [ -n "$out" ]; then
    case "$out" in /*) ;; *) out=$PWD/$out ;; esac
    if [ -e "$out" ] || [ -L "$out" ] || [ ! -d "$(dirname "$out")" ]; then
        echo "sol-review: --out must be a new file in an existing directory" >&2
        exit 2
    fi
    command -v perl > /dev/null || { echo "sol-review: --out requires Perl" >&2; exit 3; }
fi
command -v codex > /dev/null || { echo "sol-review: codex CLI not found (install Codex and run 'codex login')" >&2; exit 3; }
dir=$(cd "$dir" && pwd -P) || exit 2
if [ -n "$brief" ]; then
    { [ -f "$brief" ] && [ -r "$brief" ]; } || { echo "sol-review: can't read brief $brief" >&2; exit 2; }
    brief_text=$(cat "$brief") || exit 2
fi

case "$mode" in
base)
    git -C "$dir" rev-parse -q --verify --end-of-options "$target^{commit}" > /dev/null ||
        { echo "sol-review: $target is not a commit in $dir" >&2; exit 2; }
    scope="the changes on HEAD since it diverged from $target: \`git diff $target...HEAD\` and \`git log $target..HEAD\`. Exclude uncommitted work."
    ;;
commit)
    git -C "$dir" rev-parse -q --verify --end-of-options "$target^{commit}" > /dev/null ||
        { echo "sol-review: $target is not a commit in $dir" >&2; exit 2; }
    scope="the changes in commit $target: \`git show $target\`."
    ;;
uncommitted) scope="the uncommitted changes: staged (\`git diff --cached\`) and unstaged (\`git diff\`) separately, plus untracked files listed by \`git status --porcelain\`." ;;
files) scope="these files in full (not a diff): ${files[*]}" ;;
esac

work=$(mktemp -d "${TMPDIR:-/tmp}/sol-review.XXXXXX") || exit 3
report=$work/report.md
log=$work/codex.log
prompt=$work/prompt.md

{
    cat << EOF
You are a senior engineer doing a deep code review. Review $scope
Repository: $dir

Read whatever else in the repository you need (callers, tests, configs,
history) to judge the change in context. You are in a read-only sandbox: run
read-only commands only and do not try to modify anything.

Look for real defects: wrong results, crashes, data loss or corruption, race
conditions and ordering bugs, resource leaks, security problems (injection,
secrets, unsafe deserialisation, path traversal, privilege), broken error
handling, broken invariants, backwards-incompatible changes, platform
differences (macOS vs Linux, bash 3.2 vs 5), and missing tests for changed
behaviour. Skip style and nits unless they hide a bug.
EOF
    [ -z "$focus" ] || printf '\nFocus especially on: %s\n' "$focus"
    if [ -n "$brief" ]; then
        printf '\nContext from the author:\n\n%s\n' "$brief_text"
    fi
    cat << 'EOF'

Reply in Markdown with exactly these sections:

## Verdict
One line: ship / ship after fixes / don't ship, and why.

## Findings
Most severe first. For each: `### [critical|high|medium|low] short title`,
then `file:line`, what is wrong, a concrete failure scenario (inputs or state
-> wrong outcome), the fix you suggest, and your confidence (high/medium/low).
Write "None." if you found nothing real.

## Checked and fine
A few lines on what you examined and found sound, so the reader knows the
coverage.
EOF
} > "$prompt" || exit 3

run_timeout() {
    local t=$1 pid w rc flag
    shift
    flag=$(mktemp) || return 1
    set -m                     # background jobs get their own process groups
    # Explicit <&0: a background job otherwise reads /dev/null, not our stdin.
    "$@" <&0 &
    pid=$!
    (sleep "$t" && echo timeout > "$flag" && kill -TERM -- "-$pid" && sleep 10 && kill -KILL -- "-$pid") < /dev/null > /dev/null 2>&1 &
    w=$!
    set +m
    trap 'kill -TERM -- "-$pid" "-$w" 2> /dev/null; rm -f "$flag" "$prompt"; exit 130' INT TERM HUP
    wait "$pid"
    rc=$?
    trap - INT TERM HUP
    kill -- "-$w" 2> /dev/null
    wait "$w" 2> /dev/null
    if [ -s "$flag" ]; then
        kill -KILL -- "-$pid" 2> /dev/null
        rc=124
    fi
    rm -f "$flag"
    return "$rc"
}

echo "sol-review: ${model:-configured model} ($effort) reviewing $dir (log: $log)"
args=(exec --sandbox read-only --ephemeral --color never -C "$dir" -o "$report")
if [ -n "$model" ]; then args+=(-m "$model"); fi
run_timeout "$limit" codex "${args[@]}" -c "model_reasoning_effort=\"$effort\"" - < "$prompt" > "$log" 2>&1
rc=$?
rm -f "$prompt"
if [ "$rc" -eq 124 ]; then
    echo "sol-review: timed out after ${limit}s (log: $log)" >&2
    exit 124
fi
if [ "$rc" -ne 0 ] || [ ! -s "$report" ]; then
    echo "sol-review: no successful report (exit $rc, log: $log)" >&2
    exit 3
fi
if [ -n "$out" ]; then
    part=$(mktemp "$(dirname "$out")/.sol-review.XXXXXXXX") || exit 3
    trap 'rm -f "$part"' EXIT
    if ! cat "$report" > "$part" || ! perl -e 'link $ARGV[0], $ARGV[1] or die "$!\n"' "$part" "$out"; then
        echo "sol-review: cannot create $out (report kept at $report)" >&2
        exit 3
    fi
else
    out=$report
fi
echo "sol-review: done -> $out"
echo
cat "$report"
