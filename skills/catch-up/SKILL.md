---
name: catch-up
description: >
  TRIGGER on "catch up", "catchup", "catch me up", "where were we" or "what did I miss":
  recap in under 150 words, or settle or snooze a thread that needs nothing from the user.
  If work is underway, keep working.
---

# catch-up

Get the user back up to speed in under 150 words.

- **Goal:** what are we trying to accomplish, and what does done look like?
- **Progress:** how far along are we, and what has moved since we last spoke, including by other agents?
- **Remaining:** which milestones are left, and what blocks the next one?
- **Recommendation:** what should we do next and why?

Check the current state first. Keep the recap read-only. Report against the goal or
roadmap, not PR by PR.

If you’re already working on a task, send the recap as a progress message and continue
that task in the same turn without waiting for a reply. Respect any pause or stop
request. A recap alone doesn’t start or restart work.

## Settle or snooze instead

If the thread is idle and needs nothing from the user, clear it instead of writing a recap.

- **Settle** it when the evidence is clear that the work is finished or no longer needed: it
  merged, someone else fixed it, or the problem is gone. Don't settle over a question, an open
  PR or unsaved work. If the PR is no longer needed, recap and recommend closing it.
- **Snooze** it when the next step can't happen until a known time. Set the wake time.
- If it's a close call, recap.

In T3 Code, use `t3_thread_organize` as your last tool call. Then say in one or two lines what
you did and why. Elsewhere, say the thread is done or when to come back to it.
