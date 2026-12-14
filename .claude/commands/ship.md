---
description: Final pre-commit gate — verify, review, and prepare a commit
---

Run the definition-of-done gate:

1. Run typecheck, lint and the full test suite. Paste a one-line result for each.
2. Run `/review`. If there are blockers, stop and list them.
3. Walk through the "last 30%" checklist in AGENTS.md §5 and mark each item.
4. Show `git diff --stat` and propose a Conventional Commit message (with `Assisted-by: AI` trailer).
5. Ask me before running `git commit`. Never push.
