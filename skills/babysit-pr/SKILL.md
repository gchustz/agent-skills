---
name: babysit-pr
description: >
  TRIGGER once a Forgejo PR you opened has its first CI and AI review results, and on
  "babysit", "watch", "keep an eye on", "shepherd" a PR: watch it, fix valid major and blocking
  issues within its scope, and return when it is green or closed.
---

# Babysit a PR

1. Watch the PR and monitor for changes.
   Set a timeout on every wait and recheck the PR when it expires.
2. Major and blocking issues that are valid should be fixed. Otherwise, only apply changes if
   they make the code genuinely better. Respect the original scope of the changes.
3. Only when and if the PR is green or closed, return to the user and let them know. If they
   authorized a merge, do it if you can. Use merge trains always, if applicable.
4. Report to the user when done. Use the `im-stuck` skill if you are thinking of returning
   any earlier.
