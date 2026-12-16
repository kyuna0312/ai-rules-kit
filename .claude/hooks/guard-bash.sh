#!/usr/bin/env bash
# PreToolUse hook: blocks dangerous shell commands before they run.
# Exit code 2 = block; the stderr message is shown to Claude.
set -euo pipefail

block() { echo "BLOCKED by guard-bash.sh: $1. Ask the human instead of working around this." >&2; exit 2; }

# Fail closed: without jq the command cannot be inspected, and a plain error exit would let it run.
command -v jq >/dev/null || block "jq is not installed, so the command cannot be checked"
cmd=$(jq -r '.tool_input.command // ""') || block "hook input is not valid JSON"

# has <extended regex> [text]: true when the text (the command by default) matches.
has()   { printf '%s\n' "${2-$cmd}" | grep -Eq  -- "$1"; }
has_i() { printf '%s\n' "${2-$cmd}" | grep -Eiq -- "$1"; }

# Destructive filesystem / git
if has '(^|[[:space:];&|(])rm[[:space:]]' \
   && has '[[:space:]](-[a-zA-Z]*[rR]|--recursive)' \
   && has '[[:space:]](-[a-zA-Z]*f|--force)'; then
  block "recursive force delete"
fi
has 'git[[:space:]]+push'                       && block "git push needs approval"
has 'git[[:space:]]+reset[[:space:]]+--hard'    && block "hard reset"
has 'git[[:space:]]+clean[[:space:]]+-[a-zA-Z]*f' && block "git clean -f"

# Database resets unless explicitly local
if has_i 'db:reset|migrate:fresh|migrate[[:space:]]+reset|drop[[:space:]]+(database|table)|prisma[[:space:]]+migrate[[:space:]]+reset'; then
  [ "${AGENT_ENV:-}" = "local" ] || block "DB reset/drop only allowed when AGENT_ENV=local"
fi

# Remote code execution / privilege
has '(curl|wget)[^|]*\|[[:space:]]*(sh|bash)' && block "piping downloads into a shell"
has '(^|[[:space:];&|])sudo[[:space:]]'      && block "sudo"

# Secrets (.env.example holds dummy values only, so it stays readable)
has '(cat|less|more|head|tail|bat)[[:space:]].*\.env' "${cmd//.env.example/}" && block "reading .env files"

exit 0
