#!/usr/bin/env bash
# Runs every self-check of the kit. Run: bash test.sh
kit=$(cd "$(dirname "$0")" && pwd)
failed=0
check() { "$@" || failed=$((failed + 1)); }

check bash "$kit/.claude/hooks/guard-bash.test.sh"
check bash "$kit/.claude/hooks/format-file.test.sh"
check bash "$kit/install.test.sh"

# Every kit path a document names must exist. Globs, and files that only exist in the
# target project, are skipped.
links() {
  local missing=0 ref
  while IFS= read -r ref; do
    case "$ref" in *'*'*|.claude/settings.local.json) continue ;; esac
    [ -e "$kit/$ref" ] || { echo "FAIL: documents name a missing path: $ref"; missing=1; }
  done < <(grep -rhoE '`(\.agents|\.claude)/[^` ]*`' --include='*.md' "$kit" | tr -d '`' | sort -u)

  # Bare rule names ("see `security.md`") must be a file of the kit. compiler.md is an example name.
  while IFS= read -r ref; do
    [ "$ref" = compiler.md ] && continue
    [ -n "$(find "$kit/.agents" "$kit/.claude" "$kit" -maxdepth 3 -name "$ref" -print -quit)" ] \
      || { echo "FAIL: documents name a missing file: $ref"; missing=1; }
  done < <(grep -rhoE '`[a-z0-9-]+\.md`' --include='*.md' "$kit" | tr -d '`' | sort -u)

  # Relative markdown links.
  while IFS= read -r ref; do
    [ -e "$kit/$ref" ] || { echo "FAIL: broken link: $ref"; missing=1; }
  done < <(grep -rhoE '\]\([^)#:]+' --include='*.md' "$kit" | sed 's/^](//' | sort -u)

  [ "$missing" -eq 0 ] && echo "links: all checks passed"
  return "$missing"
}
check links

[ "$failed" -eq 0 ] && echo "ALL PASSED" || echo "$failed check(s) failed"
exit "$failed"
