# Workflow: new feature

## Phase 0 — Understand
- [ ] Restate the goal and acceptance criteria in 2–5 bullets. Ask if anything is ambiguous AND costly.
- [ ] Find related code, existing helpers, and similar features to copy patterns from.

## Phase 1 — Plan (wait for approval if >2 files)
- [ ] Files to create/modify, in order
- [ ] Data model / API changes (and migrations)
- [ ] Test plan (happy, failure, edge)
- [ ] Risks & rollback

## Phase 2 — Implement in thin vertical slices
- [ ] Slice 1: types/schema → logic → test → green
- [ ] Slice 2…: repeat. Typecheck after each slice.

## Phase 3 — Harden (the last 30%)
- [ ] Error/loading/empty states, i18n strings, accessibility
- [ ] Security checklist (`.agents/rules/security.md`)
- [ ] Performance on slow devices/networks if UI

## Phase 4 — Verify & report
- [ ] `test`, `typecheck`, `lint` all green — paste the summary
- [ ] Self-review the full diff as a strict reviewer
- [ ] Report using the standard format; propose a commit message
