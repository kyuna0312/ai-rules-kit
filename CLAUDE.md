# CLAUDE.md

@AGENTS.md

> The import above loads the shared, tool-agnostic rules. Everything below is **Claude Code–specific**.
> Keep this file under ~150 lines. Put long, situational instructions in `.claude/rules/`, `.claude/skills/` or subagents so they load only when needed.

## Claude Code workflow
- For anything beyond a trivial edit, use **plan mode** (Shift+Tab) first; exit only after the plan is approved.
- Before starting a task, check `git status` is clean. If not, tell me before editing.
- After finishing a task: show a summary of `git diff --stat`, then suggest a commit message. Don't commit unless asked.
- Use `/compact` when the session gets long; use `/clear` when switching to an unrelated task.

## Delegation (subagents in `.claude/agents/`)
Use subagents to keep the main context clean:
- `planner` – read-only research + implementation plan for multi-file work
- `code-reviewer` – fresh-eyes review of a diff before I commit
- `test-writer` – writes/extends tests for a given module
- `security-auditor` – checks a diff for secrets, injection, authz gaps
- `ui-reviewer` – reviews a visible UI change against the design system, from the user's side
- For "read 30 files to answer one question" tasks: spawn a subagent and ask it to return **only the conclusion + file paths**.
- Run independent subagents in parallel; never let two subagents edit the same file.

## Commands (`.claude/commands/`)
`/plan <task>` · `/review` · `/fix-issue <n>` · `/precommit`

## Model choice
Pick by what a mistake would cost, not by which layer the code is in.

| Work | Model | Why |
|---|---|---|
| Renames, formatting, boilerplate, search | `haiku` | Mechanical; a mistake shows at once |
| Ordinary implementation: UI, endpoints, tests | `sonnet` | Most work lives here |
| Research, planning, review | `opus` | A wrong plan makes all the work wrong |
| Auth, payments, migrations, architecture, hard debugging | `opus`; `fable` when stuck | Mistakes are costly and hard to undo |

- The reviewing model is never weaker than the one that wrote the code.
- Use the aliases above, not version numbers, so the choice follows new releases. Subagents set theirs in the `model:` field of `.claude/agents/*.md`.

## Path-scoped rules (`.claude/rules/`)
`frontend.md` and `backend.md` load only when a file matching their `paths:` frontmatter is in play. Put area-specific rules there, not in this file.

## Verification is enforced by hooks
`.claude/settings.json` runs a guard before Bash commands (blocks dangerous ones) and a formatter after edits.
The guard is a pattern-matching seatbelt, not a sandbox: a command it lets through is not thereby approved.
If a hook blocks you, **do not try to work around it** — explain what you wanted to do and ask.

## Memory hygiene
- When I correct you on a convention, propose a one-line addition to `AGENTS.md` §9 (gotchas) so it sticks.
- Don't put temporary task state in this file.
