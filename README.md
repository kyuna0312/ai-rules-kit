# AI Rules Kit

A drop-in set of rules, workflows, subagents and guard hooks for AI coding agents.
Copy it into a repository, fill in three sections, and every agent that works there starts from the same instructions.

Монгол хэл дээрх заавар: [README-mn.md](README-mn.md)

## What you get

| Path | Read by | Purpose |
|---|---|---|
| `AGENTS.md` | Any agent (Codex, Cursor, Gemini CLI, Copilot, Claude Code…) | Project facts, commands, working loop, non-negotiables |
| `CLAUDE.md` | Claude Code | Imports `AGENTS.md`, adds Claude Code specifics |
| `.agents/rules/` | Any agent, on demand | Detailed rules: coding standards, testing, security, LLM features, LLM evals, agent behaviour, docs and knowledge, UI design system |
| `.agents/workflows/` | Any agent, on demand | Step-by-step playbooks: feature, bugfix, refactor, code review, LLM feature |
| `.agents/skills/prompt-craft/` | Agents that support Agent Skills | Skill for writing and debugging LLM prompts |
| `.claude/settings.json` | Claude Code | Permissions (allow / ask / deny) and hook wiring |
| `.claude/hooks/` | Claude Code | `guard-bash.sh` blocks dangerous shell commands, `format-file.sh` formats edited files; each has a `.test.sh` self-check |
| `.claude/rules/` | Claude Code | Rules loaded only for matching paths (`frontend.md`, `backend.md`) |
| `.claude/agents/` | Claude Code | Subagents: `planner`, `code-reviewer`, `test-writer`, `security-auditor`, `ui-reviewer` |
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

1. Fill in the `<!-- FILL IN -->` sections of `AGENTS.md`: §1 Project and §9 Gotchas.
2. Check that the commands in `AGENTS.md` §2 and the `allow` list in `.claude/settings.json` match your project (see stack detection below).
3. Adjust the `paths:` frontmatter in `.claude/rules/*.md` to your directory layout, or delete the rule files that do not apply.
4. Add `.claude/settings.local.json` to `.gitignore`.

## Testing the kit

`bash test.sh` runs every self-check: the guard hook, the format hook, the installer, and a check that every kit path the documents name exists. Run it before committing a change to the kit.

## Stack detection

The kit ships with `pnpm` commands. The installer looks at the root of the target project and swaps them for the detected toolchain, in the `AGENTS.md` §2 table and in the `allow` / `ask` lists of `.claude/settings.json`:

| Found in the project root | Stack | Test command set |
|---|---|---|
| `package.json` + `pnpm-lock.yaml` | pnpm | `pnpm test` (the default, nothing rewritten) |
| `package.json` + `yarn.lock` | yarn | `yarn test` |
| `package.json` + `bun.lock` / `bun.lockb` | bun | `bun run test` |
| `package.json`, no other lockfile | npm | `npm test` |
| `Cargo.toml` | cargo | `cargo test` |
| `go.mod` | go | `go test ./...` |
| `pubspec.yaml` with `sdk: flutter` | flutter | `flutter test` |
| `pubspec.yaml` otherwise | dart | `dart test` |
| `pyproject.toml` + `uv.lock` | uv | `uv run pytest` |
| `pyproject.toml` + `poetry.lock`, or a `[tool.poetry]` section | poetry | `poetry run pytest` |
| `pyproject.toml` or `requirements.txt` otherwise | python (pip) | `pytest` |

The first match wins, so a project with both `package.json` and `Cargo.toml` is treated as a Node project.

The commands are each toolchain's usual ones. The installer does not read your `package.json` scripts or check that `mypy` or `ruff` is installed, so a row such as `npm run typecheck` is a starting point to confirm, not a fact about your project.

Only files the installer has just written are rewritten. An `AGENTS.md` or `settings.json` the project already had is left exactly as it was. Rewriting `settings.json` needs `jq`; without it the permissions stay at the `pnpm` defaults.

If no stack is recognised, or the guess is wrong, set these by hand and keep them in sync:

- `AGENTS.md` §2: the real install, test, typecheck and lint commands.
- `.claude/settings.json`: the `allow` list, so those commands run without a prompt.

Path-scoped rules in `.claude/rules/` are never generated. A Rust compiler project, for example, would drop `frontend.md` and `backend.md` and add a `compiler.md`.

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
- An LLM feature fails in production: add the case to its eval set (`.agents/rules/llm-evals.md`).
- A procedure repeats three times: turn it into a workflow or a skill.
- `CLAUDE.md` grows past about 150 lines: move the detail into `.claude/rules/` or a skill.