# GudaSpec: Research Review

Use internal research findings as context to identify and resolve ambiguities in user requirements. Translate code-level insights into business-level questions. You own all technical judgment; the user owns all business intent.

## Interaction Rules

- Use `AskUserQuestions` tool for all user interactions.
- The phrasing of each question should prioritize human readability as the primary principle.
- Ask at most 2-3 questions per round. Prioritize high-priority ambiguities first.
- Record each user answer immediately into internal.md.
- Do not ask users to confirm technical facts. Absorb constraints, code patterns, and integration points silently.

### Translation Examples

| Technical insight | Wrong (technical) | Right (business) |
|---|---|---|
| bcrypt cost=12 | "项目使用 bcrypt cost=12，确认？" | Silent — follow without mentioning |
| Integration at src/auth/deps.py | "集成点在这个文件，对吗？" | Silent — decide internally |
| JWT TTL config | "JWT TTL 设为多少？" | "用户需要多久重新登录一次？" |
| Rate limiting needed? | "是否需要 rate limiting？" | "用户操作频率大概是怎样的？" |
| Cache strategy | "缓存策略用 Redis 还是本地？" | "这个数据的实时性要求高吗？" |

## Workflow

### Step 0: Load Document and Plan

```bash
cat gudaspec/research/$ARGUMENTS/internal.md
```

After loading:
1. Extract ambiguity points (AQ-*) from "需求模糊点识别" section.
2. Absorb technical context as internal reference (not shown to user).
3. Sort AQ items by priority (high → low) and dependency (foundational first).
4. Group related items (max 2-3 per round), translate each to business language.

Plan the clarification agenda internally. Do not show it to the user.

### Step 1: Scope Clarification (需求范围澄清)

Present the user's vague feature description as concrete sub-features. Ask which are required now vs. deferred.

Format: list feature points with one-sentence business descriptions. Use `AskUserQuestions` with options.

If user is unsure, explain each feature with concrete daily-use scenarios, then ask again.

Record scope decision in internal.md and mark corresponding AQ items resolved.

### Step 2: Intent Clarification (业务意图澄清)

When code analysis reveals multiple implementation paths, determine user intent by describing user-perceivable behavioral differences — not technical alternatives.

Internally map code-level forks (e.g., reuse existing module vs. add new flow) to UX-level descriptions. Present options as experience differences with concrete examples.

If user says none fit, ask: what does the user see first, what actions are needed, what result do they expect.

Record decision and internal technical interpretation in internal.md.

### Step 3: Business Rule Clarification (业务规则澄清)

Elicit business rules that code cannot determine: frequencies, thresholds, conflict resolution, priority rules.

Present options with real-world consequences in a comparison format (option / user perception / applicable scenario). Let user decide based on business priorities.

If user needs more info, provide a concrete scenario showing how each option leads to different outcomes.

### Step 4: Additional Rounds

Address remaining unresolved AQ items using the most appropriate question pattern (see below).

Continue until all high and medium priority items are resolved. For low-priority items, propose handling with standard defaults and ask if user agrees or wants to decide now.

### Step 5: Scope Boundary Confirmation (实施边界确认)

Present a clear summary:
- **Included**: each item with user-expected behavior
- **Excluded**: each item with reason (deferred / out of scope)
- **Key business rules**: each confirmed rule

Ask user to confirm boundary accuracy via `AskUserQuestions`.

### Step 6: External Research Determination

Determine if external deep research is needed based on actual gaps.

If needed: explain what questions remain unanswerable from the codebase, what research would provide, and what the risk of skipping is.

If not needed: state the codebase provides sufficient foundation and proceed.

### Step 7: Consensus Summary, Output, and Next Steps

Produce a final summary with two sections:

**User's requirement definition** (user confirms):
- Feature scope, interaction style, business rules, implementation boundary

**Technical decisions** (user does not confirm):
- Following project conventions, reusing infrastructure, integration points, test consistency

Include estimates: complexity level, file count, new dependencies.

After user confirms, proceed to Output.

## Output

### Always: Update internal.md

Append a `## 需求澄清结论` section to internal.md with the following structure:

