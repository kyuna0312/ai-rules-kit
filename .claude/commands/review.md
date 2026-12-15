---
description: Review current uncommitted changes (correctness + security)
---

1. Use the `code-reviewer` subagent on the current `git diff`.
2. If the diff touches auth, payments, user data, SQL, shell or LLM prompts, also run the `security-auditor` subagent in parallel.
3. Merge both reports into one list on one scale (security critical/high → blocker, medium → should, low → nit), most severe first, and end with a single verdict.
