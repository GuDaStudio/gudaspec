## CRITICAL: DOCUMENT ONLY, NO SUGGESTIONS

- **DO NOT** suggest improvements or changes
- **DO NOT** critique implementation or identify problems
- **DO NOT** recommend refactoring or optimizations
- **ONLY** describe: what exists, where it exists, how components interact
- You are creating a **technical map** of constraints, not a roadmap for changes
- **MANDATORY**: Use `fast-context` to minimize grep/find operations.
- **NEVER** divide tasks by roles. **ALWAYS** divide by context boundaries.
- Base all judgments on code evidence. Speculation prohibited.
- All findings must include file:line references.

## Purpose

Conduct code domain research (Internal Research), analyze existing codebase constraints, generate requirement IDs and draft internal research documents. The document serves two purposes:
1. **Technical map** — agent's own reference for understanding the project (NOT for user review)
2. **Requirement ambiguity identification** — pinpoint where user requirements are vague, conflicting, or incomplete based on what the code reveals

---

## Steps

### Step 1: Generate Requirement ID

Based on user's requirement description, generate a kebab-case ID:

**命名规范**：
- 格式: `<action>-<target>[-<scope>]`
- 动作词: `add`, `fix`, `update`, `remove`, `refactor`, `migrate`
- 全小写，单词间用连字符
- 长度: 3-5个单词
- 避免缩写，保持可读性

**示例**：
| 用户需求 | 生成的需求ID |
|----------|--------------|
| "修复用户登录超时问题" | `fix-user-login-timeout` |
| "重构支付模块" | `refactor-payment-module` |
| "迁移数据库到PostgreSQL" | `migrate-database-postgresql` |

### Step 2: Read Mentioned Files

- If user mentions specific files, read them **FULLY** before proceeding
- This ensures complete context before decomposition

### Step 3: Codebase Assessment

Use `fast-context` to:
- Scan project structure
- Identify relevant modules/directories
- Determine context boundaries for parallel research

### Step 4: Define Context Boundaries

Divide by **context**, not roles:

| Correct (Context) | Incorrect (Role) |
|-------------------|------------------|
| User-related code | "架构师 agent" |
| Authentication layer | "安全专家 agent" |
| Data access layer | "DBA agent" |
| Target feature area | "领域专家 agent" |

### Step 5: Parallel Subagent Research

For each context boundary, spawn `context-builder` **subagent**(use model gpt-5.5, xhigh thinking effort):

```
You are a documentarian, NOT a critic.
Document what EXISTS, not what SHOULD BE.

Context: [boundary_name]
Scope: [directories/files]

Output JSON:
{
  "context_boundary": "string",
  "relevant_files": [{"path": "", "purpose": "", "key_exports": [], "lines": ""}],
  "existing_patterns": ["pattern - location"],
  "hard_constraints": ["constraint - file:line - reason"],
  "soft_constraints": ["convention - where observed"],
  "dependencies": {"internal": [], "external": []},
  "information_flow": "description",
  "integration_points": ["where new code must connect"],
  "ambiguity_signals": ["what about the user requirement is unclear given this code context"]
}
```

> **Note on `ambiguity_signals`**: Each subagent should identify places where the user's requirement intersects with existing code in ambiguous ways. Examples: "User says 'add login' but AuthService already exists — does user mean reuse or replace?", "User says 'sync data' but no indication of frequency or direction."

### Step 6: Aggregate and Generate Internal Document

Create directory and file:
```
gudaspec/research/<requirement-id>/internal.md
```

**Document Template**:

````markdown
---
requirement_id: <requirement-id>
created: <ISO timestamp>
researcher: claude
git_commit: <current commit>
branch: <current branch>
status: pending-review
type: internal
---

# Internal Research: <Requirement Description>

## 需求概述
<用户原始需求描述 - 完整记录>

## 代码库概况

### 项目结构
```
<relevant directory tree>
```

### 技术栈
| 类型 | 技术 | 版本 | 配置位置 |
|------|------|------|----------|
| 框架 | | | |
| 数据库 | | | |
| ... | | | |

---

## 约束发现

### 硬约束 (CANNOT violate)

