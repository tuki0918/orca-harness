# Dev coordination reference (verified facts)

Facts change with Orca and the agents: re-check before relying on one (`orca orchestration worker-start --help`).

## Orca
- `worker-start --model <id> --effort <level>`: `--effort` needs `--model`; neither works with `--terminal`. Without them the agent's own default applies. Current model ids: Claude Code model list, Codex `~/.codex/models_cache.json`.
- A worker sees its workspace and the agent's global config only, not a bot's SOUL or MEMORY (verified 2026-12-04). Specs point at the files.
- Each send to a finished worker returns a new dispatch id; use the newest. `send --item` fails while the worker runs. A bot question takes no `--item`.
- Orca appends "Item N is In progress but nothing is running" to wakes that happen anyway; answer by sending the next step or setting the item's status.

## Permissions (owner-approved 2026-12-04)
An implementation request lets Manta give workers task- and worktree-limited permissions: Octo role edits, tests and commits locally; Hammer role reads and verifies without changing tracked files; investigation, design or review-only work makes no edits. Fixes and re-reviews within that scope need no per-step check. Everything in SKILL.md's approval list still needs the owner each time.

## Bot lessons and memory
Where a verified lesson goes (owner decision 2026-12-09): a project-specific fact goes into that project, as a test or lint where possible, else its AGENTS.md or CLAUDE.md, made by the Octo worker in the task diff. A cross-project lesson for a role goes as one dated line in the bot's private `MEMORY.md` (read in every bot chat): Octo for implementation, design and tests; Hammer for quality and review; Jelly for design. Never into pstack. No task history, duplicates, guesses or secrets. Fix a contradicting line only with evidence (`orca bot memory forget --bot <name>` to remove), keep each file short, mention added lines in the report. Workers do not read MEMORY: paste the lines that apply into the spec. A bot's SOUL, role or permissions change only with the owner.

## Measuring
`scripts/usage.py` reads local Claude (`~/.claude/projects/`) and Codex (`~/.codex/sessions/`) logs, offline. Codex totals are cumulative per session, so a window starting mid-session over-counts. Not in logs: money cost, effort actually used, Orca-internal runtime.

## pstack (installed 2026-12-07)
- Install: `claude plugin marketplace add michael-denyer/pstack-claude && claude plugin install pstack@pstack-claude`; Codex: `codex plugin marketplace add michael-denyer/pstack-claude && codex plugin add pstack@pstack-claude`. `setup/install.sh` does both.
- Routing hook off with `session hook: off` in `~/.claude/pstack-models.md` and `~/.codex/pstack-models.md`. Turning it on is a separate owner decision: it pushes poteto-mode (subagents, its own review rounds) into every session.
- Standing bots stay outside pstack (owner 2026-12-09): Octo and Jelly homes have `.claude/settings.json` disabling the plugin (0 pstack skills in a fresh session vs 68). Codex has no per-folder switch, so Hammer's SOUL says not to use it in direct consults. Workers keep pstack.
- About 5.7k always-on tokens per Claude session for skill descriptions; skills load only when used.

## Harness repository (2026-12-09)
- `~/.orca/bots` is a git repo. Tracked: SOUL.md, skills/, per-bot `.claude/settings.json`, `setup/`, `docs/`. Private and untracked: each `MEMORY.md` and `memory/`, and the files Orca writes.
- Tracked files hold no personal names, project names or home paths; `setup/install.sh` checks. Commit changes with a short reason; never revert MEMORY with git (use `orca bot memory forget`). Push needs the owner.
