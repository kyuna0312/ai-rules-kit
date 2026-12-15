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

# Stack detection. Each project gets its own folder with only that stack's marker files.
project() { mkdir -p "$tmp/$1"; shift; for f in "$@"; do : > "$f"; done; }
has() { grep -qF -- "$2" "$1" || fail "$1 lacks: $2"; }
lacks() { if grep -qF -- "$2" "$1"; then fail "$1 still has: $2"; fi; }

rust="$tmp/rust"
project rust "$rust/Cargo.toml"
bash "$kit/install.sh" "$rust" >/dev/null
has "$rust/AGENTS.md" '| Test (must pass before "done") | `cargo test` |'
has "$rust/AGENTS.md" '| Lint + format | `cargo clippy -- -D warnings && cargo fmt` |'
lacks "$rust/AGENTS.md" 'pnpm'
jq empty "$rust/.claude/settings.json" || fail "settings.json is not valid JSON after the rewrite"
has "$rust/.claude/settings.json" '"Bash(cargo test*)"'
has "$rust/.claude/settings.json" '"Bash(cargo add *)"'
has "$rust/.claude/settings.json" '"Bash(git status*)"'
has "$rust/.claude/settings.json" '"Bash(git push *)"'
lacks "$rust/.claude/settings.json" 'pnpm'

npm="$tmp/npm"
project npm "$npm/package.json" "$npm/package-lock.json"
bash "$kit/install.sh" "$npm" >/dev/null
has "$npm/AGENTS.md" '| Install | `npm install` |'
has "$npm/AGENTS.md" '| Lint + format | `npm run lint -- --fix && npm run format` |'
[ "$(grep -cF '"Bash(npm install *)"' "$npm/.claude/settings.json")" -eq 1 ] || fail "duplicate npm install permission"

pnpm="$tmp/pnpm"
project pnpm "$pnpm/package.json" "$pnpm/pnpm-lock.yaml"
bash "$kit/install.sh" "$pnpm" >/dev/null
cmp -s "$kit/AGENTS.md" "$pnpm/AGENTS.md" || fail "pnpm project: AGENTS.md should be unchanged"
cmp -s "$kit/.claude/settings.json" "$pnpm/.claude/settings.json" || fail "pnpm project: settings.json should be unchanged"

flutter="$tmp/flutter"
project flutter
printf 'dependencies:\n  flutter:\n    sdk: flutter\n' > "$flutter/pubspec.yaml"
bash "$kit/install.sh" "$flutter" >/dev/null
has "$flutter/AGENTS.md" '| Test (must pass before "done") | `flutter test` |'

# A file the project already had is never rewritten, even when a stack is detected.
kept="$tmp/kept"
project kept "$kept/go.mod"
echo "mine" > "$kept/AGENTS.md"
bash "$kit/install.sh" "$kept" >/dev/null
[ "$(cat "$kept/AGENTS.md")" = "mine" ] || fail "existing AGENTS.md was rewritten by stack detection"
has "$kept/.claude/settings.json" '"Bash(go test*)"'

echo "install: all checks passed"
