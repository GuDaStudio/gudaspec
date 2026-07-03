## Purpose

Initialize the GudaSpec environment, create directory structures, verify MCP tool availability, and output the GudaSpec introduction.

## Guardrails

- Detect the current operating system and adapt commands accordingly.
- Do not proceed to the next step until the current step completes successfully.
- Provide clear, actionable error messages when a step fails.
- Respect user's existing configurations and avoid overwriting without confirmation.

---

## Steps

### Step 1: Detect Environment

```bash
# 检测操作系统
uname -s 2>/dev/null || echo "Windows"

# 检测当前目录
pwd
```

Report detected environment:
```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
🔍 环境检测
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

| 项目 | 检测结果 |
|------|----------|
| 操作系统 | <OS> |
| 当前目录 | <path> |
| Git仓库 | <yes/no> |
```

---

### Step 2: Check Existing GudaSpec Installation

```bash
# 检查是否已存在gudaspec目录
if [ -d "gudaspec" ]; then
    echo "GUDASPEC_EXISTS=true"
    ls -la gudaspec/
else
    echo "GUDASPEC_EXISTS=false"
fi
```

**If gudaspec/ exists:**
```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
⚠️ 检测到已有GudaSpec安装
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

现有目录结构:
gudaspec/
├── research/    (<N>个需求)
├── plans/       (<N>个计划)
└── archive/     (<N>个归档)
```

Use `AskUserQuestions`:
```
question: "如何处理现有安装？"
options: [
  "保留现有数据，仅验证MCP工具",
  "重新初始化（现有数据将移动到backup/）",
  "取消初始化"
]
```

---

### Step 3: Create GudaSpec Directory Structure

```bash
# 创建目录结构
mkdir -p ./skill:gudaspec/{research,plans,archive}
```

Verify creation:
```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
📁 目录结构创建
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

gudaspec/
├── research/          ✅ 研究文档目录
├── plans/             ✅ 计划文档目录
└── archive/           ✅ 归档目录

目录结构创建: ✅ 完成
```

---

### Step 4: Subagent Pi Extension Availability

Check pi-subagents extension:

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
🔧 Subagent Pi Extension验证
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

检查 pi-subagents extension 声明的三类资源，是否都已加载：                                                                                
 - extension：./src/extension/index.ts — 核心扩展，注册了 subagent 工具，让 Pi 可以委派任务给子代理                         
 - skills：./skills/ — 相关技能说明                                                                                         
 - prompts：./prompts/ — 提示模板 


For pi-subagents extension unavailable, help user install it: https://pi.dev/packages/pi-subagents 

---

### Step 6: Output GudaSpec Introduction

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
                              GudaSpec 简介
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

GudaSpec 是基于 RPI (Research-Plan-Implementation) 编码理论的 Claude Code
自定义命令集，融合多模型协作与TDD测试驱动开发，专为复杂场景设计。

📊 RPI工作流

   RESEARCH   ───▶   PLAN      ───▶   IMPLEMENT
   需求研究           计划制定           代码实现
      ||               ||                 ||
   约束集文档         规格文档           可运行代码


📋 命令速查:

【Research阶段】将需求转化为约束集
  /skill:gudaspec research                  ## 内部研究：分析代码库约束
  /skill:gudaspec research-review <id>      ## 内部审查：确认约束，判断是否需外部
  /skill:gudaspec deepresearch <id>         ## 外部研究：调研技术选型与最佳实践
  /skill:gudaspec deep-research-review <id> ## 外部审查：确认选型，生成需求文档

                              ↓ /new

【Plan阶段】将需求转化为零决策规格
  /skill:gudaspec plan <requirement.md>     ## 结构设计：Phase划分，测试策略选择

                              ↓ /new

【Implementation阶段】执行规格产出代码
  /skill:gudaspec implementation <plan.md> [Phase N]
    ## TDD循环：RED（写测试）→ GREEN（写实现）→ REFACTOR（审查优化）
    ## 多模型协作：Codex实现后端，Gemini实现前端，交叉审查
    ## 逐Phase执行，每Phase后暂停等待人工确认


🍟 使用示例:

简单需求（Bug修复、小改动）:
  /skill:gudaspec research → 描述需求
  /new → /skill:gudaspec research-review <id> → 跳过外部 → requirement.md
  /new → /skill:gudaspec plan <req.md>
  /new → /skill:gudaspec implementation <plan.md>

复杂需求（新功能、新技术）:
  /skill:gudaspec research → 描述需求
  /new → /skill:gudaspec research-review <id> → 需要外部
  /new → /skill:gudaspec deepresearch <id>
  /new → /skill:gudaspec deep-research-review <id> → requirement.md
  /new → /skill:gudaspec plan <req.md>
  /new → /skill:gudaspec implementation <plan.md>
```

---

### Step 8: Next Steps

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
✅ GudaSpec 初始化完成
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📋 下一步操作:

1. 输入 /new 清空当前上下文
   （初始化信息较多，清空后开始新任务更高效）

2. 开始您的第一个需求:
   输入 /skill:gudaspec research
   然后描述您的需求
```

---

## Exit Criteria
Before completing all the following acceptance conditions, do not automatically exit the current task:
- [ ] Operating system detected
- [ ] ./skill:gudaspec/ directory structure created
- [ ] .gudaspec.json configuration file created
- [ ] pi-subagents extension checked and status reported
- [ ] GudaSpec introduction output
- [ ] User directed to /new and /skill:gudaspec research
