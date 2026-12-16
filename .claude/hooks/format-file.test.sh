#!/usr/bin/env bash
# Self-check for format-file.sh. Run: bash .claude/hooks/format-file.test.sh
# Uses stand-in formatters on PATH, so no real formatter needs to be installed.
hook="$(cd "$(dirname "$0")" && pwd)/format-file.sh"
tmp=$(mktemp -d "${TMPDIR:-/tmp}/format-file.XXXXXX")
trap 'rm -r "$tmp"' EXIT
failures=0
fail() { echo "FAIL: $1"; failures=$((failures + 1)); }

# Each stand-in records the arguments it was called with.
mkdir "$tmp/bin"
for tool in npx rustfmt ruff gofmt dart clang-format; do
  printf '#!/usr/bin/env bash\necho "%s $*" >> "%s/calls"\n' "$tool" "$tmp" > "$tmp/bin/$tool"
  chmod +x "$tmp/bin/$tool"
done
ln -s "$(command -v jq)" "$tmp/bin/jq"

run() { # run <json input> [PATH]; prints the hook's exit code
  local path=${2:-$tmp/bin:/usr/bin:/bin}
  printf '%s' "$1" | PATH="$path" bash "$hook" >/dev/null 2>&1
  echo $?
}
input() { jq -n --arg f "$1" '{tool_input: {file_path: $f}}'; }
calls() { cat "$tmp/calls" 2>/dev/null; }

expect_call() { # expect_call <file name> <expected call>
  local f="$tmp/$1"
  : > "$f"; rm -f "$tmp/calls"
  [ "$(run "$(input "$f")")" = 0 ] || fail "$1: hook did not exit 0"
  [ "$(calls)" = "$2 $f" ] || fail "$1: expected '$2 $f', got '$(calls)'"
}

expect_call a.ts   "npx --no-install prettier --write"
expect_call a.md   "npx --no-install prettier --write"
expect_call a.rs   "rustfmt"
expect_call a.py   "ruff format"
expect_call a.go   "gofmt -w"
expect_call a.dart "dart format"
expect_call a.c    "clang-format -i"

# Files the hook has no formatter for, and inputs it cannot use, are left alone without blocking.
: > "$tmp/a.txt"; rm -f "$tmp/calls"
[ "$(run "$(input "$tmp/a.txt")")" = 0 ] && [ -z "$(calls)" ] || fail "unknown extension was formatted or blocked"
[ "$(run "$(input "$tmp/missing.ts")")" = 0 ] && [ -z "$(calls)" ] || fail "missing file was formatted or blocked"
[ "$(run '{}')" = 0 ] && [ -z "$(calls)" ] || fail "input without file_path was formatted or blocked"
[ "$(run 'not json')" = 0 ] && [ -z "$(calls)" ] || fail "malformed input blocked the edit"

# Without jq the hook cannot read its input. It must still never block.
mkdir "$tmp/nojq"; ln -s "$(command -v bash)" "$tmp/nojq/bash"
[ "$(run "$(input "$tmp/a.ts")" "$tmp/nojq")" = 0 ] && [ -z "$(calls)" ] || fail "missing jq blocked the edit"

[ "$failures" -eq 0 ] && echo "format-file: all checks passed"
exit "$failures"
