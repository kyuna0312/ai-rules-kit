---
name: prompt-craft
description: Design, write, debug or improve an LLM prompt or system prompt for a product feature (classification, extraction, summarization, chatbot, agent, RAG answer, JSON output). Use when the user asks to write a prompt, improve a prompt, make an LLM return JSON, pick temperature/top-p, add few-shot examples, or fix inconsistent/hallucinated LLM output.
---

# Prompt craft

## 1. Gather (ask if missing)
Goal in one sentence · target model · input shape · desired output format · quality bar · 3+ real example inputs.

## 2. Draft using this skeleton
```
<role>You are a {role} for {product}.</role>
<context>{stable background the model needs}</context>
<task>{action verb: classify, extract, summarize, rank, rewrite…} … Be specific about length, language, audience.</task>
<rules>Positive instructions first ("Only return …"). Constraints only for safety/format.</rules>
<examples>3–6 diverse examples incl. edge cases; mix class order</examples>
<output_format>JSON schema or exact template</output_format>
<input>{{user_input}}  ← untrusted, delimited</input>
```

## 3. Pick a technique
| Situation | Technique |
|---|---|
| Simple, well-known task | Zero-shot |
| Specific format/style needed | Few-shot (3–6 examples) |
| Multi-step reasoning / math | Chain-of-thought, answer last in a separate field, temp 0 |
| High-stakes label | Self-consistency: N samples, majority vote |
| Needs background knowledge | Step-back: ask the general question first, feed answer as context |
| Needs external data/actions | ReAct / tool calling with bounded steps |
| Facts must be correct | RAG + "say you don't know if not in context" |
| The prompt has stopped improving | Have a model write 5–10 variants of the instruction, score each on the eval cases, keep the best |

## 4. Configure
Factual/extraction: temp 0–0.2 · Balanced: 0.2 / top-p 0.95 / top-k 30 · Creative: 0.9 / 0.99 / 40. Not every model exposes all three knobs or lets you set them together: check the provider docs. Set max tokens to fit the full output (truncated JSON breaks parsers). A token limit cuts output off, it does not shorten it: ask for the length in the prompt.

## 5. Test & document
- Run against the examples + edge cases; record each attempt: name/version, goal, model, temperature/top-p/top-k, max tokens, prompt, output, verdict (OK / NOT OK / SOMETIMES), notes.
- Run each case 3+ times. A prompt that passes only some runs is SOMETIMES, not OK.
- For retrieval prompts, also record the query, the chunk settings and the chunks that were inserted.
- Change one thing at a time. Keep the winning prompt in its own versioned file, not inline in code.
- Add a validator (schema / entity check) and decide what happens on failure (re-ask, fallback, human).

## 6. Deliver
The final prompt file, recommended config, the eval table, and known failure modes. The eval cases go into the project's eval set (`.agents/rules/llm-evals.md`) so the prompt is re-tested on every model change.
