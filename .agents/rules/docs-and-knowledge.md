# Docs and knowledge

Apply when a change alters behaviour, records a decision, or teaches you something the next person or agent would otherwise rediscover.

## One home per kind of knowledge
| What | Where |
|---|---|
| How to install, run and use the project | `README.md` |
| Rules every agent must follow | `AGENTS.md` (short) and `.agents/rules/` (detail) |
| Why a decision was made | `docs/adr/NNNN-title.md` |
| How a subsystem works | `docs/<area>.md` |
| How the UI is built (tokens, components, patterns) | `docs/system-design/`, see `ui-design-system.md` |
| A procedure that repeats | `.agents/workflows/` |
| A trap specific to this project | `AGENTS.md` §9, one line |
| API reference | Generated from the code, never written by hand |
| Task status and plans | The issue or PR, not a file in the repo |

One fact lives in one place. Everywhere else links to it. A copied fact goes stale in the copy nobody remembers.

## When to write
- Behaviour changed: update the doc that describes it in the same change.
- A decision had real alternatives and is costly to reverse: write an ADR.
- Something non-obvious cost you real time: add one line to `AGENTS.md` §9.
- Do not document what the code, types or tests already say. Do not create plan or analysis files unless asked.

## ADRs
- Sections: Status, Context, Decision, Consequences. One page.
- Record the alternatives you rejected and why. That is the part nobody can reconstruct later.
- Never edit an accepted ADR to change the decision. Write a new one and mark the old one `Superseded by NNNN`.

## How to write
- Lead with what the reader needs to do. Background comes after, if at all.
- Every command is copy-pasteable and was run before it was written down.
- State the version when a fact depends on one.
- Diagrams as text (Mermaid or similar) so they diff and can be reviewed.
- Translations: one language is the source. Update the translation in the same change, or mark it stale at the top.

## Keeping docs true
- A wrong doc is worse than a missing one. When you find one, fix it, delete it, or report it. Do not work around it silently.
- When a doc and the code disagree, the code is what runs. Follow the code and report the mismatch.
- Removing a feature removes its docs in the same change.
- No secrets, customer data or internal credentials in docs, examples or screenshots.

## Agent memory is not project knowledge
- What the team needs to know goes in the repo, where every person and every agent can read it.
- An agent's private memory and chat history are scratch. Nothing the project depends on may exist only there.
