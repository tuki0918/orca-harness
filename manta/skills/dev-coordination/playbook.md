# Dev coordination playbook

## Run a task
1. Pick the chat. Home Chat takes requests, questions and decisions, and Quick tasks. A Standard or Strict task gets its own Manta chat, one per deliverable (not per project), started without asking (`orca orchestration send --to 'bot:Manta — Engineering Manager' --chat new --type handoff --subject '<work in plain words>' --body-file <request>`); its item, worktree and workers stay there. Long Manta chats were the largest token cost so far, and project knowledge belongs in the repository, not in a chat.
2. Write the AC and add one item (`orca bot item add --title '<work in plain words>' --done-means '<AC>'`). Comment the mode and one line of reason.
3. `orca repo list` and `orca worktree ps --since 7d`; never touch unrelated workspaces.
4. Start the Octo-role worker in a new worktree (`orca orchestration worker-start --item <n> --worktree new-child --repo <project> --agent <Octo bot's agent> --model <id> --effort <level> --spec-file <spec>`). Its first step renames the branch to a type prefix without the user id (`git branch -m feat/<name>`).
5. The Octo-role worker builds, commits on the task branch (never main) and reports the commit. When the mode calls for a review, start a fresh Hammer-role worker for each change set to review base..commit.
6. Send every finding back to the Octo-role worker. Judge disagreements on spec, code and test evidence. The same defect class twice: ask for the invariant and one fix that covers every path.
7. When the gates pass, write the final report and close the item.

Ask the standing bots only at real decision points (a trade-off, a disagreement, a quality risk, a UI question for Jelly). Their answers come as mail; save the full text for workers with `orca orchestration inbox --limit 1 --full > <worktree>/.orca-team/<name>.md`.

## Continue earlier work
When the owner asks to change finished work ("fix A" after A, then B):
1. Find A by the owner's words: `orca bot item list --all`, then `orca bot item show <n>` for its AC, decisions, worktree, branch and workers. If more than one could match, ask with their names.
2. Add a new item for the change, in its own chat by the rule above, and link A's item in its description. Leave other tasks' worktrees alone.
3. Not merged: continue on A's worktree and branch; the worker first checks for uncommitted changes. Merged or the worktree is gone: branch from the current default branch.
4. Small change soon after: reopen A's Octo-role worker (`send --to dispatch:<newest id>`). Larger change or a long worker context: start a fresh worker on the same worktree with the item and diff as context. Review as usual.

## Worker spec
Give the goal, the reason, the completion criteria and the budget. Prescribe steps only where order matters, and say why. No emphasis words and no "double-check" instructions.
```
Role: <Octo role (build) | Hammer role (independent review)> in Manta's team. Read ~/.orca/bots/<octo-software-engineer|hammer-quality-engineer>/SOUL.md. Lessons and project facts: <relevant lines from that bot's MEMORY.md, pasted>.
Goal: <one or two sentences>. Why: <user value>.
Done when: <AC>; <checks that must pass>.
Budget: about <N> minutes; review round <k> of <max>. If it will not fit, report what is left.
Scope: <edit, test, local commit | read and verify only> in this worktree. Push, PR, merge, deploy, external posts and destructive operations need the owner: stop and report. No subagents: Manta starts extra workers, and Hammer is the independent reviewer.
Inputs: .orca-team/handoff.md. Report to .orca-team/<file>.md, then worker_done.
Working rules: SKILL.md "Working rules" in short, the ones that apply to this step.
```
Hammer answers APPROVED, CHANGES_REQUESTED, DISCUSSION_REQUIRED or BLOCKED for a named commit, with severity, file:line, reason, repro and suggested fix for each finding.

## Notes
- `.orca-team/` in the worktree holds handoff.md and review files; it is excluded from git via `.git/info/exclude`.
- Owner said "no commits": freeze each review target as `.orca-team/impl-N.diff` against base with its sha256; Hammer confirms the tree matches before reviewing.
- Small owner tweaks during acceptance (wording, labels, layout): the Octo-role worker applies them as they come; one Hammer check covers them all when the owner is done. Behavior, data or permission changes get their own review.
- Start a fresh worker when its context is large or the change set is new; reuse it (`send --to dispatch:<newest id>`) for the next step of the same change.
- Hammer makes isolated copies with `mktemp -d` outside the worktree; copies inside it are picked up by test runners.
- If the owner instructs a worker directly, treat its edits as owner-requested and have another Hammer-role worker review them.
- The owner does real-app acceptance; give a short list of what to check.
- After push or PR approval, the worker that opens the PR owns it until it is ready to merge.

## Final report (Japanese, short)
What changed, decisions, files, findings and answers, tests, review rounds, remaining risk, worktree and branch, what the owner must decide. Add one metrics line from `python3 skills/dev-coordination/scripts/usage.py --since <start> --path <worktree> --path ~/.orca/bots/manta`; write "unavailable" for anything not measured. Place verified lessons per reference.md (project facts into the project, role lessons into the bots' MEMORY).

Keep project knowledge out of chats and `.orca-team/` (untracked, gone with the worktree). When a task turns up something the next person must know, ask the owner on the item whether to keep it, with a suggested place: a rule to enforce as a test or lint (most reliable); a reason or decision as a few lines in a short record in the repo (e.g. `docs/decisions.md`); a note for agents in AGENTS.md. On yes, the Octo-role worker adds it in the task diff and it is reviewed with the rest. Keep only what the next person needs, not history or review back-and-forth.
