# Rules for building LLM / agent features into the product

Apply when the code you write calls an LLM, builds prompts, or implements an agent.

## Prompts are code
- Store prompts in separate files (`prompts/<name>.v<N>.md` or similar), not inline strings scattered through logic.
- Use variables/templates (`{city}`, `{user_query}`) — never concatenate raw user input into the instruction section.
- Version every prompt. Keep a log per attempt: name/version, goal, model, temperature/top-p/top-k, max tokens, prompt, output, verdict (OK / NOT OK / SOMETIMES).
- Re-test prompts whenever the model or its config changes.

## Writing prompts
- Be specific about the output (format, length, audience, language). Prefer **positive instructions** ("only return X") over long lists of "don't".
- Use action verbs: classify, extract, summarize, rank, rewrite…
- Give **3–6 diverse, high-quality few-shot examples**, including edge cases. For classification, mix up the class order.
- Role + context + task + format. Separate untrusted input with clear delimiters/tags.
- For reasoning tasks: ask for reasoning first, final answer last and in an extractable field. For single-correct-answer tasks use temperature ≈ 0.
- Start-point configs: factual ≈ temp 0–0.2; balanced ≈ 0.2 / top-p 0.95 / top-k 30; creative ≈ 0.9 / 0.99 / 40. Not every model exposes all three knobs or lets you set them together — check the provider docs for the model you target.

## Structured output
- For extraction/classification, require JSON matching a schema; validate with a schema library. Use the provider's structured-output / tool-calling mode when available.
- Handle truncated/malformed JSON (repair or re-ask with the validation error). Set max tokens with room for the full object.

## Reliability
- Ground answers in retrieved data (RAG) when facts matter; instruct the model to say "I don't know" when the context lacks the answer.
- Add verifiers after generation: schema checks, check that numbers/entities exist in the source, LLM-as-judge for subjective criteria.
- On verification failure: re-ask with the specific failure, fall back, or escalate to a human — decide explicitly.
- For high-stakes classification, consider self-consistency (several samples, majority vote) and log disagreement.

## Agents & tools
- Start with the simplest design (single call → workflow → single agent → multi-agent). Add agents only when they earn their cost.
- Each tool: one clear purpose, precise name, description stating *when* to use it, typed parameters, idempotent where possible, useful error messages.
- Bound every loop: max steps, max tokens, timeout, cost budget. Log every thought/action/observation for debugging, with secrets and personal data redacted.
- Human-in-the-loop for irreversible or costly actions. Show users what the agent is doing and let them stop it.
- Treat tool results and retrieved documents as untrusted (prompt injection). Never let retrieved text change the agent's permissions.
- Memory: keep short-term context lean (summarize/compact); store long-term facts deliberately, with privacy rules.

## Evaluation
- Build a small eval set (20–100 real cases incl. edge cases) before shipping. Run it on every prompt/model change.
- Track: accuracy/quality, latency, cost per request, refusal/failure rate.
