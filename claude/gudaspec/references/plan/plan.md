# GudaSpec: Plan

Read the clarified requirement document, analyze relevant codebase sections, and produce a phased implementation plan. Each phase is a self-contained execution unit — the implementation agent executes with zero decisions after a `/clear`.

## Decision Boundary

| User decides | Agent decides |
|---|---|
| Test investment level (how much testing rigor) | Which tests to write, what they test |
| Phase delivery priority (what ships first) | How to decompose into phases, what goes in each |
| Final go/no-go (proceed to implementation) | File changes, interfaces, behavior specs, dependency order |

Do not ask users to review implementation specs, test specs, or file change lists. All technical design is agent's responsibility.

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

If test_level >= 1 will likely be selected, also extract project test conventions: framework/runner, directory structure, naming conventions, common fixtures, assert style. Select 1-2 representative test files as style references.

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
- Modifications to existing code
- Data model changes, module interaction patterns
- Dependency graph between changes

### Step 4: Decompose into Phases

Divide implementation into phases. Design principles:
- Dependency order: foundations first.
- Independent verifiability: each phase produces testable output.
- Context window fit: each phase's relevant files fit in one session.
- Logical cohesion: each phase has a clear, nameable goal.
- Each phase should be completable in one `/clear` session.
- Each phase has verifiable success criteria before proceeding to the next.
- Each phase includes enough context summary for a fresh agent to understand the situation without reading other phases.
- Phase N+1's pre-conditions = Phase N's post-conditions.
- If a phase touches too many files to fit in context, split further.

### Step 5: Present Plan Summary to User

Present only the high-level phase structure in business terms:
- Phase number and business-language goal
- User-perceivable outcome after each phase
- Dependency flow between phases
- Estimated total file changes and test count

Do not show implementation specs, file lists, or interface definitions.

Use `AskUserQuestions` to confirm delivery priority. Options: 符合按此顺序 / 调整顺序 / 先只做 Phase 1 / 没问题开始吧。

This is the user's only review of the plan — confirming delivery priority, not technical content.

### Step 6: Generate Detailed Phase Specs and Test Files

For each phase, repeat the following:

**6.1** Design the full implementation spec internally: file creates/modifies, interface definitions, behavior specs, reference patterns, constraint reminders.

**6.2** If test_level >= 1 and this phase introduces new testable behavior, write the test file directly. Use the guidelines in [test-writer-prompt.md](./test-writer-prompt.md) as reference for structure and conventions.

After writing each test file:
- Verify it follows project test conventions
- Verify all behavior specs are covered
- Verify no implementation code is included
- Run the test file to confirm all tests fail (RED state)

If test_level == 2, additionally write property-based tests following the property test section in the template.

**6.3** Write the phase spec into plan.md. The test section references the generated file path and lists test cases — does not inline the full test code.

For the final phase, if cross-phase integration tests are needed, note that the implementation agent writes them during that phase (since all prior phases' output must exist first).

### Step 7: Save Plan Document

Use the [template](./plan-template.md) as the output structure. Save to: `gudaspec/plans/$ARGUMENTS/plan.md`

### Step 8: Completion Output

```
✅ 实施计划已生成

需求ID: $ARGUMENTS
计划文档: gudaspec/plans/$ARGUMENTS/plan.md

测试文件:
<list generated test files with path and test count>

计划摘要:
• Phase 数量: <N>
• 测试策略: Level <X>
• 总文件变更: <Y> 个
• 测试文件: <Z> 个（已生成，全部 RED）

📋 下一步:
1. 输入 /clear
2. 输入 /gudaspec implementation $ARGUMENTS
```

## Exit Criteria

- Requirement document fully read and understood
- All referenced source files verified against current codebase
- Test strategy selected by user
- Phase delivery priority confirmed by user
- All phases designed with complete implementation specs
- Test files generated and verified RED (if test_level >= 1)
- Each phase verified as self-contained (executable after /clear with zero decisions)
- plan.md saved to gudaspec/plans/$ARGUMENTS/plan.md
- User directed to next step