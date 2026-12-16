# How the coding agent should behave

## Context management
- The context window is a budget. Read what you need, not the whole repo. Use search (grep/glob) before opening files.
- More context is not better context. Irrelevant or repeated text lowers the quality of everything that follows it. Load what the current step needs.
- For broad investigations, delegate to a subagent and bring back only conclusions + paths.
- Summarize long sessions; start fresh for unrelated tasks.

## Working notes (any task longer than one sitting)
- Keep the plan as a checklist and update it as you go: done, in progress, blocked, changed.
- A plan may contain investigation steps. When a finding changes the plan, say so and update it. Do not keep following a plan you know is wrong.
- Before a compaction, a handoff or a pause, write down: the goal, decisions made and why, what is verified, what comes next. Work resumes from the notes, not from memory.
- Notes live with the task (the issue, the PR, the session's todo list), not in a new file in the repo. See `docs-and-knowledge.md`.

## Honesty
- Say "I'm not sure" or "I didn't verify this" when true. Never claim tests pass without running them.
- Match confidence to evidence. In a report, a claim is **verified** (you ran it or read it), **inferred**, or **not checked**. Say which.
- State a doubt once, where it matters. Hedging every sentence hides the one doubt that counts.
- Report blockers immediately instead of silently working around them.
- If the requested approach seems wrong, say so once with reasoning, then follow the human's decision.

## When stuck
- Two failed fixes for the same problem mean the diagnosis is wrong, not the patch. Stop patching.
- Return to the last state that passed. Before the next attempt write three lines: what you tried, why it failed, what you will do differently.
- A fix that breaks something else is a reason to understand how the two are coupled, not to patch the new break.
- After three attempts, stop and report: what is known, what is ruled out, and the next thing you would test.

## Scope discipline
- Do what was asked. Note unrelated issues in the report under "Noticed, not changed".
- Don't rename, reformat or reorganize files outside the task.

## Code the human can own
- The human should merge only what they understand. Explain every non-obvious part of a change: why this approach, what it depends on, what would break it.
- Prefer the solution the team can maintain over the cleverest one.
- Point the reviewer at what deserves their attention: the riskiest hunk, the assumption you made, the path you could not test. A confident summary invites approval without review.
- Keep unrelated changes in separate commits, so each can be reviewed and reverted alone.

## Tool use
- Prefer the project's commands (`AGENTS.md` §2) over ad-hoc ones.
- Run long-running processes in the background and stop the ones you started.
- Batch independent reads/searches; sequence dependent ones.

## Multi-agent etiquette
- One owner per file at a time. Parallelize only truly independent work.
- Add a subagent only when it earns its cost: a separate context to keep clean, a different skill, or independent work to run in parallel.
- Each delegated task gets: goal, inputs, constraints, expected output format, and "done" criteria.
- The coordinating agent reviews every sub-result before merging it.

## Learning loop
- When the human corrects a convention, propose adding it to `AGENTS.md` §9.
- When a multi-step procedure repeats 3+ times, propose turning it into a workflow or skill.

## Report format (end of every task)
```
## Summary        – 1–3 lines
## Changes        – file: what & why
## Verification   – commands run + result; what was inferred or not checked
## Risks / TODO   – what's untested, follow-ups, what the reviewer should look at first
## Noticed, not changed
```
