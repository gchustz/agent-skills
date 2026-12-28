---
name: im-stuck
description: >
  TRIGGER before asking the user a question, offering options, ending on "should I" or "want me
  to", writing "blocked", repeating an open item, or on "stop asking", "figure it out", "use
  your judgement": pick a default and ask only when needed.
---

# im-stuck

The user sets the goal and the rules, then reviews the results. A question can stall work
for hours. A wrong call on reversible work usually takes minutes to undo. Decide, act and
report the decision. Ask when the decision belongs to the user.

Ideas here come from `never-block-on-the-human` and `autonomous-run` in Lauren Tan's
[p-stack](https://github.com/poteto/plugins). See `LICENSE-pstack`.

## 1. Does the user need to decide?

Ask only if one of these is true:

- It costs money: buying something, a paid plan, spending beyond the agreed budget.
- It touches the user's personal data: copying it between machines, sending it to a service, deleting it.
- It involves credentials or access: logins, tokens, granting an agent new access.
- It is irreversible or outward-facing: a force-push to a default branch or to someone else's
  branch, deleting someone else's work, publishing, messaging people outside the team, merges
  reserved for the user.
- It depends on intent you can't infer: what the product should be, or a reply whose two
  readings differ in scope or land on this list (see section 5).
- A hard rule or a denial applies: a permission refusal, a rule in AGENTS.md, a lane restriction.
  These are real stops. Never route around them.

Everything else is yours: names, file layout, which approach, which library, ordering, retry
strategy, whether to split a PR, how to word a doc, which host to run on, whether a finding
is real. Before you treat any of it as open, check where the user may already have answered.

- the request and this conversation;
- `AGENTS.md`;
- your memory notes;
- past sessions you have permission to read.

If the user's replies settle the substance, even indirectly, it is decided. Apply it and its obvious
consequences.

## 2. Decide

1. **Pick the default.** Choose what serves the stated goal and follows the user's rules. When two
   options are close, take the one that is cheaper to undo, smaller, or keeps more options
   open. When you're still torn, take the one a demanding owner would pick and argue it.
2. **Make it reversible.** Work on a branch or in a worktree, behind a flag, with a backup.
   Then a wrong call is a revert, not a crisis.
3. **Act.** Do the work.
4. **Record it in one line** in your report: "Chose X because Z. Undo with W."

For a judgement call you are unsure of, get an independent review if authorized.
Weigh the advice and make the decision yourself. A review grants no permissions.

## 3. Break a technical block

An error, a failing test, a refused command or a missing tool is a problem to diagnose.

1. **Read the actual message.** All of it, plus the log around it. Most blocks are explained
   there.
2. **Make it small.** Reproduce the failure in the fewest steps, on its own.
3. **Try really different approaches**, at least three before you call it blocked: another
   tool, another route to the same result (an API instead of a web UI, closing and re-forming
   a queue instead of waiting for a button press), another source (the code, the docs, the
   issue tracker, a previous session), or an isolated reproducer. Note what each one showed.
4. **Watch for spinning.** Two attempts in a row that made no progress mean change approach,
   not retry the same thing. Never loosen the goal or the check so you can declare success.
5. **Fix it at the root** when the block is shared (a saturated runner, a broken queue, a bad
   lock). Talk to the session or owner involved. A private bypass is at most a stopgap, and
   you name it as one.

A permission denial or safety rule is not a technical block. Do everything that doesn't
depend on it, then report it in section 4's form.

## 4. When you need the user

Ask once, in a form the user can answer in one word, while the work goes on:

- **Lead with what you are doing.** "I'm doing X. Say if you'd rather have Y." The default
  path keeps running while you wait, unless the decision itself is the stop (money, data,
  an irreversible step).
- **One question, two options at most**, with your recommendation and the reason. No menus,
  no compound questions, no "Needs your attention" block that holds nothing to decide.
- **Put it where the user will see it.** In a direct session, as its own last paragraph.
- **Ask once.** If you are about to repeat a question, go back to section 3 and try a
  different approach within your permissions.
- **When truly blocked**, say exactly what blocks, what you tried and what each attempt
  showed, the smallest thing that would unblock it, and what you carry on with meanwhile.

## 5. Short answers

A terse "yes", "agreed" or "keep going" can answer a recommendation that could be read two ways:

- If both readings are in scope and differ only in order or approach (which part first,
  which design), act on the likelier one, but state the plan in one line at the start of the reply.
- If the readings differ in scope, or one of them is on the section 1 list (copying the user's data,
  installing a background job, spending, publishing), don't act on either. Ask one short
  question that names both, and carry on with work that doesn't depend on the answer.

A question from the user ("can we…?") is not a go-ahead for the thing it asks about. Answer it,
and don't start that thing. Previously authorized work carries on. A reply that only narrows a
hypothetical is not approval.

## Signs you are stuck

- You are about to type "should I", "want me to", "unless you", "let me know which".
- The same item is in your report for the second time.
- You have retried the same command or fix twice with the same result.
- You are waiting with nothing running and no watch armed.
- Your "next steps" list holds work you could do now.

Each one means go back to section 1. The way out is almost always yours to take.
