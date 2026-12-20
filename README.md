# Orca dev team harness

> [!NOTE]
> This is an experimental harness for small personal projects, shared as a record of what one person is trying. It is not a best practice or a recommended setup. Rules, roles and tools change as real tasks show what works.

A small software team that runs on [Orca](https://github.com/stablyai/orca). You give a request to **Manta**, the engineering manager bot. Manta writes acceptance criteria, starts one worker to build the change and a worker on a different kind of agent to review it (by default Claude builds and Codex reviews; the two may be swapped for usage or newer models), and reports back only when the review, tests and criteria all pass.

![How the team works: the owner talks to Manta; Manta starts an Octo-role worker (Claude by default) and a Hammer-role worker (Codex by default, a different agent) in a task worktree and consults the standing bots](docs/architecture.svg)

[日本語版の構成図](docs/architecture.ja.svg)

## Cast and roles

| Who | Kind | Default agent | Does | Does not |
|---|---|---|---|---|
| Owner | person | | Sends requests, makes decisions, approves push, PR, merge and deploy, checks the result in the real app | |
| Manta (Engineering Manager) | standing bot | Claude | Turns a request into acceptance criteria, picks the mode, starts and routes workers, settles disagreements on evidence, reports | Edit product code, design, or answer review findings itself |
| Octo (Software Engineer) | standing bot | Claude | Answers engineering questions from you or Manta in its own chat | Change anything until you allow it |
| Hammer (Quality Engineer) | standing bot | Codex | Answers quality and review questions in its own chat | Change anything until you allow it |
| Jelly (Product Designer) | standing bot | Claude | Answers UI/UX questions, only for tasks with a user interface | Edit code or start workers |
| Octo role | worker (one per task) | Claude (follows the Octo bot) | Investigates, designs, implements, tests, commits locally, answers every review finding with a fix or evidence | Approve its own work; push or open PRs without approval |
| Hammer role | worker (one per review) | Codex (follows the Hammer bot; always a different agent from the Octo role) | Reviews design and code independently, verifies claims, gives a verdict | Edit tracked files |

Standing bots keep their own chat and memory. Workers start fresh for each task in a separate worktree and get their context from a spec and `.orca-team/handoff.md`. They do not inherit a bot's memory. Their agent follows the bot's: when Manta starts a worker, it reads the Octo or Hammer bot's current agent.

The agents above are defaults. Change any bot's agent in Orca when usage or newer models call for it; workers follow. The one fixed rule is that the Octo-role and Hammer-role workers run on different kinds of agent, so the review stays independent: if both bots use the same agent, the Hammer role takes another one.

## How a task runs

1. Manta writes the acceptance criteria and picks a mode by risk.

   | Mode | For | Design review | Code review rounds |
   |---|---|---|---|
   | Quick | small, low-risk changes | none | 0, or 1 (max 2) when Manta names a risk |
   | Standard | normal features and bug fixes | up to 2 | up to 3 |
   | Strict | auth, data integrity, concurrency, security, large design changes | up to 3 | up to 5 |

2. The Octo-role worker builds the change and commits it on a task branch. The Hammer-role worker reviews that commit and answers APPROVED, CHANGES_REQUESTED, DISCUSSION_REQUIRED or BLOCKED.
3. Findings go back to the Octo-role worker, which fixes them or rebuts them with evidence. Over the round limit, or with no progress, Manta stops and asks you.
4. Done only when the required tests and build pass, the acceptance criteria are met, and, where the mode calls for a review, Hammer approved the latest commit. Push, PR, merge, deploy and external posts each need your approval.

Details: `manta/skills/dev-coordination/` (`SKILL.md` rules, `playbook.md` steps, `reference.md` verified facts and decisions).

## Repository layout

| Path | Contents |
|---|---|
| `*/SOUL.md` | Each bot's role and limits |
| `manta/skills/dev-coordination/` | The team process, worker spec template, measuring script |
| `setup/` | Install on a new machine: `setup/README.md` |
| `docs/` | Diagrams |

Not tracked: each bot's `MEMORY.md` and `memory/` (the owner's preferences, verified lessons, project facts and work history stay on each machine), and the files Orca writes (`AGENTS.md`, `CLAUDE.md`, `bot.json`).

## Audits

Ways to check that the harness still does what it should. Run them after changing a SOUL, the process or the tools, and after each real task.

| Check | How | Status |
|---|---|---|
| Setup and privacy | `setup/install.sh` reports missing tools, bot files that differ, and private text (home paths, emails, words in `setup/private-words.local`) in tracked files | in use |
| Cost per task | `python3 manta/skills/dev-coordination/scripts/usage.py --since <UTC ISO time> --path <worktree> --path ~/.orca/bots/manta` gives time, calls and tokens per agent from local logs | in use |
| Before and after a process change | Compare the next real task with the previous one: wall time, tokens, review rounds, findings, owner interventions | in use |
| Prompt and harness lint | `claude -p '/doctor prompt-audit'` and `claude -p '/claude-api harness-audit'` from the repo root; both run headless and print a report | tried once |

## References

- [Unhobbling agent harnesses](https://claude.dev/blog/unhobbling-agent-harnesses/): why to remove step-by-step scripts, emphasis words and per-step reviews for newer models, and to give goals, completion criteria and real budgets instead. The worker spec template follows it.
- [Orca](https://github.com/stablyai/orca): bots, workers, worktrees and items.

## License

MIT. See `LICENSE`.
