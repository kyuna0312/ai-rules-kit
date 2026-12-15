#!/usr/bin/env bash
# Installs the AI Rules Kit into another project.
# Files that already exist in the target are kept unless --force is given.
set -euo pipefail

usage() { echo "Usage: $0 [--force] <target-project-dir>" >&2; exit 1; }

force=0
if [ "${1:-}" = "--force" ]; then force=1; shift; fi
[ $# -eq 1 ] || usage

kit=$(cd "$(dirname "$0")" && pwd)
[ -d "$1" ] || { echo "Not a directory: $1" >&2; exit 1; }
target=$(cd "$1" && pwd)
[ "$target" != "$kit" ] || { echo "The target is the kit itself: $target" >&2; exit 1; }

installed=0
skipped=0
while IFS= read -r -d '' src; do
  rel=${src#"$kit"/}
  dest="$target/$rel"
  if [ -d "$dest" ] && [ ! -L "$dest" ]; then
    # Only reachable when the kit ships a link where the target has a real folder. Never delete a folder.
    echo "skip (is a directory): $rel"; skipped=$((skipped + 1)); continue
  fi
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    if [ "$force" -eq 0 ]; then
      echo "skip (exists): $rel"; skipped=$((skipped + 1)); continue
    fi
    rm -f "$dest"
  fi
  mkdir -p "$(dirname "$dest")"
  cp -P "$src" "$dest"   # -P keeps the skill symlink a symlink
  installed=$((installed + 1))
done < <(find "$kit/AGENTS.md" "$kit/CLAUDE.md" "$kit/.agents" "$kit/.claude" \
  \( -type f -o -type l \) -not -name settings.local.json -not -path '*/.cc-writes/*' -print0)

chmod +x "$target"/.claude/hooks/*.sh

echo "Installed $installed file(s) into $target, skipped $skipped."
[ "$skipped" -eq 0 ] || echo "Skipped files were left untouched. Merge them by hand, or re-run with --force to overwrite."

if command -v jq >/dev/null; then
  bash "$target/.claude/hooks/guard-bash.test.sh" || { echo "The guard hook self-check failed in $target." >&2; exit 1; }
else
  echo "WARNING: jq is not installed. Until it is, the guard hook blocks every Bash command." >&2
fi

cat <<'EOF'

Next:
  1. Fill in the FILL IN sections of AGENTS.md (§1 Project, §2 Commands, §9 Gotchas).
  2. Replace pnpm in .claude/settings.json with your package manager or build tool.
  3. Adjust the paths: frontmatter in .claude/rules/*.md, or delete rules that do not apply.
  4. Add .claude/settings.local.json to .gitignore.
EOF
