# Setting up the team on a new machine

The team is four Orca bots. Manta (Engineering Manager) plans, delegates and gates the work. Octo, Hammer and Jelly are consultants. The actual code work runs in Orca workers that Manta starts: Claude for implementation (Octo role) and Codex for independent review (Hammer role).

## Requirements
- Orca, with Claude Code and Codex signed in
- git, python3, rsync

## Steps
1. Clone this repository anywhere, for example `~/src/orca-team`.
2. In Orca, create the four bots with exactly these names and agents (see `bots.tsv`):

   | Name | Agent |
   |---|---|
   | Manta — Engineering Manager | claude |
   | Octo — Software Engineer | claude |
   | Hammer — Quality Engineer | codex |
   | Jelly — Product Designer | claude |

3. Check what is missing:
   ```sh
   setup/install.sh
   ```
4. Apply:
   ```sh
   setup/install.sh --apply
   ```
   This installs the pstack plugin for Claude Code and Codex, turns its routing hook off (`config/pstack-models.md`), and copies each bot's `SOUL.md`, `skills/` and `.claude/settings.json` into its Orca folder. Files it replaces are kept as `*.bak.<time>`.
5. Start a new chat for each bot so it loads the new SOUL and settings.

## What is not in this repository
- `MEMORY.md` and `memory/` of each bot. They hold the owner's own preferences, project facts and work history, so they stay on each machine. Orca creates an empty `MEMORY.md` for a new bot.
- `AGENTS.md`, `CLAUDE.md` and `bot.json`. Orca writes them.

## Before publishing changes
`setup/install.sh` also checks that tracked files contain no home paths or email addresses. Put any other words that must never be published (names, project names) one per line in `setup/private-words.local`. That file is not tracked.

## How the team works
See `manta/skills/dev-coordination/SKILL.md` (core rules), `playbook.md` (how a task runs) and `reference.md` (verified facts and decisions).
