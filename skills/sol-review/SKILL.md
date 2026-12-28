---
name: sol-review
description: >
  TRIGGER on "sol review", "deep review", "codex review", "second opinion" or before
  a risky change to concurrency, migrations or persistence. Use Codex for a read-only
  review of a branch, commit, working tree or files.
---

# sol-review

Use a separate Codex review when the user authorizes sharing the code with that reviewer.
If you are already the requested reviewer, review the code directly.

## Run it

Use a trusted Git repository and a configured Codex CLI. For Sol specifically, set
`SOL_REVIEW_MODEL` to the Sol ID available to your account or pass `--model ID`.
If the user requested a specific model, verify it is available before proceeding.
Otherwise the script uses the CLI's configured model.

Choose one scope per invocation.

```bash
R=~/.agents/skills/sol-review/sol-review.sh
"$R" --base main
"$R" --base origin/main -C ./project --focus "the new message parser"
"$R" --commit HEAD
"$R" --uncommitted
"$R" --files src/a.rs src/b.rs
"$R" --base main --brief brief.md --out review.md
```

- `--base` compares committed work since the common ancestor. `--uncommitted` includes
  staged, unstaged and untracked files. Check what is in scope before running it.
- In a brief, describe the goal, invariants, risky cases and checks already run.
  Leave out secrets. The reviewer reads the repository itself.
- `--effort` defaults to `xhigh` and `--timeout` to 3600 seconds. Use an effort supported
  by the selected model. Avoid repeating expensive reviews of the same revision.
- The script runs `codex exec --sandbox read-only --ephemeral`. It prints the report
  and keeps the report and log in a private temporary directory. Treat both as private.
  `--out` also copies the report to a new file using Perl. Existing paths are refused.

## After the review

1. Read the verdict and findings. Each finding should include a location, failure
   scenario, suggested fix and confidence.
2. Check each claim against the code. Explain any disagreement. When fixes are in
   scope, reproduce the issue and test the correction.
3. Report what the reviewer checked and what changed. Share the report only with
   authorized readers.

Exit codes are `0` for a report, `2` for invalid arguments, `3` for a failed run or
report write, and `124` for a timeout. On an account or quota error, stop and report it.
