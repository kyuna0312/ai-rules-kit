# Workflow: bug fix

1. **Reproduce** – get exact steps / input / error. If you can't reproduce, say so and ask for more info.
2. **Write a failing test** that captures the bug. Run it; confirm it fails for the right reason.
3. **Locate root cause** – trace data flow; form a hypothesis; confirm with logs or a debugger. Don't patch symptoms.
4. **Fix minimally** – change only what the root cause requires.
   - Fails twice, or breaks something else: the hypothesis was wrong. Go back to step 3 and follow "When stuck" in `.agents/rules/agent-behavior.md`.
5. **Verify** – the new test passes, the full suite passes, typecheck/lint green.
6. **Look for siblings** – grep for the same pattern elsewhere; list them (fix only if asked).
7. **Report** – cause, fix, test added, siblings found. Commit as `fix: <what>`.
