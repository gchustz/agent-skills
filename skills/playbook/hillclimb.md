# hillclimb

Improve one measurable thing toward a target, one change at a time. A one-off fix is not a hillclimb.

1. Name the metric, the direction that counts as better, the target, and what must not get worse.
2. Build one command that prints the metric for the real case, not a stand-in, on the same machine every time. If the metric is a judgement, name the judge and the reference it scores against.
3. Show that the command tells a known better from a known worse. Then freeze it.
4. Measure the baseline. Measure it again to learn the noise.
5. Keep a log in an approved issue or locally. Record the idea, change, before and after measurements, and decision for each attempt. Read it before each experiment.
6. Try one idea, make one change and measure again. Keep the change only if the metric moves past the noise and nothing else got worse. Otherwise undo just that experiment. Make one commit per kept change.
7. On a plateau, try a different kind of idea before calling the hill climbed.
8. Stop at the target, or when the ideas left are not worth their cost. Never move the target to meet it.
9. Lock the gain with a check that fails when the metric slips back.

- A win is a measurement, never a reading of the code.
- Correctness and simplicity outrank the number.
- Attempts can be delegated. The measurement and the log cannot.

Report the baseline and the final number, the attempts kept and reverted, each kept change in one line, and the best idea not yet tried.
