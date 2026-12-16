# Workflow: LLM or agent feature

Rules: `.agents/rules/llm-features.md` and `.agents/rules/llm-evals.md`. Prompt writing: the `prompt-craft` skill.

## Phase 0 — Scope the task
- [ ] One sentence: who uses it, what goes in, what comes out, what "good" means.
- [ ] Not too broad ("assistant for everything") and not too vague ("make it smart"). If you cannot write three example inputs with their expected outputs, the task is not defined yet.
- [ ] Constraints: latency, cost per request, data that may not leave the system, actions that need a human.
- [ ] What happens when it is wrong? That decides how much verification and human approval the design needs.

## Phase 1 — Write the eval first
- [ ] 5 to 10 real cases, including edge cases and at least one that should be refused or handed off.
- [ ] A scoring method per case (check, rubric or judge).
- [ ] Safety cases for the threats that apply.

## Phase 2 — Pick the simplest design that can pass
- [ ] Try in order: single call, fixed workflow, single agent, multi-agent. Stop at the first that passes the eval.
- [ ] Wait for approval before building anything past a fixed workflow.
- [ ] List the tools (few, narrow), what goes into the context, and what is remembered between requests.
- [ ] Set the limits: max steps, max tokens, timeout, cost budget.

## Phase 3 — Build
- [ ] Prompt in its own versioned file. User input delimited, never mixed into instructions.
- [ ] Structured output validated against a schema; a decided behaviour on validation failure.
- [ ] Full trajectory logged, with secrets and personal data redacted.

## Phase 4 — Harden
- [ ] What the user sees: what it can do, progress, uncertainty, and a failure state with a next step.
- [ ] Confirmation before irreversible or costly actions.
- [ ] Untrusted content (documents, tool results, memory) cannot change instructions or permissions.
- [ ] Each eval case run 3 to 5 times. Look at the pass-every-time number.

## Phase 5 — Verify and report
- [ ] Eval results before and after, with prompt version and model.
- [ ] Latency and cost per request.
- [ ] Known failure modes, and what would make you revisit the design.
- [ ] The eval set is committed and runs on every prompt or model change.
