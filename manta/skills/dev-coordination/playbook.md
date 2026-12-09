# Dev coordination playbook

## Run a task
1. A new request in a long chat: start a fresh Manta chat for it (`orca orchestration send --to 'bot:Manta — Engineering Manager' --chat new --type handoff --subject '<task>' --body-file <request>`) and run the task there. Long Manta chats were the largest token cost so far.
2. Write the AC and add one item (`orca bot item add --title '<work in plain words>' --done-means '<AC>'`). Comment the mode and one line of reason.
3. `orca repo list` and `orca worktree ps --since 7d`; never touch unrelated workspaces.
4. Start the Octo-role worker in a new worktree (`orca orchestration worker-start --item <n> --worktree new-child --repo <project> --agent claude --model <id> --effort <level> --spec-file <spec>`). Its first step renames the branch to a type prefix without the user id (`git branch -m feat/<name>`).
5. The Octo-role worker builds, commits on the task branch (never main) and reports the commit. Start a fresh Hammer-role worker for each change set to review base..commit.
6. Send every finding back to the Octo-role worker. Judge disagreements on spec, code and test evidence. The same defect class twice: ask for the invariant and one fix that covers every path.
7. When the gates pass, write the final report and close the item.

Ask the standing bots only at real decision points (a trade-off, a disagreement, a quality risk, a UI question for Jelly). Their answers come as mail; save the full text for workers with `orca orchestration inbox --limit 1 --full > <worktree>/.orca-team/<name>.md`.

## Worker spec
Give the goal, the reason, the completion criteria and the budget. Prescribe steps only where order matters, and say why. No emphasis words and no "double-check" instructions.
```
Role: <Octo role (build) | Hammer role (independent review)> in Manta's team. Read ~/.orca/bots/<octo-software-engineer|hammer-quality-engineer>/SOUL.md. Lessons and project facts: <relevant lines from that bot's MEMORY.md, pasted>.
Goal: <one or two sentences>. Why: <user value>.
Done when: <AC>; <checks that must pass>.
Budget: about <N> minutes; review round <k> of <max>. If it will not fit, report what is left.
Scope: <edit, test, local commit | read and verify only> in this worktree. Push, PR, merge, deploy, external posts and destructive operations need the owner: stop and report. No subagents: Manta starts extra workers, and Hammer is the independent reviewer.
Inputs: .orca-team/handoff.md. Report to .orca-team/<file>.md, then worker_done.
pstack skills that may help: <e.g. pstack:tdd for regression tests, pstack:blast-radius for impact>.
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
