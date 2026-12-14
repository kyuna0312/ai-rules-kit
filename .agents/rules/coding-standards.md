# Coding standards

## Principles
1. **Read before you write.** Search for an existing helper/component/util first. Duplicated logic is a bug waiting to diverge.
2. **Smallest correct change.** Solve the asked problem; list other improvements in the report instead of doing them.
3. **Match the codebase**, not your training data. If the repo uses pattern X, use X even if you prefer Y.
4. **Explicit over clever.** Code is read far more than written — by humans and by the next agent session.

## Structure
- Handlers/controllers stay thin; business logic goes into services/use-cases; data access in repositories.
- Functions: one responsibility, ideally < 50 lines. Files: one main concept.
- No circular imports. Shared types live in one place.
- Configuration via environment variables validated at startup (e.g. zod/envalid), never hard-coded.

## Naming
- Descriptive names (`unpaidInvoices`, not `data2`). Booleans read as questions (`isActive`, `hasAccess`).
- Same concept = same name everywhere (don't mix `user`/`customer`/`client` for one entity).

## TypeScript / JS (adapt for your language)
- `strict` mode. No `any` — use `unknown` + narrowing. No non-null `!` without a comment explaining why.
- Prefer pure functions and immutable data. Avoid default exports in shared modules.
- Async: always `await` or explicitly return promises; handle rejections.

## Errors
- Fail loudly and early with typed/domain errors. Never `catch {}` silently.
- User-facing messages: clear, actionable, localized (e.g. Mongolian + English if the product is bilingual).
- Log with context (ids, operation) but **never** secrets or personal data.

## Comments & docs
- Comment *why*, not *what*. Update docs/README in the same change when behaviour changes.
- Significant design decisions → short ADR in `docs/adr/NNNN-title.md`.

## Dependencies
- Prefer the standard library and existing deps. New dep = justify (size, maintenance, license) in the report.
- Pin versions via lockfile; never edit the lockfile by hand.
