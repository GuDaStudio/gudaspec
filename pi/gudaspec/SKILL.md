---
name: gudaspec
description: 'GudaSpec project workflow toolkit based on RPI (Research-Plan-Implementation) methodology with multi-model collaboration and TDD. Use when the user mentions "gudaspec", "spec init", "spec research", "spec review", "spec plan", "spec implementation", or asks to manage project specifications. Subcommands: init, research, research-review, deepresearch, deepresearch-review, plan, implementation.'
argument-hint: "<subcommand> [args...]   subcommands: init | research | research-review | deepresearch | deepresearch-review | plan | plan-review | implementation"
disable-model-invocation: true
---

# GudaSpec Workflow

Locate and read the complete content of the file associated with the $0 subcommand according to the following table.

| Subcommand | Description | Reference |
|------------|-------------|-----------|
| `init` | Initialize GudaSpec environment | [references/init.md](references/init/init.md) |
| `research` | Internal codebase research | [references/research.md](references/research/research.md) |
| `research-review` | Clarify requirements through guided questions | [references/research-review.md](references/research/research-review.md) |
| `deepresearch` | External problem domain research | [references/deepresearch.md](references/research/deepresearch.md) |
| `deepresearch-review` | Synthesize external research with requirements | [references/deepresearch-review.md](references/research/deepresearch-review.md) |
| `plan` | Decompose requirement into phases with architecture design | [references/plan.md](references/plan/plan.md) |
| `implementation` | Per-phase execution: multi-model consultation, TDD, and review | [references/implementation.md](references/implementation/implementation.md) |

## Routing Rules

1. Identify the subcommand
2. Load the corresponding file from `references/<init-resarch-plan-implementation>` listed above
3. Pass argumens as context to the subcommand instructions
4. If subcommand is idetified faild or not in the table above, list all available subcommands with descriptions

## Example Invocations

- `/skill:gudaspec init` → loads `references/init/init.md`
- `/skill:gudaspec research` → loads `references/research/research.md`, user describes requirement
- `/skill:gudaspec research-review <requirement-id>` → loads `references/research/research-review.md`
- `/skill:gudaspec deepresearch <requirement-id>` → loads `references/research/deepresearch.md`
- `/skill:gudaspec deepresearch-review <requirement-id>` → loads `references/research/deepresearch-review.md`
- `/skill:gudaspec plan <requirement.md path>` → loads `references/plan/plan.md`
- `/skill:gudaspec plan-review <requirement-id>` → loads `references/research/plan-review.md`
- `/skill:gudaspec implementation <plan.md path> [Phase N]` → loads `references/implementation/implementation.md`
