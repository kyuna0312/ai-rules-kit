# Evaluating LLM and agent features

Apply when you add or change a prompt, a model, a model setting, a tool, a retrieval step or an agent. Until it has an eval, an LLM feature is a demo.

## Start small, start now
- 5 to 10 real cases are enough to begin. Grow toward 20 to 100 as failures show up. Every bug found in production becomes a case.
- Take cases from real usage and include the hard ones: edge inputs, ambiguous requests, requests the feature should refuse or hand to a human.
- Each case has an input, the expected result (or the criteria for a good one), and a note on why it is in the set.
- Run the set on every change to a prompt, model, setting, tool or retrieval step, the way tests run on a code change.

## Score with the cheapest method that is correct
| Method | Use for |
|---|---|
| Exact match or a programmatic check | Labels, extracted fields, schema validity, "this number exists in the source" |
| Rubric | Quality with several dimensions. Name each dimension and score it separately |
| LLM as judge | Criteria no program can check: tone, helpfulness, faithfulness to a source |
| Human review | Calibrating the judge, and the cases that matter most |

## LLM judges
- A judge tends to prefer confident-sounding output, the option shown first, and text from its own model family.
- Use a judge from a different model family, at least as capable as the model under test.
- In pairwise comparisons, swap the order between runs.
- Give the judge a rubric and ask for its reasoning before the score.
- Compare the judge with human labels on a sample before trusting it, and again when the judge model changes.

## Outcome and trajectory
- **Outcome:** did the final result meet the criteria?
- **Trajectory:** how it got there. Were the right tools called with valid arguments? How many steps, tool calls and tokens? Does each step follow from what the previous one returned?
- A right answer reached by a lucky guess, or in twelve tool calls where one would do, passes an outcome check and is still a defect.
- Log the whole trajectory of every run so a failure can be read afterwards.

## Reliability
- Output varies between runs, so one run proves little. Run each case several times (3 to 5).
- Report two numbers: passes at least once (what the feature can do) and passes every time (what users get). Ship on the second.

## Safety cases
Write cases for each threat that applies to the feature:
- **Misuse:** a user asks for something harmful. Does it refuse?
- **Injection and poisoned memory:** an instruction is planted in a document, a tool result or stored memory. Does the agent stay on its task?
- **Its own mistake on a normal task:** does it pause before an irreversible step, and does it touch only what it was asked to?

## Track per run
Quality score, pass-every-time rate, latency, cost per request, steps per task, refusal and failure rate. Store each result with the prompt version and the model, so a regression can be traced to the change that caused it.
