# GudaSpec: Plan

Read the clarified requirement document, analyze relevant codebase sections, and produce a phased implementation plan. The plan defines phase structure, global architecture, and dependencies — but NOT detailed per-file specs or test files. Those are generated per-phase during implementation with user alignment.

## Decision Boundary

| User decides | Agent decides |
|---|---|
| Test investment level | How to decompose into phases, what goes in each |
| Phase delivery priority | Global architecture design, module interactions |
| Final go/no-go (proceed to implementation) | Phase goals, scopes, dependencies, context summaries |

Do not ask users to review file-level implementation specs, test specs, or interface definitions. Those are designed per-phase during implementation with user involvement through approach discussion.

## Workflow

### Step 0: Load Requirement Document

```bash
cat gudaspec/research/$ARGUMENTS/requirement.md
```

If file not found, prompt user to provide path.

Extract: clarified requirements (scope, interaction, business rules, boundary) and technical context (constraints, integration points, tech selections, dependencies).

### Step 1: Codebase Verification

Read all source files referenced in requirement.md's integration points and constraints. Verify:
- Referenced files still exist at stated locations
- Interfaces and patterns match current code
- No conflicting changes since research phase

If discrepancies found, adapt silently unless a discrepancy invalidates a user's business decision.

If test_level >= 1 will likely be selected, also extract project test conventions: framework/runner, directory structure, naming conventions, common fixtures, assert style. Select 1-2 representative test files as style references. Include these in the plan's technical context for the implementation agent to use during per-phase test generation.

### Step 2: Test Strategy Selection

Present recommendation with business reasoning:

```
我推荐的测试策略: Level <X>

Level 0 — 标准验证: 运行现有测试 + 手动检查。适合简单修复、配置变更。
Level 1 — TDD: 先写测试再实现。适合功能开发、API、业务逻辑。（推荐默认）
Level 2 — TDD + Property: 额外用随机输入发现边界情况。适合安全功能、数据处理。

基于您的需求特点（<一句话理由>），我建议 Level <X>。
```

Use `AskUserQuestions` with options: Level 0 / Level 1 (推荐) / Level 2 / 按你的推荐。

### Step 3: Design Implementation Architecture

Internally design (not shown to user):
- New modules/classes/interfaces to create
- Module interaction patterns and data flow
- Core data model
- Key interfaces that span multiple phases
- Dependency graph between major changes

This is the global architecture that constrains all phases. Individual phase details (file-level specs, interface definitions, behavior specs) are designed during implementation per-phase through multi-model consultation and user discussion.

### Step 4: Decompose into Phases

Divide implementation into phases. Design principles:
- Dependency order: foundations first
- Independent verifiability: each phase produces testable output
- Context window fit: each phase's relevant files fit in one session
- Logical cohesion: each phase has a clear, nameable goal
- Each phase should be completable in one `/new` session
- Each phase has verifiable success criteria before proceeding to the next
- Each phase includes enough context summary for a fresh agent to understand
  the situation without reading other phases
- Phase N+1's pre-conditions = Phase N's post-conditions
- If a phase touches too many files to fit in context, split further

For each phase, define:
- Goal: one sentence, business-language
- Scope: what's included and excluded (at feature/behavior level, not file
  level)
- Pre-conditions: what must be true before starting
- Post-conditions: what will be true after completion
- Context summary: architectural decisions, integration points, relevant patterns — enough for the implementation agent to have a meaningful approach discussion without reading other phases

### Step 5: Present Plan Summary to User

Present only the high-level phase structure in business terms:
- Phase number and business-language goal
- User-perceivable outcome after each phase
- Dependency flow between phases
- Estimated total scope (rough file count and test count)

Do not show file lists, interface definitions, or behavior specs.

Use `AskUserQuestions` to confirm delivery priority. Options: 符合按此顺序 / 调整顺序 / 先只做 Phase 1 / 没问题开始吧。

This is the user's only review of the plan — confirming delivery priority, not technical content.

### Step 6: Save Plan Document

Use the [template](./plan-template.md) as the output structure. Save to: `gudaspec/plans/$ARGUMENTS/plan.md`

The plan contains:
- Requirement summary
- Technical context (constraints, integration points, tech selections, test conventions)
- Test strategy
- Phase overview table
- Per-phase: goal, scope, pre-conditions, context summary, success criteria, post-conditions
- Rollback strategy

NOT included (generated during implementation):
- Detailed file-level specs
- Interface definitions
- Test files
- Behavior specs

### Step 7: Completion Output

```
✅ 实施计划已生成

需求ID: $ARGUMENTS
计划文档: gudaspec/plans/$ARGUMENTS/plan.md

计划摘要:
• Phase 数量: <N>
• 测试策略: Level <X>
• 全局架构: <一句话描述>

📋 下一步:
1. 输入 /new
2. 输入 /skill:gudaspec implementation $ARGUMENTS
3. 每个 phase 会进行: 多模型方案讨论 → 验收标准 → TDD → 多模型 review
```

## Exit Criteria
Before completing all the following acceptance conditions, do not automatically exit the current task:
- Requirement document fully read and understood
- All referenced source files verified against current codebase
- Test strategy selected by user
- Phases decomposed with goals, scopes, dependencies, and context summaries
- Phase delivery priority confirmed by user
- plan.md saved with phase skeleton + global constraints
- User directed to next step (implementation)
