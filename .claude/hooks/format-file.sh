#!/usr/bin/env bash
# PostToolUse hook: formats the file Claude just edited. Never blocks: every path exits 0.
# A formatter that is not installed is skipped silently.
command -v jq >/dev/null || exit 0
file=$(jq -r '.tool_input.file_path // ""' 2>/dev/null) || exit 0
[ -n "$file" ] && [ -f "$file" ] || exit 0

case "$file" in
  *.ts|*.tsx|*.js|*.jsx|*.json|*.css|*.scss|*.md|*.html)
          npx --no-install prettier --write "$file" ;;
  *.rs)   rustfmt "$file" ;;
  *.py)   ruff format "$file" ;;
  *.go)   gofmt -w "$file" ;;
  *.dart) dart format "$file" ;;
  *.c|*.h) clang-format -i "$file" ;;
esac >/dev/null 2>&1
exit 0
