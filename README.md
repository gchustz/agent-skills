# Agent skills

These are the instructions I use for recurring work with coding agents. Pick the ones that fit your workflow. Each folder contains a `SKILL.md` with the trigger and instructions, plus any scripts it needs.

## Start with one skill

Try [catch-up](skills/catch-up/SKILL.md) on a project you know. Ask "Where were we?" and check the answer against the current branch. The agent should give you the goal, progress, remaining work and a recommendation in under 150 words.

Ask during a task and the agent should send a progress update, then continue the task in the same turn. Ask in an idle thread and you should get just the recap. If you ask the agent to pause, it should stay paused. In T3 Code, a thread whose work is finished is settled with a one-line reason instead of a recap.

If your agent reads `~/.agents/skills`, run this from the repository root. The command stops if you already have a copy or link named `catch-up`.

```sh
mkdir -p "$HOME/.agents/skills" &&
  mkdir "$HOME/.agents/skills/catch-up" &&
  cp skills/catch-up/SKILL.md "$HOME/.agents/skills/catch-up/"
```

For other skills, copy the entire folder. Keep the scripts, data files and license notices together. If you install elsewhere, adjust the paths in `laptop-use`, `unslop`, `neon-problem-solver` and `sol-review`.

## Skills

| Skill | What it does |
| --- | --- |
| [catch-up](skills/catch-up/SKILL.md) | Gives a read-only recap and keeps work in progress moving. In T3 Code, settles or snoozes a thread that needs nothing from you. |
| [handoff](skills/handoff/SKILL.md) | Saves work on a branch and records what the next session should do. It can push and post updates with permission. |
| [im-stuck](skills/im-stuck/SKILL.md) | Helps an agent decide when to keep trying and when to ask for a decision. |
| [babysit-pr](skills/babysit-pr/SKILL.md) | Follows a Forgejo pull request through checks and review. Can change code. Uses `im-stuck`. |
| [council](skills/council/SKILL.md) | Asks one model per provider to review the same work independently. For example, ask GPT, Claude and Gemini to score a design. |
| [playbook](skills/playbook/SKILL.md) | Use [develop](skills/playbook/develop.md) to define success before building and verify the result, [hillclimb](skills/playbook/hillclimb.md) to improve a metric through experiments or [write-skill](skills/playbook/write-skill.md) to define or revise a skill. |
| [neon-problem-solver](skills/neon-problem-solver/SKILL.md) | Runs Antigravity in a separate Git worktree and reports the changes and remaining checks. |
| [sol-review](skills/sol-review/SKILL.md) | Runs a read-only Codex review of a branch, commit, working tree or selected files. |
| [laptop-use](skills/laptop-use/SKILL.md) | Checks power before heavy jobs and keeps interactive tests off your desktop. Includes a macOS and Linux battery script. |
| [writing](skills/writing/SKILL.md) | Drafts concise answers and documents. Install `unslop` with it for the editing pass. |
| [unslop](skills/unslop/SKILL.md) | Flags stock phrases and vague claims in a draft. Includes a Bash scanner and editable patterns. |
| [show-me](skills/show-me/SKILL.md) | Presents reports and visuals using T3 Code, local files or a private browser link. |
| [no-comments](skills/no-comments/SKILL.md) | Limits comments in new code while keeping required notices and explanations of external constraints. |
| [no-md-files](skills/no-md-files/SKILL.md) | Keeps Markdown for readers and discourages agent status files. |

## Using the model runners

The two runners use your configured `agy` or `codex` CLI. Select the model with `--model ID`, `NEON_MODEL` or `SOL_REVIEW_MODEL`. Without a selection, the CLI chooses its configured model. Check that you can share the code and brief with that provider before running either command.

Neon can edit files and run commands. Its worktree shares Git history and configuration with your checkout. Sol requests read-only access and an ephemeral session. Keep the resulting reports and logs private.

## Try the scripts locally

```sh
printf '%s\n' 'We should leverage the cache.' | skills/unslop/slopscan.sh
skills/laptop-use/battery.sh status
```

The scanner exits with `0` for no matches, `1` for a match and `2` for an error. The example should flag `leverage`. All four test suites run offline. The runner tests use stand-ins for both CLIs.

```sh
skills/unslop/test_slopscan.sh
skills/laptop-use/test_battery.sh
skills/playbook/test_playbooks.sh
tests/test_agent_wrappers.sh
```

## Credits

[Lauren Tan's p-stack](https://github.com/poteto/plugins) informed `im-stuck` and supplied material for `no-comments` and `unslop`. Each of those folders includes the p-stack MIT notice. The settle step in `catch-up` is based on [Theo Browne's tstack](https://github.com/t3dotgg/tstack).