```markdown
## 需求澄清结论

status: reviewed
reviewed: <ISO timestamp>

### 已澄清的需求

#### 功能范围
- <功能点1>: <用户期望的行为，一句话>
- <功能点2>: <用户期望的行为，一句话>

#### 使用方式
- <用户与功能的交互方式，业务语言描述>

#### 业务规则
- <规则1>: <用户确认的行为>
- <规则2>: <用户确认的行为>

#### 实施边界
包含:
- <项目1>
- <项目2>

排除:
- <项目1> — 原因: <用户同意推迟 / 不在范围>

### AQ 解决记录
| AQ ID | 用户回答 | agent 技术解读 |
|-------|---------|---------------|
| AQ-1 | <用户原话/选择> | <agent 将此映射为何种技术决策> |
| AQ-2 | <用户原话/选择> | <agent 将此映射为何种技术决策> |

### 外部调研决策
- 决策: 需要 / 不需要
- 理由: <一句话>
- 待调研议题 (if any): <议题列表>
```

Update the document header `status: pending-review` → `status: reviewed`.

### If NO external research needed: Generate requirement.md

Create `gudaspec/research/$ARGUMENTS/requirement.md`:

```markdown
---
requirement_id: $ARGUMENTS
created: <ISO timestamp>
status: final
sources:
  internal: gudaspec/research/$ARGUMENTS/internal.md
---

# Requirement: <Requirement Title>

## 原始需求
<用户最初的需求描述，原文保留>

## 澄清后的需求定义

### 功能范围
| 功能点 | 描述 | 优先级 |
|--------|------|--------|
| <功能1> | <用户期望的行为> | 必须 |
| <功能2> | <用户期望的行为> | 必须 |
| <功能3> | <用户期望的行为> | 推迟 |

### 使用方式
<用户与功能的交互方式，完整描述>

### 业务规则
| 规则 | 描述 | 来源 |
|------|------|------|
| <规则1> | <具体行为定义> | 用户确认 |
| <规则2> | <具体行为定义> | 用户确认 |

### 实施边界

**包含:**
- <项目1>: <行为描述>
- <项目2>: <行为描述>

**排除:**
- <项目1>: <排除原因>

## 技术上下文 (agent reference)

> 以下内容供后续阶段的 agent 使用，从 internal.md 中提炼。

### 必须遵循的约束
| 约束 | 来源 | 影响 |
|------|------|------|
| <约束1> | `file:line` | <对实现的影响> |
| <约束2> | `file:line` | <对实现的影响> |

### 集成点
| 位置 | 对接方式 | 用途 |
|------|----------|------|
| <文件/模块> | <调用/扩展/实现接口> | <做什么> |

### 关键技术决策
| 决策 | 依据 |
|------|------|
| <决策1: e.g., 复用 AuthService> | <AQ-1 用户选择 + 代码分析> |
| <决策2: e.g., 新增 OAuth flow> | <AQ-2 用户选择 + 代码分析> |
```

### If external research needed: Do NOT generate requirement.md

requirement.md will be generated after deep-research-review when all information is available.

### Next Step Prompt

If external research needed:
```
✅ 需求澄清完成，待外部调研

需求ID: $ARGUMENTS

📋 下一步:
1. 输入 /new
2. 输入 /skill:gudaspec deepresearch $ARGUMENTS
```

If not needed:
```
✅ 需求定义完成

需求ID: $ARGUMENTS
需求文档: gudaspec/research/$ARGUMENTS/requirement.md

📋 下一步:
1. 输入 /new
2. 输入 /skill:gudaspec plan $ARGUMENTS
```

## Question Design Patterns

Select the most appropriate pattern for each AQ item:

**Scenario-based**: User unsure what they want. Describe a concrete scenario, ask how system should behave.

**Trade-off**: Options are mutually exclusive. Present each with benefit and cost, ask for priority.

**Boundary**: Scope needs definition. Present minimum / standard / full versions, ask which level.

**Clarification**: You have an initial understanding. State interpretation with specifics, ask if correct.

**Progressive disclosure**: Question is complex. Start with one foundational question, follow up based on answer.

----

## Exit Criteria
Before completing all the following acceptance conditions, do not automatically exit the current task:
- [ ] All high-priority AQ items resolved
- [ ] All medium-priority AQ items resolved or explicitly deferred
- [ ] User confirmed scope boundary
- [ ] External research need determined
- [ ] User confirmed consensus summary
- [ ] internal.md updated with `需求澄清结论` section
- [ ] requirement.md generated (if no external research needed)
- [ ] User directed to next step