#!/usr/bin/env bash
# Installs the AI Rules Kit into another project.
# Files that already exist in the target are kept unless --force is given.
# Freshly installed AGENTS.md and settings.json get the commands of the target's detected stack.
set -euo pipefail

usage() { echo "Usage: $0 [--force] <target-project-dir>" >&2; exit 1; }

# Prints the stack name for the marker files in the target's root, or nothing if none is recognised.
detect_stack() {
  if [ -f "$target/package.json" ]; then
    if   [ -f "$target/pnpm-lock.yaml" ]; then echo pnpm
    elif [ -f "$target/yarn.lock" ]; then echo yarn
    elif [ -f "$target/bun.lockb" ] || [ -f "$target/bun.lock" ]; then echo bun
    else echo npm
    fi
  elif [ -f "$target/Cargo.toml" ]; then echo cargo
  elif [ -f "$target/go.mod" ]; then echo go
  elif [ -f "$target/pubspec.yaml" ]; then
    if grep -q 'sdk: *flutter' "$target/pubspec.yaml"; then echo flutter; else echo dart; fi
  elif [ -f "$target/pyproject.toml" ] || [ -f "$target/requirements.txt" ]; then
    if   [ -f "$target/uv.lock" ]; then echo uv
    # A poetry project that has not been locked yet still declares itself in pyproject.toml.
    elif [ -f "$target/poetry.lock" ] || grep -qs '^\[tool\.poetry' "$target/pyproject.toml"; then echo poetry
    else echo python
    fi
  fi
}

# Sets the command variables for a stack. Returns 1 when there is nothing to rewrite:
# pnpm is what the kit ships with, and an unknown stack has no defaults.
# These are each toolchain's conventional commands, not read from the project, so the human must review them.
load_stack_commands() {
  case "$1" in
    npm)     c_install="npm install";      c_dev="npm run dev";  c_test="npm test";       c_type="npm run typecheck"
             c_lint="npm run lint -- --fix && npm run format";  c_add="npm install"
             allow="npm test|npm run typecheck|npm run lint|npm run format" ;;
    yarn)    c_install="yarn install";     c_dev="yarn dev";     c_test="yarn test";      c_type="yarn typecheck"
             c_lint="yarn lint --fix && yarn format";            c_add="yarn add"
             allow="yarn test|yarn typecheck|yarn lint|yarn format" ;;
    bun)     c_install="bun install";      c_dev="bun run dev";  c_test="bun run test";   c_type="bun run typecheck"
             c_lint="bun run lint --fix && bun run format";      c_add="bun add"
             allow="bun run test|bun run typecheck|bun run lint|bun run format" ;;
    cargo)   c_install="cargo build";      c_dev="cargo run";    c_test="cargo test";     c_type="cargo check"
             c_lint="cargo clippy -- -D warnings && cargo fmt";  c_add="cargo add"
             allow="cargo build|cargo test|cargo check|cargo clippy|cargo fmt" ;;
    go)      c_install="go mod download";  c_dev="go run .";     c_test="go test ./...";  c_type="go build ./..."
             c_lint="go vet ./... && gofmt -w .";                c_add="go get"
             allow="go test|go build|go vet|gofmt" ;;
    flutter) c_install="flutter pub get";  c_dev="flutter run";  c_test="flutter test";   c_type="flutter analyze"
             c_lint="dart format .";                             c_add="flutter pub add"
             allow="flutter test|flutter analyze|dart format" ;;
    dart)    c_install="dart pub get";     c_dev="dart run";     c_test="dart test";      c_type="dart analyze"
             c_lint="dart format .";                             c_add="dart pub add"
             allow="dart test|dart analyze|dart format" ;;
    uv)      c_install="uv sync";          c_dev="<fill in>";    c_test="uv run pytest";  c_type="uv run mypy ."
             c_lint="uv run ruff check --fix . && uv run ruff format ."; c_add="uv add"
             allow="uv run pytest|uv run mypy|uv run ruff check|uv run ruff format" ;;
    poetry)  c_install="poetry install";   c_dev="<fill in>";    c_test="poetry run pytest"; c_type="poetry run mypy ."
             c_lint="poetry run ruff check --fix . && poetry run ruff format ."; c_add="poetry add"
             allow="poetry run pytest|poetry run mypy|poetry run ruff check|poetry run ruff format" ;;
    python)  c_install="pip install -r requirements.txt"; c_dev="<fill in>"; c_test="pytest"; c_type="mypy ."
             [ -f "$target/requirements.txt" ] || c_install="pip install -e ."
             c_lint="ruff check --fix . && ruff format .";       c_add="pip install"
             allow="pytest|mypy|ruff check|ruff format" ;;
    *)       return 1 ;;
  esac
}

