#!/usr/bin/env bash
# PreToolUse hook: blocks dangerous shell commands before they run.
# Exit code 2 = block; the stderr message is shown to Claude.
set -euo pipefail

block() { echo "BLOCKED by guard-bash.sh: $1. Ask the human instead of working around this." >&2; exit 2; }

# Fail closed: without jq the command cannot be inspected, and a plain error exit would let it run.
command -v jq >/dev/null || block "jq is not installed, so the command cannot be checked"
cmd=$(jq -r '.tool_input.command // ""') || block "hook input is not valid JSON"

# Destructive filesystem / git
if echo "$cmd" | grep -Eq '(^|[[:space:];&|(])rm[[:space:]]'; then
  echo "$cmd" | grep -Eq '[[:space:]](-[a-zA-Z]*[rR]|--recursive)' \
    && echo "$cmd" | grep -Eq '[[:space:]](-[a-zA-Z]*f|--force)' \
    && block "recursive force delete"
fi
echo "$cmd" | grep -Eq 'git[[:space:]]+push'                && block "git push needs approval"
echo "$cmd" | grep -Eq 'git[[:space:]]+reset[[:space:]]+--hard' && block "hard reset"
echo "$cmd" | grep -Eq 'git[[:space:]]+clean[[:space:]]+-[a-zA-Z]*f' && block "git clean -f"

# Database resets unless explicitly local
if echo "$cmd" | grep -Eiq 'db:reset|migrate:fresh|migrate[[:space:]]+reset|drop[[:space:]]+(database|table)|prisma[[:space:]]+migrate[[:space:]]+reset'; then
  [ "${AGENT_ENV:-}" = "local" ] || block "DB reset/drop only allowed when AGENT_ENV=local"
fi

# Remote code execution / privilege
echo "$cmd" | grep -Eq '(curl|wget)[^|]*\|[[:space:]]*(sh|bash)' && block "piping downloads into a shell"
echo "$cmd" | grep -Eq '(^|[[:space:];&|])sudo[[:space:]]'      && block "sudo"

# Secrets (.env.example holds dummy values only, so it stays readable)
echo "${cmd//.env.example/}" | grep -Eq '(cat|less|more|head|tail|bat)[[:space:]].*\.env' && block "reading .env files"

exit 0
