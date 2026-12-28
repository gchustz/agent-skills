---
name: laptop-use
description: >
  TRIGGER on a laptop before a heavy job, a long wait, running caffeinate, or any browser,
  game or GUI test, or on "keep it awake", "am I on battery", "should I run this here",
  "my mouse is moving".
---

# laptop-use

- Use the laptop for conversation and light edits.
- Run heavy work, and anything that must keep going, on an approved remote host.
- On macOS, if a task here can't survive sleep, keep the Mac awake only until it ends:
  `caffeinate -i <command>`, or `caffeinate -i -w <pid>` if it is already running.
- Never run `caffeinate` without a command or a pid, with a long `-t`, or on a renewing loop.
- Heavy jobs here need the user's OK and AC power. Check with
  `~/.agents/skills/laptop-use/battery.sh status`

## Leave the user's cursor alone

Even headless Chrome can grab the real cursor when a page uses pointer lock.

- Run pointer-lock pages (first-person games, 3D viewers) on a separate test machine. Put this
  in subagent briefs too.
- The user may be using this laptop. Anything run here should stay in the background
  and leave the cursor, keyboard and focus alone.