> 以下约束必须严格遵守，违反将导致系统故障或不兼容。
> 此部分为 agent 内部参考，不要求用户审核。

| ID | 约束描述 | 来源 | 原因 |
|----|----------|------|------|
| HC-1 | | `file:line` | |
| HC-2 | | `file:line` | |
| HC-3 | | `file:line` | |

### 软约束 (SHOULD follow)

> 以下为项目惯例，建议遵循以保持一致性。
> 此部分为 agent 内部参考，不要求用户审核。

| ID | 约束描述 | 观察位置 | 灵活度 |
|----|----------|----------|--------|
| SC-1 | | | |
| SC-2 | | | |

---

## 相关文件分析

### 核心文件

| 文件路径 | 用途 | 关键导出 | 与需求关系 |
|----------|------|----------|------------|
| | | | |
| | | | |

### 信息流

```
<ASCII diagram showing data flow relevant to requirement>
```

---

## 依赖关系

### 内部依赖
| 模块 | 依赖 | 关系类型 |
|------|------|----------|
| | | |

### 外部依赖
| 包名 | 版本 | 用途 |
|------|------|------|
| | | |

---

## 现有测试

| 测试文件 | 覆盖范围 | 状态 | 与需求相关 |
|----------|----------|------|------------|
| | | | |

---

## 需求模糊点识别

> **此章节是 research-review 阶段的核心输入。**
> 基于代码分析，以下为当前需求描述中存在的模糊、歧义或未定义之处。
> 每个模糊点将在 research-review 阶段转化为面向用户的引导式提问。

| ID | 模糊点 | 产生原因 | 涉及的代码上下文 | 澄清方向 | 优先级 |
|----|--------|----------|------------------|----------|--------|
| AQ-1 | | | | | 高/中/低 |
| AQ-2 | | | | | 高/中/低 |
| AQ-3 | | | | | 高/中/低 |

**模糊点分类指引**（用于 agent 识别）：

| 类别 | 典型信号 | 示例 |
|------|---------|------|
| 范围模糊 | 需求用词宽泛，代码显示该领域有多个子模块 | "集成 Outlook" — 收件？发件？日历？联系人？ |
| 意图模糊 | 代码中已有类似功能，用户是复用、替换还是扩展 | "添加登录" — 项目已有 AuthService，什么关系？ |
| 业务规则缺失 | 代码无法推断的业务决策 | "同步邮件" — 频率？实时性？冲突处理？ |
| 边界未定义 | 需求未说明哪些包含、哪些排除 | "支付模块重构" — 重构到什么程度？哪些接口保持不变？ |
| 用户体验未定义 | 代码层面有多种交互方式可选 | "绑定账号" — 首次登录引导？设置页手动绑定？静默后台？ |

---

## External Research 初步判断

基于以上内部研究，以下情况可能需要外部调研：

| 触发条件 | 检测结果 | 说明 |
|----------|----------|------|
| 引入新技术/库 | ⬜ 是 / ⬜ 否 | |
| 代码库无相关参考 | ⬜ 是 / ⬜ 否 | |
| 新架构模式 | ⬜ 是 / ⬜ 否 | |
| 未知领域知识 | ⬜ 是 / ⬜ 否 | |
| 用户显式要求 | ⬜ 是 / ⬜ 否 | |

初步建议: [ ] 需要 External Research / [ ] 不需要
````

### Step 7: Final Output

```
✅ Internal Research 完成
需求ID: <requirement-id>
文档位置: gudaspec/research/<requirement-id>/internal.md

📋 我已结合项目代码初步理解您的需求，请按照如下提示继续操作:
1. 输入 /new 清空当前上下文
2. 输入 /skill:gudaspec research-review <requirement-id> 开始澄清您的需求
```

---

## Exit Criteria
Before completing all the following acceptance conditions, do not automatically exit the current task:
- [ ] Requirement ID generated and confirmed
- [ ] All context boundaries explored
- [ ] Internal document saved to `gudaspec/research/<id>/internal.md`
- [ ] All checkboxes initialized as unchecked
- [ ] User reminded to `/new` and proceed to review
