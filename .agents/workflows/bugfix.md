# Workflow: bug fix

1. **Reproduce** – get exact steps / input / error. If you can't reproduce, say so and ask for more info.
2. **Write a failing test** that captures the bug. Run it; confirm it fails for the right reason.
3. **Locate root cause** – trace data flow; form a hypothesis; confirm with logs or a debugger. Don't patch symptoms.
4. **Fix minimally** – change only what the root cause requires.
   - If the fix fails twice, or breaks something else, stop. Go back to the last passing state and return to step 3: the hypothesis was wrong. After three attempts, report what is known and ruled out instead of trying a fourth.
5. **Verify** – the new test passes, the full suite passes, typecheck/lint green.
6. **Look for siblings** – grep for the same pattern elsewhere; list them (fix only if asked).
7. **Report** – cause, fix, test added, siblings found. Commit as `fix: <what>`.
