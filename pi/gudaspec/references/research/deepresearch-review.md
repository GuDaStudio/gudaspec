# GudaSpec: Deep Research Review

Synthesize external research findings with already-clarified requirements. The agent analyzes all technical findings internally, forms recommendations, and presents them to the user with business-level reasoning. The user confirms recommendations or overrides based on factors the agent cannot know (team expertise, vendor relationships, organizational preferences).

## Interaction Rules

- Use `AskUserQuestions` tool for all user interactions.
- Present technology recommendations with business reasoning, not raw technical comparisons.
- The user's role is to confirm or override recommendations, not to evaluate technical tradeoffs.
- At most 2-3 questions per round.
- Record each user answer and its technical interpretation immediately into internal.md.

### Presentation Principle

Agent does the analysis. User gets the conclusion with reasoning.

| Wrong | Right |
|---|---|
| 8-dimension comparison table of Option A vs B vs C | "I recommend A because [business reason]. Alternative is B if [condition]." |
| "Graph API uses REST, EWS uses SOAP/XML..." | "Graph API fits your project's existing style and has stronger long-term support." |
| "HS256 is symmetric, RS256 is asymmetric..." | "The recommended approach follows security best practices and works with your existing code." |
| "Choose retry strategy: exponential backoff vs linear vs..." | Silent — agent adopts best practice directly |

### Decision Boundary

| Finding type | Who decides | How presented |
|---|---|---|
| Core technology selection | Agent recommends, user confirms | Recommendation + business reasoning + alternative |
| Implementation detail | Agent decides | Silent |
| Best practice adoption | Agent decides | Silent (unless it affects timeline/cost) |
| Risk mitigation design | Agent decides | Silent (unless user-perceivable impact) |
| Cost implication | User decides | Business impact with numbers |
| Timeline implication | User decides | Business trade-off |
| Scope change from external constraint | User decides | What changed and options |
| UX change from original agreement | User decides | User-perceivable difference |

## Workflow

### Step 0: Load Documents and Analyze

```bash
cat gudaspec/research/$ARGUMENTS/internal.md
cat gudaspec/research/$ARGUMENTS/external.md
```

After loading:
1. Review `需求澄清结论` from internal.md — this is the agreed baseline.
2. Absorb all external findings.
3. For each research topic, analyze options against internal constraints and form a recommendation with reasoning.
4. Classify each finding by Decision Boundary table.
5. Build the user-facing agenda: technology recommendations to confirm + business-impacting findings to decide.
6. Implementation details and best practices: adopt silently.

Internal planning output (not shown to user):
```
Recommendations to present:
- REC-1: <topic> → recommend <choice>, reason: <business reasoning>
- REC-2: <topic> → recommend <choice>, reason: <business reasoning>

Business impacts to surface:
- BI-1: <finding> → impact: <scope/cost/timeline/UX>

Silently adopted:
- SA-1: <best practice / implementation detail> — reason: <why>
```

### Step 1: Technology Recommendations

For each core technology decision, present the agent's recommendation with business reasoning.

**Strategy**: Lead with the recommendation. Provide the reasoning in terms the user can relate to (project fit, long-term support, team effort, cost). Offer the primary alternative briefly. Do not present a full comparison matrix.

**Format**:
```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
🎯 技术选型: <选型主题>
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

我的推荐: <方案名称>

【为什么推荐这个】
• <业务原因1: e.g., 与项目现有风格一致，降低维护成本>
• <业务原因2: e.g., 官方长期支持，不用担心废弃>
• <业务原因3: e.g., 开发时间更短，预计节省 N 天>

【备选方案】
<方案B>: <一句话描述>
适用于: <在什么情况下应该选这个，e.g., 如果你们团队已经有 X 的使用经验>
```

Use `AskUserQuestions`:
```
question: "关于 <选型主题>，我推荐 <方案A>。您的想法？"
options: [
  "同意，按推荐方案",
  "我倾向备选方案（请说明原因）",
  "我有其他偏好，想讨论一下",
  "能再解释一下推荐理由吗？"
]
```

**If user wants more explanation**, provide one level deeper — still in business terms:
```
补充一下推荐理由：

<方案A> 对您意味着：
• <用户可感知的好处1>
• <用户可感知的好处2>

如果选 <方案B>：
• <用户可感知的差异1>
• <用户可感知的差异2>

核心区别在于：<一句话总结关键差异，用业务语言>
```

**If user has different preference**, respect it and assess feasibility:
```
了解。使用 <用户偏好> 的话，我需要确认几点：
• <该选择与内部约束的兼容性 — 用业务语言>
• <对实施范围/时间的影响>

<如果兼容> 没问题，可以按您的偏好实施。
<如果有冲突> 这个选择会导致 <业务影响>，您接受吗？
```

### Step 2: Business Impact Decisions

For findings that change scope, cost, timeline, or UX, present the impact and let user decide.

**Scope change** — when external constraints limit previously agreed features:
```
在调研中我发现，<功能点> 存在一个限制：
<用业务语言描述限制的实际效果>

处理方式：
A. 去掉这个功能点，其他不受影响
B. 用替代方式实现（<描述替代效果>）
C. 仍然可以做，但需要 <额外代价>
```

**Cost implication**:
```
实现 <功能> 需要使用外部服务：
• 预计月费用：<金额范围>
• 免费额度：<额度描述>

这个费用可以接受吗？
```

**Timeline implication**:
```
推荐方案比最简方案多 <N天>，换来的是 <业务收益>。
也可以先用快速方案上线，后续再升级。

您更看重上线速度还是一步到位？
```

**UX change**:
```
关于之前确认的 <使用方式>，有一个调整：
<描述用户会感知到的变化>

例如：<具体场景>

可以接受吗？
```

