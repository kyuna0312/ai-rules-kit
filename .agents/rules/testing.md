# Testing rules

## Definition of done
A task is **not done** until: typecheck passes · all tests pass · new behaviour has tests · you have read the test output yourself.

## What to test
- [ ] Happy path
- [ ] At least one failure path (invalid input, missing permission, network error)
- [ ] Boundaries: 0, 1, many, max length, empty string, `null`/`undefined`
- [ ] Locale/encoding: Cyrillic, emoji, RTL if relevant, timezones (UTC vs Asia/Ulaanbaatar)
- [ ] Regression test for every bug fix (write it first, watch it fail, then fix)

## How
- Test behaviour through public interfaces, not private internals.
- One logical assertion focus per test; descriptive names: `it("rejects order when stock is 0")`.
- Deterministic: no real network, no real clock, no random without a seed. Mock at the boundary only.
- Fixtures small and readable; no production data.

## Forbidden
- Deleting, skipping (`.skip`, `xit`) or loosening assertions to make CI green.
- Snapshot updates without reading the diff.
- Tests that only assert "doesn't throw".

## When tests fail
1. Read the full error. 2. Reproduce minimally. 3. Find root cause. 4. Fix code (or the test only if the test was wrong — say so). 5. Re-run the whole suite.