# Rewrites the command column of the AGENTS.md §2 table.
fill_agents_commands() {
  awk -v i="$c_install" -v d="$c_dev" -v t="$c_test" -v y="$c_type" -v l="$c_lint" '
    index($0, "| Install |") == 1       { print "| Install | `" i "` |"; next }
    index($0, "| Dev server |") == 1    { print "| Dev server | `" d "` |"; next }
    index($0, "| Test (") == 1          { print "| Test (must pass before \"done\") | `" t "` |"; next }
    index($0, "| Typecheck |") == 1     { print "| Typecheck | `" y "` |"; next }
    index($0, "| Lint + format |") == 1 { print "| Lint + format | `" l "` |"; next }
    { print }' "$1" > "$1.tmp"
  mv "$1.tmp" "$1"
}

# Swaps the pnpm entries of the permission lists for the stack's commands.
fill_settings_permissions() {
  jq --arg allow "$allow" --arg add "$c_add" '
    .permissions.allow = ([.permissions.allow[] | select(startswith("Bash(pnpm ") | not)]
                          + ($allow | split("|") | map("Bash(" + . + "*)")))
    | .permissions.ask |= (map(if . == "Bash(pnpm add *)" then "Bash(" + $add + " *)" else . end) | unique)
  ' "$1" > "$1.tmp"
  mv "$1.tmp" "$1"
}

# Copies the kit's agent files into the target. Sets installed, skipped, fresh_agents and fresh_settings.
copy_kit() {
  installed=0 skipped=0 fresh_agents=0 fresh_settings=0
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
    case "$rel" in
      AGENTS.md) fresh_agents=1 ;;
      .claude/settings.json) fresh_settings=1 ;;
    esac
  done < <(find "$kit/AGENTS.md" "$kit/CLAUDE.md" "$kit/.agents" "$kit/.claude" \
    \( -type f -o -type l \) -not -name settings.local.json -not -path '*/.cc-writes/*' -print0)

  chmod +x "$target"/.claude/hooks/*.sh

  echo "Installed $installed file(s) into $target, skipped $skipped."
  [ "$skipped" -eq 0 ] || echo "Skipped files were left untouched. Merge them by hand, or re-run with --force to overwrite."
}

# Rewrites the commands of the files this run installed for the detected stack.
apply_stack() {
  # Only files this run installed are rewritten; a file the project already had is never edited.
  stack=$(detect_stack)
  if [ -z "$stack" ]; then
    echo "No known stack detected. The commands stay at the pnpm defaults; set them by hand."
  elif ! load_stack_commands "$stack"; then
    echo "Detected stack: $stack. The kit's default commands already match."
  else
    echo "Detected stack: $stack."
    if [ "$fresh_agents" -eq 1 ]; then
      fill_agents_commands "$target/AGENTS.md"
      echo "  AGENTS.md §2: commands set for $stack."
    fi
    if [ "$fresh_settings" -eq 1 ] && command -v jq >/dev/null; then
      fill_settings_permissions "$target/.claude/settings.json"
      echo "  .claude/settings.json: permissions set for $stack."
    fi
  fi
}

# Runs the guard self-check in the target, or warns that jq is missing.
check_guard() {
  if command -v jq >/dev/null; then
    bash "$target/.claude/hooks/guard-bash.test.sh" || { echo "The guard hook self-check failed in $target." >&2; exit 1; }
  else
    echo "WARNING: jq is not installed. Until it is, the guard hook blocks every Bash command," >&2
    echo "         and .claude/settings.json keeps the pnpm defaults." >&2
  fi
}

print_next_steps() {
cat <<'EOF'

Next:
  1. Fill in the FILL IN sections of AGENTS.md (§1 Project, §9 Gotchas).
  2. Check that the commands in AGENTS.md §2 and the allow list in .claude/settings.json
     match your project. They are the toolchain's usual commands, not read from your scripts.
  3. Adjust the paths: frontmatter in .claude/rules/*.md, or delete rules that do not apply.
  4. Add .claude/settings.local.json to .gitignore.
EOF
}

main() {
  force=0
  if [ "${1:-}" = "--force" ]; then force=1; shift; fi
  [ $# -eq 1 ] || usage

  kit=$(cd "$(dirname "$0")" && pwd)
  [ -d "$1" ] || { echo "Not a directory: $1" >&2; exit 1; }
  target=$(cd "$1" && pwd)
  [ "$target" != "$kit" ] || { echo "The target is the kit itself: $target" >&2; exit 1; }

  copy_kit
  apply_stack
  check_guard
  print_next_steps
}

main "$@"
