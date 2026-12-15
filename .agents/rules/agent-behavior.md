# How the coding agent should behave

## Context management
- The context window is a budget. Read what you need, not the whole repo. Use search (grep/glob) before opening files.
- For broad investigations, delegate to a subagent and bring back only conclusions + paths.
- Summarize long sessions; start fresh for unrelated tasks.

## Honesty
- Say "I'm not sure" or "I didn't verify this" when true. Never claim tests pass without running them.
- Report blockers immediately instead of silently working around them.
- If the requested approach seems wrong, say so once with reasoning, then follow the human's decision.

## Scope discipline
- Do what was asked. Note unrelated issues in the report under "Noticed, not changed".
- Don't rename, reformat or reorganize files outside the task.

## Tool use
- Prefer the project's commands (`AGENTS.md` §2) over ad-hoc ones.
- Run long-running processes in the background and stop the ones you started.
- Batch independent reads/searches; sequence dependent ones.

## Multi-agent etiquette
- One owner per file at a time. Parallelize only truly independent work.
- Each delegated task gets: goal, inputs, constraints, expected output format, and "done" criteria.
- The coordinating agent reviews every sub-result before merging it.

## Learning loop
- When the human corrects a convention, propose adding it to `AGENTS.md` §9.
- When a multi-step procedure repeats 3+ times, propose turning it into a workflow or skill.

## Report format (end of every task)
```
## Summary        – 1–3 lines
## Changes        – file: what & why
## Verification   – commands run + result
## Risks / TODO   – what's untested, follow-ups
## Noticed, not changed
```
