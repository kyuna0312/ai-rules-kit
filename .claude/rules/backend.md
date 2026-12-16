---
paths:
  - "server/**"
  - "src/api/**"
  - "src/services/**"
  - "**/migrations/**"
---

# Backend rules (loaded only when working on server files)

- Follow `.agents/rules/security.md` (validation, parameterized queries, per-object authz, no secrets or PII in logs) and run its checklist for auth, payments and user data.
- Return typed errors with proper HTTP codes.
- Migrations: forward-only, reversible where possible, never edit an applied migration. Show the SQL in the plan.
- Use transactions for multi-row writes (orders, payments, stock).
- Idempotency keys for payment and webhook handlers.
- Log with the request id.
