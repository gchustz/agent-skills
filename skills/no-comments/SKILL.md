---
name: no-comments
description: >
  TRIGGER whenever writing code: eliminate code comments.
---

# no-comments

Eliminate code comments. Only these stay:

- Copyright and license headers.
- Shebangs.
- Comments a tool requires, such as a lint suppression.
- Non-obvious behavior forced by an external dependency, platform, vendor, or protocol we cannot reshape.
- Doc comments that define a public API contract.
- Issue or RFC links that explain a constraint code cannot express.

When unsure, delete the comment.

Automatically apply to new code. Only apply to existing code upon explicit instruction.
