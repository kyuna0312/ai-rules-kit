---
paths:
  - "server/**"
  - "src/api/**"
  - "src/services/**"
  - "**/migrations/**"
---

# Backend rules (loaded only when working on server files)

- Validate request bodies with a schema at the route boundary; return typed errors with proper HTTP codes.
- Every query parameterized. Every endpoint has authz on the specific resource.
- Migrations: forward-only, reversible where possible, never edit an applied migration. Show the SQL in the plan.
- Use transactions for multi-row writes (orders, payments, stock).
- Idempotency keys for payment and webhook handlers.
- Log with request id; no PII/secrets in logs.
