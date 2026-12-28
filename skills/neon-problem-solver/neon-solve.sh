#!/bin/bash
# Hand a coding/optimisation problem to a model through the Antigravity
# CLI (`agy -p`), in a fresh git worktree of the repo. See SKILL.md.
#
#   neon-solve.sh --brief FILE [-C DIR] [--base REF] [--model ID]
#                 [--timeout SEC]
#
# Exit: 0 finished, 2 usage, 3 agy missing/failed, 124 timed out.
# Keep it bash 3.2 compatible (macOS /bin/bash).
set -uo pipefail
umask 077
# Git variables inherited from a hook or wrapper would point git (ours and
# Neon's) at the caller's checkout or index instead of the worktree.
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_COMMON_DIR GIT_OBJECT_DIRECTORY GIT_ALTERNATE_OBJECT_DIRECTORIES GIT_NAMESPACE GIT_PREFIX

usage() { sed -n '2,8p' "$0" | sed 's/^# \{0,1\}//' >&2; exit 2; }

dir=. base=HEAD brief=''
model=${NEON_MODEL:-}
limit=${NEON_TIMEOUT:-1800}
while [ $# -gt 0 ]; do
    case "$1" in
    --brief|-C|--base|--model|--timeout) [ -n "${2:-}" ] || usage ;;
    esac
    case "$1" in
    --brief) brief=${2:?--brief needs a file}; shift 2 ;;
    -C) dir=${2:?-C needs a dir}; shift 2 ;;
    --base) base=${2:?--base needs a ref}; shift 2 ;;
    --model) model=${2:?}; shift 2 ;;
    --timeout) limit=${2:?}; shift 2 ;;
    -h | --help) usage ;;
    *) echo "neon-solve: unknown argument: $1" >&2; usage ;;
    esac
done
[ -n "$brief" ] || { echo "neon-solve: --brief FILE is required" >&2; usage; }
{ [ -f "$brief" ] && [ -r "$brief" ]; } || { echo "neon-solve: can't read brief $brief" >&2; exit 2; }
brief_text=$(cat "$brief") && [ -n "$brief_text" ] || { echo "neon-solve: brief $brief is empty or unreadable" >&2; exit 2; }
case "$limit" in '' | *[!0-9]* | ??????????*) usage ;; esac
limit=$((10#$limit))
[ "$limit" -gt 0 ] || usage
command -v agy > /dev/null || { echo "neon-solve: agy (Antigravity CLI) not found" >&2; exit 3; }
repo=$(git -C "$dir" rev-parse --show-toplevel 2> /dev/null) ||
    { echo "neon-solve: $dir is not in a git repository" >&2; exit 2; }
base_sha=$(git -C "$repo" rev-parse -q --verify --end-of-options "$base^{commit}") ||
    { echo "neon-solve: $base is not a commit in $repo" >&2; exit 2; }
if [ "$base" = HEAD ] && [ -n "$(git -C "$repo" status --porcelain --untracked-files=no)" ]; then
    echo "neon-solve: uncommitted changes in $repo are not in the worktree" >&2
fi
root=${NEON_WORK_DIR:-$HOME/.local/share/neon-solve}
mkdir -p "$root" || exit 3
root=$(cd "$root" && pwd -P) || exit 3
case "$root/" in "$repo/"*) echo "neon-solve: choose NEON_WORK_DIR outside the repository" >&2; exit 2 ;; esac
run=$(mktemp -d "$root/run.XXXXXXXX") || exit 3
branch=neon/${run##*/}
wt=$run/worktree
report=$run/report.md
log=$run/agy.log
git -C "$repo" -c core.hooksPath=/dev/null worktree add -q -b "$branch" "$wt" "$base_sha" || exit 3
wt_gitdir=$(git -C "$wt" rev-parse --absolute-git-dir) || exit 3

start_epoch=$(date +%s)
end_epoch=$((start_epoch + limit))
margin=$((limit * 15 / 100)); [ "$margin" -gt 1800 ] && margin=1800
wrap_epoch=$((end_epoch - margin))
fmt_time() { date -r "$1" '+%H:%M %Z' 2> /dev/null || date -d "@$1" '+%H:%M %Z'; }
end_at=$(fmt_time "$end_epoch") wrap_at=$(fmt_time "$wrap_epoch")

prompt=$(
    cat << EOF
Working instructions
- You are working in a git worktree at $wt on branch $branch. Stay inside
  it: don't edit files elsewhere, push, or change git remotes or config.
- Verify with the check the brief gives. Keep commands small and bounded;
  don't run anything the brief rules out.
- **Deadline.** You will be stopped at $end_at (check the time with \`date\`).
  From $wrap_at on, start no new work. Report any changes you have not verified.
- Commit only verified work in scope, when allowed. End each commit message with
  Verified: <the checks you ran on this commit and their results>
  If a check or commit needs permission you lack, leave the edits in place
  and explain what is still needed. Keep logs, briefs and generated files out of git.
- Finish with a short report (under 250 words): what you changed and why,
  the exact commands you ran to verify and their results, and anything left
  unsolved or risky.

Brief
$brief_text
EOF
)

while IFS= read -r key; do
    case "$key" in CLAUDECODE | CLAUDE_CODE_* | CODEX_THREAD_* | CODEX_SESSION_*) unset "$key" ;; esac
done < <(compgen -e)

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
    trap 'kill -TERM -- "-$pid" "-$w" 2> /dev/null; rm -f "$flag"; exit 130' INT TERM HUP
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

echo "neon-solve: ${model:-configured model} working in $wt (branch $branch)"
echo "neon-solve: report -> $report (log: $log)"
cd "$wt" || exit 3
gw() {
    git -C "$wt" --git-dir="$wt_gitdir" --work-tree="$wt" -c core.hooksPath=/dev/null -c core.fsmonitor=false \
        -c diff.ignoreSubmodules=all -c status.submoduleSummary=false -c submodule.recurse=false "$@"
}
args=(--sandbox --disable-slash-commands --print-timeout "${limit}s" --settings '{"allowNonWorkspaceAccess":false}')
if [ -n "$model" ]; then args+=(--model "$model"); fi
run_timeout "$limit" agy "${args[@]}" -p "$prompt" < /dev/null > "$report" 2> "$log"
rc=$?

if [ "$rc" -eq 124 ]; then
    echo "neon-solve: timed out after ${limit}s. Partial work remains in $wt" >&2
elif [ "$rc" -ne 0 ]; then
    echo "neon-solve: agy exited $rc (log: $log)" >&2
fi
[ -s "$report" ] && cat "$report"
echo
echo "== worktree $wt (branch $branch), base $base_sha"
gw diff --no-ext-diff --stat --ignore-submodules=all "$base_sha" -- || exit 3
gw log --oneline "$base_sha"..HEAD -- || exit 3
echo "== pending edits and new files"
gw status --short --untracked-files=all --ignore-submodules=all || exit 3
unverified=''
for c in $(gw rev-list --first-parent --reverse "$base_sha"..HEAD -- 2> /dev/null); do
    v=$(gw log -1 --format=%B "$c" | grep -i '^[[:space:]]*verified[[:space:]]*:' | tail -1 |
        sed 's/^[^:]*://' | tr -d '[:space:]' | tr '[:upper:]' '[:lower:]')
    case "$v" in '' | none*) unverified="$unverified $(gw rev-parse --short "$c")" ;; esac
done
[ -n "$unverified" ] && echo "neon-solve: UNVERIFIED commits (no Verified: line, or Verified: none):$unverified"
case "$rc" in 0) exit 0 ;; 124) exit 124 ;; *) exit 3 ;; esac
