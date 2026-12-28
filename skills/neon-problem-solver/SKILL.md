---
name: neon-problem-solver
description: >
  TRIGGER on "ask neon", "offload to agy" or an authorized request to delegate a
  self-contained coding problem with a clear check. Run Antigravity in a separate Git
  worktree and inspect the result.
---

# neon-problem-solver

Use this for a bounded change with a failing test, benchmark or reproducer. The
Antigravity CLI (`agy`) can edit files and run commands. Use a trusted repository and
get permission to send the brief and project context to the selected provider.
The worktree shares Git history, refs and configuration with the original repository.

## Run it

Use the caller's configured `agy` login. For Neon specifically, set `NEON_MODEL` to
the Neon ID available to that account or pass `--model ID`. If a particular model
was requested, verify it before starting. Otherwise `agy` uses its configured model.

Write a brief with the goal, the exact check for success, the permitted files and
the commands to avoid. Keep sensitive material out of it. The prompt goes to
`agy -p` as a command-line argument.

```bash
N=~/.agents/skills/neon-problem-solver/neon-solve.sh
"$N" --brief brief.md -C ./project
"$N" --brief brief.md -C . --base origin/main --timeout 3600
```

The script creates a branch from the selected commit, defaulting to `HEAD`.
It leaves your pending edits in the original checkout. The run directory under
`~/.local/share/neon-solve` holds the worktree, report and log. To choose another
location outside the repository, set `NEON_WORK_DIR`.

The runner requests `agy --sandbox` and leaves permission decisions to the CLI.
If a check needs an unavailable permission, record the missing check. Never treat
a successful exit alone as proof that the task is complete.

## Check the result

1. Read the report, diff and status. Inspect untracked files separately. Work left
   unfinished stays in the worktree, including after a timeout.
2. Review the commits. A missing or empty `Verified:` line or `Verified: none` means
   the commit is unverified. Rerun the check yourself before using any change.
3. Bring only accepted changes into your branch. Preserve the worktree until all work
   worth keeping is saved. Then remove that worktree and its branch when authorized.
   Keep reports and logs out of Git.

The timeout defaults to 1800 seconds. Exit codes are `0` for a finished run, `2` for
invalid arguments, `3` for failure and `124` for timeout.
