---
name: handoff
description: >
  TRIGGER on "handoff", "hand this off", "save state", "I'll continue in a new session",
  past about 200k tokens, before a risky step, or when stopping unfinished. Save the branch
  and record what the next session needs.
argument-hint: "[what the next session should do first]"
---

# handoff

A good handoff lets someone with only the repo carry on without asking.

## Steps

Check the branch, remote and audience before sharing. Without permission to push or post,
skip those steps and give the user a local summary.

1. **Find the repo and branch.** `git rev-parse --show-toplevel`, `git status -sb`. Work on a
   branch, never main. If the work spans repos, hand off each one and link them.
2. **Save the work.** Review the diff and commit only this task's changes, WIP included
   (`git commit -m "WIP: <what>"` is fine on a branch). Don't commit secrets, logs, reports or
   transcripts.
3. **Push if authorized.** Run `git push -u origin HEAD`.
4. **If authorized, comment** on each pending PR or issue. Say what is done, what is
   pending and what to do first. If nothing is pending, open a draft PR for the branch and
   comment the state there.
5. **Tell the user** in two or three lines: the branch, links to the comments, and the one-line
   prompt to start the next session, for example "Continue <repo> on branch <b>".

## Picking up a handoff

Read `git log --oneline -15`, then the open PRs and issues and their latest comments.
