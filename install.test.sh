#!/usr/bin/env bash
# Self-check for install.sh. Run: bash install.test.sh
set -euo pipefail
kit=$(cd "$(dirname "$0")" && pwd)
tmp=$(mktemp -d "${TMPDIR:-/tmp}/ai-rules-kit.XXXXXX")
trap 'rm -r "$tmp"' EXIT
fail() { echo "FAIL: $1"; exit 1; }

bash "$kit/install.sh" "$tmp" >/dev/null
[ -f "$tmp/AGENTS.md" ] || fail "AGENTS.md not installed"
[ -f "$tmp/CLAUDE.md" ] || fail "CLAUDE.md not installed"
[ -f "$tmp/.agents/rules/security.md" ] || fail ".agents rules not installed"
[ -f "$tmp/.claude/settings.json" ] || fail "settings.json not installed"
[ -x "$tmp/.claude/hooks/guard-bash.sh" ] || fail "guard hook is not executable"
[ -L "$tmp/.claude/skills/prompt-craft" ] || fail "skill symlink was not kept as a symlink"
[ -f "$tmp/.claude/skills/prompt-craft/SKILL.md" ] || fail "skill symlink does not resolve"
[ ! -e "$tmp/README.md" ] || fail "README.md must not be installed"
[ ! -e "$tmp/install.sh" ] || fail "install.sh must not be installed"

echo "mine" > "$tmp/AGENTS.md"
bash "$kit/install.sh" "$tmp" >/dev/null
[ "$(cat "$tmp/AGENTS.md")" = "mine" ] || fail "existing file was overwritten without --force"

bash "$kit/install.sh" --force "$tmp" >/dev/null
cmp -s "$kit/AGENTS.md" "$tmp/AGENTS.md" || fail "--force did not overwrite"
[ -L "$tmp/.claude/skills/prompt-craft" ] || fail "--force broke the skill symlink"
[ ! -e "$tmp/.agents/skills/prompt-craft/prompt-craft" ] || fail "--force copied the symlink into its own target"

if bash "$kit/install.sh" "$tmp/missing" 2>/dev/null; then fail "a missing target was accepted"; fi
if bash "$kit/install.sh" "$kit" 2>/dev/null; then fail "the kit itself was accepted as target"; fi

echo "install: all checks passed"
