# AI Rules Kit

A drop-in set of rules, workflows, subagents and guard hooks for AI coding agents.
Copy it into a repository, fill in three sections, and every agent that works there starts from the same instructions.

Монгол хэл дээрх заавар: [README-mn.md](README-mn.md)

## What you get

| Path | Read by | Purpose |
|---|---|---|
| `AGENTS.md` | Any agent (Codex, Cursor, Gemini CLI, Copilot, Claude Code…) | Project facts, commands, working loop, non-negotiables |
| `CLAUDE.md` | Claude Code | Imports `AGENTS.md`, adds Claude Code specifics |
| `.agents/rules/` | Any agent, on demand | Detailed rules: coding standards, testing, security, LLM features, agent behaviour |
| `.agents/workflows/` | Any agent, on demand | Step-by-step playbooks: feature, bugfix, refactor, code review |
| `.agents/skills/prompt-craft/` | Agents that support Agent Skills | Skill for writing and debugging LLM prompts |
| `.claude/settings.json` | Claude Code | Permissions (allow / ask / deny) and hook wiring |
| `.claude/hooks/` | Claude Code | `guard-bash.sh` blocks dangerous shell commands, `format-file.sh` formats edited files |
| `.claude/rules/` | Claude Code | Rules loaded only for matching paths (`frontend.md`, `backend.md`) |
| `.claude/agents/` | Claude Code | Subagents: `planner`, `code-reviewer`, `test-writer`, `security-auditor` |
| `.claude/commands/` | Claude Code | Slash commands: `/plan`, `/review`, `/fix-issue`, `/precommit` |
| `.claude/skills/prompt-craft/` | Claude Code | Symlink to the skill above |

## Requirements

- `jq`. Both hooks parse their input with it. Without `jq` the guard blocks every Bash command rather than letting unchecked ones through.
- `bash`.
- A formatter for your language, if you want `format-file.sh` to do anything: `prettier`, `rustfmt`, `ruff`, `gofmt`, `dart format` or `clang-format`. A missing formatter is skipped silently.

## Install

```sh
git clone https://github.com/kyuna0312/ai-rules-kit
./ai-rules-kit/install.sh /path/to/your/project
```

The installer copies `AGENTS.md`, `CLAUDE.md`, `.agents/` and `.claude/` into the project, makes the hooks executable and runs the guard self-check there.

It never overwrites: a file that already exists in the project is skipped and listed, so an existing `AGENTS.md` or `.claude/settings.json` is safe. Merge the skipped files by hand, or pass `--force` before the path to replace them with the kit's versions.

Then, in the project:

1. Fill in the `<!-- FILL IN -->` sections of `AGENTS.md`: §1 Project, §2 Commands, §9 Gotchas.
2. Replace `pnpm` in `.claude/settings.json` with your package manager or build tool, matching `AGENTS.md` §2.
3. Adjust the `paths:` frontmatter in `.claude/rules/*.md` to your directory layout, or delete the rule files that do not apply.
4. Add `.claude/settings.local.json` to `.gitignore`.

To check the installer itself: `bash install.test.sh`

## Adapting to a stack

The defaults assume TypeScript with `pnpm`. For anything else, change three places and keep them in sync:

- `AGENTS.md` §2: the real install, test, typecheck and lint commands.
- `.claude/settings.json`: the `allow` list, so those commands run without a prompt.
- `.claude/rules/`: path-scoped rules for your layout. A Rust compiler project, for example, would drop `frontend.md` and `backend.md` and add a `compiler.md`.

## What the guard hook does and does not do

`guard-bash.sh` runs before every Bash command Claude Code issues and blocks:

- recursive force deletes (`rm -rf`, `rm -r -f`, `rm --recursive --force`)
- `git push`, `git reset --hard`, `git clean -f`
- database resets and drops, unless `AGENT_ENV=local`
- piping a download into a shell, and `sudo`
- reading `.env` files (`.env.example` is allowed)

It matches text patterns. It is a seatbelt against accidents, not a security boundary: a command can be phrased in a way no pattern anticipates. Keep the `deny` list in `settings.json`, and run agents with the least access the task needs.

It also matches a pattern anywhere in the command, so `git commit -m "document git push"` is blocked too. A false block costs one question to the human.

## Keeping it useful

- An agent repeats a mistake twice: add one line to `AGENTS.md` §9.
- A procedure repeats three times: turn it into a workflow or a skill.
- `CLAUDE.md` grows past about 150 lines: move the detail into `.claude/rules/` or a skill.