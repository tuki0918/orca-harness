# Dev coordination reference (facts and decisions)

Facts change with Orca and the agents: re-check before relying on one (`orca orchestration worker-start --help`).

## Orca
- `worker-start --model <id> --effort <level>`: `--effort` needs `--model`; neither works with `--terminal`. Without them the agent's own default applies. Current model ids: Claude Code model list, Codex `~/.codex/models_cache.json`.
- Each send to a finished worker returns a new dispatch id; use the newest. `send --item` fails while the worker runs. A bot question takes no `--item`.
- Orca appends "Item N is In progress but nothing is running" to wakes that happen anyway; answer by sending the next step or setting the item's status.

## Bot lessons and memory (owner decision 2026-12-09)
A project-specific fact goes into the project as playbook.md says (asked on the item first). A cross-project lesson for a role goes as one dated line in the bot's private `MEMORY.md` (read in every bot chat): Octo for implementation, design and tests; Hammer for quality and review; Jelly for design. No task history, duplicates, guesses or secrets. Fix a contradicting line only with evidence (`orca bot memory forget --bot <name> --fact '<its words>'` to remove), keep each file short, mention added lines in the report.

## Measuring
`scripts/usage.py` reads local Claude (`~/.claude/projects/`) and Codex (`~/.codex/sessions/`) logs, offline. Codex totals are cumulative per session, so a window starting mid-session over-counts. Not in logs: money cost, effort actually used, Orca-internal runtime.

## Harness repository
- `~/.orca/bots` is a git repo. Tracked: SOUL.md, skills/, `setup/`, `docs/`. Private and untracked: each `MEMORY.md` and `memory/`, and the files Orca writes.
- Tracked files hold no personal names, project names or home paths; `setup/install.sh` checks. Commit changes with a short reason; never revert MEMORY with git (use `orca bot memory forget`).
