#!/usr/bin/env bash
# PostToolUse hook: formats the file Claude just edited. Never blocks.
file=$(jq -r '.tool_input.file_path // ""')
[ -z "$file" ] || [ ! -f "$file" ] && exit 0

case "$file" in
  *.ts|*.tsx|*.js|*.jsx|*.json|*.css|*.scss|*.md|*.html)
    npx --no-install prettier --write "$file" >/dev/null 2>&1 ;;
  *.rs)  rustfmt "$file" >/dev/null 2>&1 ;;
  *.py)  ruff format "$file" >/dev/null 2>&1 ;;
  *.go)  gofmt -w "$file" >/dev/null 2>&1 ;;
  *.dart) dart format "$file" >/dev/null 2>&1 ;;
  *.c|*.h) clang-format -i "$file" >/dev/null 2>&1 ;;
esac
exit 0