Use `AskUserQuestions` with clear options for each. If no business-impacting findings exist, skip this step and state: "调研结果与之前确认的需求完全兼容，无需调整。"

### Step 3: Scope Boundary Update

If any recommendations or business impacts led to scope changes, present an updated boundary:

```
基于调研和您的选择，实施范围有以下调整：

【与之前一致】
• <未变的功能点>

【调整项】
• <变化的功能点> — 原因: <一句话>

【新增注意事项】
• <用户需感知的限制或变化>
```

Ask user to confirm via `AskUserQuestions`.

If no changes, state: "实施范围与之前确认的一致，无需调整。" and proceed.

### Step 4: Final Consensus

Produce the final summary with three sections:

**User's requirement definition** (confirmed across both review phases):
- Feature scope, interaction style, business rules, implementation boundary
- Any scope adjustments from this phase

**Technology direction** (user confirmed recommendations):
- Each recommendation the user agreed to, in one line
- Any user overrides with their reasoning

**Agent's internal decisions** (user does not confirm):
- Implementation details, best practices adopted, risk mitigations designed

Include estimates: complexity level, file count, new dependencies, timeline.

Ask user to confirm via `AskUserQuestions`.

## Output

### Update internal.md

Append a `## 外部调研结论` section:

```markdown
## 外部调研结论

reviewed: <ISO timestamp>

### 技术选型记录

| ID | 选型主题 | 推荐方案 | 用户决策 | 用户理由 (如有) |
|----|----------|----------|----------|-----------------|
| REC-1 | <主题> | <推荐> | 同意/选择备选/自定义 | <用户原话> |
| REC-2 | <主题> | <推荐> | 同意/选择备选/自定义 | <用户原话> |

### agent 内部决策

| ID | 决策 | 选择 | 理由 |
|----|------|------|------|
| SA-1 | <实现细节> | <选择> | <技术评估> |
| SA-2 | <最佳实践> | <采纳> | <为什么适用> |

### 风险及缓解

| ID | 风险 | 缓解措施 | 用户可感知的影响 |
|----|------|----------|-----------------|
| RK-1 | <风险> | <方案> | <影响，或"无"> |

### 业务影响决策

| BI ID | 影响描述 | 用户选择 | 技术解读 |
|-------|---------|---------|----------|
| BI-1 | <影响> | <用户选择> | <agent 映射的方案> |

### 范围调整 (如有)
- <调整项>: <变化> — 用户确认
```

### Generate requirement.md

Create `gudaspec/research/$ARGUMENTS/requirement.md`:

```markdown
---
requirement_id: $ARGUMENTS
created: <ISO timestamp>
status: final
sources:
  internal: gudaspec/research/$ARGUMENTS/internal.md
  external: gudaspec/research/$ARGUMENTS/external.md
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
| <规则1> | <具体行为> | 用户确认 (research-review) |
| <规则2> | <具体行为> | 用户确认 (deepresearch-review) |

### 实施边界

**包含:**
- <项目>: <行为描述>

**排除:**
- <项目>: <排除原因>

**用户已知的限制:**
- <限制>: <用户确认可接受>

## 技术上下文 (agent reference)

> 以下内容供后续阶段的 agent 使用。

### 必须遵循的约束
| 约束 | 来源 | 影响 |
|------|------|------|
| <内部约束> | `file:line` | <影响> |
| <外部约束> | <来源URL> | <影响> |

### 集成点
| 位置 | 对接方式 | 用途 |
|------|----------|------|
| <文件/模块> | <方式> | <做什么> |

### 技术选型
| 决策 | 选择 | 理由 | 决策者 |
|------|------|------|--------|
| <选型1> | <方案> | <理由> | 用户确认推荐 / 用户指定 |
| <选型2> | <方案> | <理由> | 用户确认推荐 / 用户指定 |

### 采纳的最佳实践
| 实践 | 实施方式 | 预期效果 |
|------|----------|----------|
| <实践> | <简述> | <收益> |

### 风险缓解
| 风险 | 缓解措施 |
|------|----------|
| <风险> | <方案> |

### 关键技术决策
| 决策 | 依据 |
|------|------|
| <决策> | <AQ记录 + 外部调研 + 约束分析> |

### 外部依赖
| 依赖 | 版本 | 用途 | 约束 |
|------|------|------|------|
| <包/服务> | <版本> | <用途> | <限制> |
```

### Next Step Prompt

```
✅ 需求定义完成

需求ID: $ARGUMENTS
需求文档: gudaspec/research/$ARGUMENTS/requirement.md

📋 下一步:
1. 输入 /new
2. 输入 /skill:gudaspec plan $ARGUMENTS
```

## Question Design Patterns

**Recommendation confirmation**: Lead with recommendation and business reasoning, offer alternative with condition, ask user to confirm or override.

**Impact-driven**: External finding changes agreed baseline. State what changed, its user-perceivable consequence, offer options.

**Cost/timeline trade-off**: Simplified impact with clear options (accept / reduce scope / choose faster approach).

**Scope adjustment**: External constraint makes a feature impractical. Present business effect and adjustment options.

**Override exploration**: User disagrees with recommendation. Ask about their reasoning, assess feasibility, present compatibility implications in business terms.

----

## Exit Criteria
Before completing all the following acceptance conditions, do not automatically exit the current task:
- [ ] All technology recommendations presented and confirmed/overridden by user
- [ ] All business-impacting findings resolved with user
- [ ] Scope boundary updated if needed, confirmed by user
- [ ] Final consensus summary confirmed by user
- [ ] internal.md updated with `外部调研结论` section
- [ ] requirement.md generated
- [ ] User directed to next step