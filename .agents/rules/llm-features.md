# Rules for building LLM / agent features into the product

Apply when the code you write calls an LLM, builds prompts, or implements an agent.
Step by step: `.agents/workflows/llm-feature.md`. Measuring it: `llm-evals.md`.

## Prompts are code
- Store prompts in separate files (`prompts/<name>.v<N>.md` or similar), not inline strings scattered through logic.
- Use variables/templates (`{city}`, `{user_query}`) — never concatenate raw user input into the instruction section.
- Version every prompt. Keep a log per attempt: name/version, goal, model, temperature/top-p/top-k, max tokens, prompt, output, verdict (OK / NOT OK / SOMETIMES).
- For retrieval features the log also records what went into the prompt: the query, the chunk settings and the chunks returned.
- Re-test prompts whenever the model or its config changes.

## Writing prompts
- Be specific about the output (format, length, audience, language). Prefer **positive instructions** ("only return X") over long lists of "don't".
- Use action verbs: classify, extract, summarize, rank, rewrite…
- Give **3–6 diverse, high-quality few-shot examples**, including edge cases. For classification, mix up the class order.
- Role + context + task + format. Separate untrusted input with clear delimiters/tags.
- For reasoning tasks: ask for reasoning first, final answer last and in an extractable field. For single-correct-answer tasks use temperature ≈ 0.
- Start-point configs: factual ≈ temp 0–0.2; balanced ≈ 0.2 / top-p 0.95 / top-k 30; creative ≈ 0.9 / 0.99 / 40. Not every model exposes all three knobs or lets you set them together — check the provider docs for the model you target.
- A max-token limit cuts the output off; it does not make it shorter. Ask for the length you want in the prompt.

## Structured output
- For extraction/classification, require JSON matching a schema; validate with a schema library. Use the provider's structured-output / tool-calling mode when available.
- Handle truncated/malformed JSON (repair or re-ask with the validation error). Set max tokens with room for the full object.
- Structure the input too: pass records as JSON with a schema instead of pasting whole documents.

## Context engineering
- The context is everything the model sees: instructions, tool definitions, history, retrieved data, memory. Design it as a whole.
- A large window is not a reason to fill it. Quality falls as context grows, and cost and latency rise. Put in what this step needs.
- **Select:** retrieve, rerank, keep the top few. Drop near-duplicates; five chunks that say the same thing are one chunk.
- **Compress:** summarize old turns and long tool results. Keep ids, numbers and names exact.
- **Order for the cache:** stable content first (system prompt, tool definitions), changing content last, and only append. Editing an early token discards the cache for everything after it.
- With several agents, each one gets only its own slice of context and returns a summary, not its transcript.

## Reliability
- Ground answers in retrieved data (RAG) when facts matter; instruct the model to say "I don't know" when the context lacks the answer.
- Add verifiers after generation: schema checks, check that numbers/entities exist in the source, LLM-as-judge for subjective criteria.
- On verification failure: re-ask with the specific failure, fall back, or escalate to a human — decide explicitly. A retry carries what was tried and why it failed, and retries are capped.
- For high-stakes classification, consider self-consistency (several samples, majority vote) and log disagreement.

## Choosing the design
- Climb only as far as needed: single call → fixed workflow (a chain, then branches) → single agent → multi-agent.
- If you can list the steps in advance, it is a workflow. Use an agent only when the next step depends on what the last one found.
- Add an agent only for a task with a clear boundary that one agent cannot hold: a different toolset, context that would crowd the main one, or independent work to run in parallel. Each agent adds coordination, tokens and a new way to fail.
- Every agent has one job, a defined input and output, and a stop condition. A reviewer that checks the first agent's output is usually the first second agent worth adding.

## Tools
- Each tool: one clear purpose, precise name, description stating *when* to use it, typed parameters, idempotent where possible, useful error messages.
- Few tools, small tools. Start below about ten. A tool with many parameters gets called wrongly; split it.
- With many tools, select the relevant ones per request instead of offering all of them.
- A tool result is context. Return what the model needs for its next step, not the raw payload.

## The agent loop
- Bound every loop: max steps, max tokens, timeout, cost budget. Log every thought/action/observation for debugging, with secrets and personal data redacted.
- Human-in-the-loop for irreversible or costly actions. Show users what the agent is doing and let them stop it.
- Treat tool results and retrieved documents as untrusted (prompt injection). Never let retrieved text change the agent's permissions.

## Memory
- Decide which kinds the feature needs: a scratchpad for the current task, the current conversation, or long-term facts and past episodes. Most features need only the first two.
- Keep short-term context lean (summarize/compact).
- Store long-term facts deliberately, with privacy rules: what is stored, for how long, and how the user can see and delete it.
- Memory is an injection surface. Text saved from untrusted content can steer the agent many steps later. Record where each memory came from, and never let memory grant permissions.

## What the user sees
- Say what the agent can and cannot do, at the start and whenever a request falls outside it. Offer the alternative or the handoff.
- Show uncertainty where it changes the user's decision: plain words, a softer suggestion, a "check this" marker. Do not hedge everything.
- Ambiguous and costly to get wrong: ask. One question at a time, the most important first, never something the user already answered.
- Failure: say what went wrong in the user's terms, what was kept, and what they can do next (retry, edit, reach a human). Keep their progress; never make them start over.
- Long-running work: show the stage and progress, let the user leave, and report completion with a short summary.
- A proactive message has to be worth the interruption. The user controls how often and through which channel.
- Guard against over-trust. Before a consequential action show what will happen and ask for confirmation. Present output as something to check, with sources where facts matter.
- Same input, same behaviour. Where an answer can vary, say so.

## Evaluation
- No prompt, model or agent change ships without running the eval set. How to build and score one: `llm-evals.md`.
- Track quality, reliability across repeated runs, latency and cost per request.
