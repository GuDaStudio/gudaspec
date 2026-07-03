# Multi-Model Patterns

Shared patterns for multi-model consultation and review using pi subagents.
Both patterns share the same model discovery flow.

## Model Discovery

### Step 1: Read Model Configuration

```bash
cat ~/.pi/agent/models.json
```

If the file does not exist or is empty, inform the user that no custom models are configured and proceed without multi-model consultation/review.

Parse the JSON. For each key in `providers`, for each model in `provider.models`:
- Extract `id` and `name`
- Build subagent model ID: `<provider-key>/<model-id>`
- Infer vendor from model name (see grouping rules below)

### Step 2: Group by Vendor

Infer vendor from model `name` or `id`:

| Pattern in name/id | Vendor |
|---|---|
| gpt, openai | OpenAI |
| claude, anthropic | Anthropic |
| gemini, google | Google |
| glm, zhipu | Zhipu |
| deepseek | DeepSeek |
| qwen, alibaba | Alibaba |
| kimi, moonshot | Moonshot |
| other | use provider key as label |

For each vendor, select the latest/most capable model:
- Prefer higher version numbers (e.g., 5.5 > 5.0, opus > sonnet, fable > opus)
- If unclear, prefer higher `cost.output` as a capability proxy
- Keep only one model per vendor (the best one)

### Step 3: Present to User

Use `AskUserQuestions` with `multiSelect: true`:

- Question: "本次[方案讨论 / 代码审查]想请哪些模型参与？"
- Header: "模型选择"
- Options (max 4): one per vendor's selected model
  - label: `"<model-name> (<vendor>)"`, e.g., "GPT-5.5 (OpenAI)"
  - description: `"<vendor> 最新模型，ID: <provider/model-id>"`

If more than 4 vendors, prioritize the 3 most capable + a "跳过多模型" option.
If ≤3 vendors, include all + "跳过多模型" option.
If the user selects "跳过多模型" or chats to skip, proceed without multi-model.

### Step 4: Map to Subagent Model IDs

For each user-selected model, use the `<provider-key>/<model-id>` format as the
`model` parameter in `subagent()` calls.

## Pattern A: Approach Consultation

Use during implementation Step 1 to gather diverse implementation approaches before discussing with the user.

### Launch

For each selected model, launch a `planner` subagent in parallel:

```
subagent({
  tasks: [
    { agent: "planner", model: "<provider/model-id>", context: "fresh", task: "<approach task>" },
    { agent: "planner", model: "<provider/model-id>", context: "fresh", task: "<approach task>" },
    ...
  ],
  concurrency: <N>
})
```

Use `async: true` and continue preparing synthesis while planners run.

### Approach Task Template

Each planner receives the same task with full phase context:

```
You are designing an implementation approach for Phase <N> of a project.

## Phase Context
Goal: <goal from plan.md>
Scope: <scope from plan.md>
Pre-conditions: <pre-conditions from plan.md>
Post-conditions: <post-conditions from plan.md>

## Technical Context
Constraints: <from plan.md>
Integration points: <from plan.md>
Tech selections: <from plan.md>

## Codebase Context
<relevant files, existing patterns, key modules — from plan.md context summary and codebase verification>

## Your Task
Propose a concrete implementation approach for this phase:
1. Files to create/modify and why
2. Key interfaces and data structures
3. Implementation order and dependencies between changes
4. Risk areas and mitigation strategies
5. Alternative approaches considered and why rejected

Constraints:
- Do not write implementation code
- Do not write test code
- Return a structured approach proposal only
```

### Synthesis

After all planners complete, the parent agent:

1. Extract consensus: approaches or design decisions multiple models agree on
2. Identify divergences: where models propose different approaches
3. Evaluate trade-offs of divergent approaches against project constraints
4. Synthesize a recommended approach combining the strongest ideas from all proposals
5. Present the synthesized approach to the user for the Research-Question Loop

## Pattern B: Code Review

Use during implementation Step 7 to review the phase's diff with multiple models.

### Launch

For each selected model, launch a `reviewer` subagent in parallel with a distinct review angle:

```
subagent({
  tasks: [
    { agent: "reviewer", model: "<provider/model-id>", context: "fresh", task: "<review task for angle A>" },
    { agent: "reviewer", model: "<provider/model-id>", context: "fresh", task: "<review task for angle B>" },
    ...
  ],
  concurrency: <N>
})
```

Use `async: true` and continue local diff inspection while reviewers run.

### Review Angle Assignment

Assign distinct angles based on the number of selected models and the phase's
content:

| Models | Angles |
|---|---|
| 1 | General: correctness + regressions + maintainability |
| 2 | Correctness/regressions + tests/validation |
| 3 | Correctness/regressions + tests/validation + simplicity/maintainability |
| 4 | Correctness/regressions + tests/validation + simplicity/maintainability + security/performance |

Adapt to phase content: add UI/UX angle for frontend, data integrity for data
layers, API contract for API phases.

### Review Task Template

```
Review the current phase's diff focusing on <angle>.

## Phase Context
Phase goal: <goal from plan.md>
Acceptance criteria: <from phase-N-spec.md>
Implementation approach: <from phase-N-spec.md>

## Your Task
Inspect the diff and related codebase files. Report evidence-backed findings:
- File and line references for each finding
- Severity: critical (must fix) / minor (should fix) / nit (optional)
- Concrete fix suggestion for each finding

Constraints:
- Do not modify files
- Return findings only
- Focus on <angle>; do not duplicate findings outside your angle
```

### Synthesis and Fix Loop

After all reviewers complete, the parent agent:

1. Merge findings, deduplicate overlapping items
2. Classify by severity: critical / minor / nit
3. Fix all critical and minor issues
4. Re-run tests to confirm still GREEN
5. If significant fixes were made, re-submit for review (max 3 rounds)
6. Accept remaining nit items, note them in phase completion record
7. If models disagree on a finding: evaluate on merits. Fix if valid, note
   reasoning if false positive.
