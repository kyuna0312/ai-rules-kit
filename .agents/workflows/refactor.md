# Workflow: refactor / migration

1. **Safety net first** – make sure tests cover the behaviour you'll touch. Add characterization tests if missing.
2. **Clean state** – `git status` clean; create a branch.
3. **Plan** – list every file in order; identify fragile files the human may want to handle manually. Wait for approval.
4. **Small steps** – one mechanical transformation at a time; run tests after each step; commit after each green step.
5. **No behaviour change** – a refactor commit never changes behaviour. Behaviour changes go in separate commits.
6. **Clean up** – remove dead code, old flags, outdated docs.
7. **Report** – steps done, anything deferred, how to roll back.
