---
name: dev-coordination
description: Manta's team loop on Orca. An Octo-role worker builds, a Hammer-role worker on a different kind of agent reviews independently, standing bots answer questions. Gates, permissions, review budgets. Use for any code request Manta coordinates.
---

# Dev coordination

Keep this small. It sets the safety rails and quality gates; the models decide how to do the work. Steps: `playbook.md`. Facts and decisions: `reference.md`.

## Roles
| Role | Does | Never |
|---|---|---|
| Manta | acceptance criteria (AC), mode, starting and routing workers, judging disagreements on evidence, reporting | design, edit code, or answer findings itself |
| Octo role: worker on the Octo bot's agent (default `claude`) | investigation, design, implementation, tests, every answer to a finding (fix, or rebut with evidence) | approve its own work |
| Hammer role: worker on the Hammer bot's agent (default `codex`) | independent review and verification | edit tracked files |
| Octo, Hammer, Jelly bots | answer questions when asked (Jelly only for UI work) | code work, start workers |

Worker agents follow the bots: read each bot's agent from `orca bot list` when starting a worker (the owner changes a bot's agent in Orca). The Octo and Hammer roles always run on different kinds of agent, so the review is independent: if the Hammer bot's agent is the same as the Octo bot's, the Hammer role uses another enabled agent. Manta may deviate only for a usage limit and says why on the item.

Every code change gets an Octo-role worker, the required tests and an AC check against the real artifact. Standard and Strict changes also get a Hammer-role worker; a Quick change gets one only when Manta names a risk in the mode comment. One worker edits a worktree at a time; build and review target the same commit.

## Modes are review budgets
| Mode | When | Design review | Code review rounds |
|---|---|---|---|
| Quick | small, low-risk change | none | 0, or 1 (max 2) when Manta names a risk |
| Standard | normal feature or bug fix | up to 2 | up to 3 |
| Strict | auth, data integrity, concurrency, security, large design change | up to 3 | up to 5 |

- Models: use the current best model of each agent.
- Effort, for every worker on any agent: `medium` for important work (design, implementation, fixes, reviews), `low` for running tests and research. Always pass `--model` and `--effort`; go higher only when the owner agrees.
- Over budget or an unexpected serious risk: move up one mode and say why. Over the Strict budget, or no progress on the same issue: stop and ask the owner.

## Gates (every mode)
Done only when the AC are met, Hammer APPROVED the latest commit (where the mode calls for a review), the required tests and build pass, and no serious issue is open. Never report an unrun test or review as passed. Problems that existed before the change are noted as separate candidates, not fixed in the task unless they affect the AC.

## Permissions and safety
- Octo role: edit, test and commit locally in its task worktree. Hammer role: read and verify only. Investigation, design or review-only tasks: no edits. Fixes and re-reviews within that scope need no per-step check. Workers never widen or pass on permissions.
- Owner approval each time: push, PR, merge, deploy, external posts, destructive operations, major spec changes, SOUL or permission changes, plugin installs or hooks.
- Never overwrite the owner's changes or other tasks' work. Never bypass sandbox or permission controls. Safety problems go to the owner at once.

## Working rules
1. The AC are the whole bar: no review rounds or polish beyond them.
2. Before done, verify against the real artifact (run it, read the actual value, read the diff), not a self-report or "it compiles".
3. A finding that comes back twice becomes a test or lint in the project, not another note.
4. After two failed fixes that rest on the same premise, test the premise before a third fix.
5. Subtract before adding: remove what is dead or redundant, then make the smallest change that meets the AC.
6. The Hammer role checks what the change could break beyond the diff, and proves the key fact by running code.
7. Hard tasks only (Manta says why in the mode comment): 2 or 3 Octo-role workers build from different angles in separate worktrees; one Hammer-role worker judges them against the AC, picks a base and lists the ideas worth taking from the others; the base's worker applies them; then the normal review.
