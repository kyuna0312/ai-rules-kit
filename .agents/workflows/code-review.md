# Workflow: code review (human or AI diff)

Review AI-generated code like a junior developer's PR: assume it compiles, doubt that it is right.

## Pass 1 — Intent
- [ ] Does the diff do what was asked — no more, no less?
- [ ] Any unrelated changes, debug prints, commented-out code?

## Pass 2 — Correctness
- [ ] Edge cases, null/empty, off-by-one, timezones, concurrency
- [ ] Errors handled and surfaced properly
- [ ] Hallucination check: do all called functions, packages, env vars and config keys actually exist? Grep for each.

## Pass 3 — Security & data
- [ ] Input validation, authz per object, injection, secrets/PII in logs

## Pass 4 — Maintainability
- [ ] Matches project conventions; names clear; no duplication of existing helpers
- [ ] Tests meaningful (would they fail if the code were wrong?)

## Pass 5 — Ownership
- [ ] Could the author explain every hunk? Flag code that works but that nobody on the team could maintain.
- [ ] Unrelated changes are in separate commits, so each can be reverted alone.
- [ ] The report says what was verified and what was only inferred. Check the unverified claims yourself.

## Output
List findings as: `severity (blocker / should / nit) — file:line — problem — suggested fix`. Most severe first. If nothing found, say so.
