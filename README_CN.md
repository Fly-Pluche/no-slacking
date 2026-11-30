<h1 align="center">🐟不摸鱼.skill</h1>

> _"你们搞大模型的就是码奸——你们已经害死前端兄弟了，还要害死后端兄弟，测试兄弟，运维兄弟，网安兄弟，IC兄弟，最后害死自己害死全人类"_

但讽刺的是，这些 AI 编码代理平时一直在**摸鱼**——跨个对话就失忆，干到一半就说「完成了」，留下半吊子仓库拍拍屁股走人。

**给 AI 编码代理装上不摸鱼.skill——不失忆、不甩锅、不摆烂、不断片、不翻车。**

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Python 3.9+](https://img.shields.io/badge/Python-3.9+-blue.svg)](https://www.python.org/)
[![Claude Code](https://img.shields.io/badge/Claude_Code-AgentSkills-blueviolet.svg)](https://docs.anthropic.com/en/docs/claude-code)
[![Codex](https://img.shields.io/badge/Codex-Compatible-brightgreen.svg)](https://github.com/openai/codex)

[English](README.md) · **中文**

---

## 核心卖点：你只需要说一个「同意」

这不是一个需要你盯着的工具。**这是一条自动流水线。**

```text
你  ──"同意"──▶  不摸鱼.skill 启动自动流水线
                    │
                    ├─▶ Task 1  脚手架搭建         ✅ commit
                    ├─▶ Task 2  数据库设计          ✅ commit
                    ├─▶ Task 3  认证系统            ✅ commit
                    ├─▶ Task 4  登录注册页面        ✅ commit
                    ├─▶ Task 5  CRUD 业务逻辑       ✅ commit
                    ├─▶ Task 6  管理面板 UI         ✅ commit
                    ├─▶ Task 7  自动化测试          ✅ commit
                    ├─▶ Task 8  文档 + 最终验证      ✅ commit
                    │
                    └─▶ 全部完成，干净停止 🎉
```

工作流程就三步：

1. **你描述需求** → AI 生成架构设计 + 任务 backlog
2. **你审核方案，说「同意」** → AI 自动进入流水线，逐个执行 `task.json` 中的每个任务
3. **你去喝杯咖啡** → 回来时全部完成，每个任务一个 commit，交接记录齐全

**「同意」之后，你不需要做任何事情。** AI 会自动按顺序执行所有任务，每完成一个就提交一次，失败了会诚实停下来，不会偷偷跳过。

---

## 真实案例（codex）：一次「同意」，交付了多少？

下面是 `todo_app/` —— 一个带用户认证的全栈 Todo 应用。**从我说「同意」到全部完成，AI 自动跑完了 8 个任务，我没有写一行代码。**

### 交付工作量

| 指标 | 数量 |
|------|------|
| **TypeScript 源码** | **1,984 行**（33 个文件） |
| **页面 + API 路由** | **1,315 行**（14 个文件） |
| **自动化测试** | **260 行**（单元测试 4 个 + E2E 测试 1 个） |
| **数据库** | Prisma schema + SQL 迁移（60 行） |
| **基础设施脚本** | init.sh + Playwright runner（294 行） |
| **Git 提交** | 9 次原子提交 |
| **总变更行数**（不含 package-lock） | **3,211 行新增 / 95 行删除** |
| **项目文件数** | 51 个 |
| **从审批到完成耗时** | ~1 小时 43 分钟 |
| **人类代码贡献** | **0 行** |

### 技术栈覆盖

- **前端**：Next.js App Router + TypeScript + Tailwind CSS
- **后端**：API Routes + Auth.js 凭证认证（邮箱/密码）
- **数据库**：Prisma 7 + SQLite（better-sqlite3 适配器）
- **测试**：Vitest 单元测试 + Playwright E2E 冒烟测试
- **DevOps**：幂等启动脚本 + 自动数据库迁移

### 功能清单

- 邮箱密码注册与登录，密码哈希存储
- 基于 Auth.js 的会话管理与受保护路由
- Todo CRUD：创建、编辑、标记完成、删除
- 按状态筛选（全部 / 进行中 / 已完成），按时间倒序排列
- 用户隔离的数据访问控制
- 单元 / 集成测试 + 浏览器端到端冒烟测试

### 运行界面

![Todo App Dashboard](assets/todo-app-dashboard.png)

### Commit 历史：一个任务一个提交，全自动流水线产出

```text
时间线（2026-04-09 晚）

21:32  ea89cea  Task 1: scaffold todo app                              ← 流水线启动
       2d894e1  Task 2: add Prisma schema and local database workflow
       a366b33  Repair Task 1 regression                               ← 回归检查发现问题，自动修复
       8794bd6  Task 3: implement credential authentication
       4a3c504  Task 4: build the authentication UI
       a03b380  Task 5: implement user-scoped todo CRUD logic
       5a7a27f  Task 6: build the authenticated todo dashboard
       92dde4f  Task 7: add automated coverage for auth and todo flows
23:15  1849bb1  Task 8: polish local workflow and final verification    ← 流水线完成
```

**注意看**：Task 1 完成后回归检查发现了问题，AI 自动修复后才继续 Task 2。这就是不摸鱼——出了问题不跳过，修好了再往下走。

### 试用

```bash
cd todo_app
./init.sh
# 浏览器打开 http://127.0.0.1:3000
```

详细命令和数据库操作参见 [`todo_app/README.md`](todo_app/README.md)。

---

## AI 编码代理的五种摸鱼方式

| 摸鱼方式 | 具体表现 |
|---------|---------|
| **失忆摸鱼** | 每次新会话都像换了个人，上一次的决策、原因、进度全部丢失 |
| **甩锅摸鱼** | 仓库炸了也不知道是哪次改的，commit 粒度混乱，blame 查不到人 |
| **摆烂摸鱼** | 看到部分成功就宣布「任务完成！」，点开一看 backlog 还剩 80% |
| **断片摸鱼** | 上下文用完就停摆，跨会话续不上，项目卡在半路 |
| **翻车摸鱼** | 一次试图构建所有功能，写到一半仓库留在不可编译状态 |

**这不是 AI 不够聪明的问题，是 AI 不够靠谱的问题。** 给 AI 加个好流程，比给它换个大模型更有效。

---

## 不摸鱼.skill = 五种「不」

| Skill | 对应的不摸鱼能力 | 实现方式 |
|-------|----------------|---------|
| **不失忆** | 跨会话记忆不断片 | 每个会话写 `progress.md` 交接记录，下一个会话零猜测接手 |
| **不甩锅** | 谁改的一目了然 | 一个任务一个 commit，`git blame` 直接定位 |
| **不摆烂** | 说完成就真完成 | 审批门控 + 回归检查，测试没过不让标完成 |
| **不断片** | 审批后自动跑完全部任务 | 监督循环自动执行 `task.json` 中的每个任务，直到 backlog 清空 |
| **不翻车** | 永远不留半吊子仓库 | 原子提交或干净停止，做不完就诚实停下来 |

---

## 工作原理

```text
产品需求
    │
    ▼
┌──────────────────────────┐
│  1. 规划（PLAN）          │   AI 生成 architecture.md + task.json
│     人工审批 ←  不摆烂    │   ← 审批前不写一行代码
└──────────┬───────────────┘
           │  你说「同意」
           ▼
┌──────────────────────────────────────────────┐
│  2. 自动流水线启动                             │
│                                              │
│  for each task in task.json:                 │
│    ├─ 回归检查（验证之前的任务还能跑）  不翻车   │
│    ├─ 实现当前任务                            │
│    ├─ 测试验证                      不摆烂    │
│    ├─ 标记 passes: true                      │
│    ├─ 写 progress.md 交接记录       不失忆    │
│    └─ git commit（原子提交）        不甩锅    │
│                                              │
│  遇阻 → 诚实停止，记录 blocker               │
│  全部完成 → 干净退出                 不断片    │
└──────────────────────────────────────────────┘
```

---

## 生成的项目文件

| 文件 | 作用 | 防止哪种摸鱼 |
|------|------|------------|
| `architecture.md` | 设计基线，用户在写代码前审核 | 不摆烂 |
| `task.json` | 工作 backlog + 自动流水线的任务队列 | 不摆烂 · 不甩锅 |
| `progress.md` | 跨会话交接日志 | 不失忆 |
| `init.sh` | 幂等的环境引导脚本 | 不翻车 |
| `run-automation.sh` | 外层监督循环脚本 | 不断片 |
| `AGENTS.md` / `CLAUDE.md` | 仓库级别的代理指令文件 | 不失忆 |

---

## 快速开始

### 1. 安装 Skill

```bash
# 同时安装到 Codex 和 Claude Code
bash no-slacking/scripts/install-skill.sh --target all --mode symlink

# 仅 Codex
bash no-slacking/scripts/install-skill.sh --target codex --mode symlink

# 仅 Claude Code
bash no-slacking/scripts/install-skill.sh --target claude --mode symlink
```

用 `--mode copy` 可以创建独立副本而不是符号链接。

### 2. 指定skill并描述需求

```text
/no-slacking

帮我做一个带用户认证的全栈 Todo 应用。
```

AI 会自动生成：
- `architecture.md` — 系统设计、技术栈、数据模型、模块拆分
- `task.json` — 依赖有序的任务队列，含验收标准

### 3. 审核方案，说「同意」

- **需要修改？** 直接编辑规划文件或告诉 AI 改什么。
- **满意？** 回复 **"approve"**（或 `同意`、`可以`、`开始`、`LGTM`）。

**然后就不用管了。** AI 自动进入流水线，按照 `task.json` 逐个执行，每完成一个任务就提交一次，直到全部完成或遇阻。

### 可选：外层自动化（超长项目）

在生成脚手架的项目根目录执行。请先安装 `jq` 和所选代理的 CLI，并确认任务文件中的 `approval.status` 已设为 `approved`。

```bash
./run-automation.sh \
  --max-runs 10 \
  --tasks-per-run 3 \
  --agent codex
```

连续零进展时脚本会自动停止。

---

## 不可违反的协议

| 原则 | 说明 | 防止 |
|------|------|------|
| 审批先于代码 | 用户签字批准方案后才能动手 | 摆烂 |
| 审批后自动执行全部任务 | `task.json` 是流水线队列，不是待办清单 | 断片 |
| 一个任务一个提交 | 每个变更集有限且可审查 | 甩锅 |
| 任务定义不可变 | 编码阶段任务文本冻结，只有 `passes` 状态可变 | 摆烂 |
| 回归检查优先 | 开始新工作前先验证已有工作 | 翻车 |
| 原子提交或干净停止 | 永远不让仓库处于中间状态 | 翻车 |
| 显式交接 | 每个会话都写 `progress.md` | 失忆 |

---

## 项目结构

```text
task-driven-auto-coding/
├── README_CN.md                           # 本文件（中文）
├── README.md                        # English version
├── LICENSE
├── .gitignore
├── todo_app/                           # 完整实战示例（一次审批，全自动构建）
└── no-slacking/                 # 不摸鱼.skill 的源码目录
    ├── SKILL.md                        # 不摸鱼.skill 入口点（含触发元数据）
    ├── agents/
    │   └── openai.yaml                 # Codex 风格 Skill UI 元数据
    ├── references/
    │   ├── harness-principles.md       # 设计原理与不变量
    │   ├── initializer-workflow.md     # 脚手架与规划工作流
    │   ├── coding-workflow.md          # 每个会话的编码循环
    │   └── platform-adapters.md        # 代理特定的安装与 CLI
    └── scripts/
        ├── install-skill.sh            # 安装/链接 Skill 到代理目录
        ├── setup-harness.sh            # 生成项目脚手架文件
        └── run-automation.sh           # 外层监督循环
```

---

## 兼容性

| 代理 | Skill 位置 | 仓库工作流文件 | 非交互式 CLI |
|------|-----------|--------------|-------------|
| Codex | `~/.codex/skills/no-slacking/` | `AGENTS.md` | `codex -a never exec -s workspace-write` |
| Claude Code | `~/.claude/skills/no-slacking/` | `CLAUDE.md` | `claude -p --dangerously-skip-permissions` |

> 代理 CLI 更新很快，在生产环境中固定自动化命令前请重新检查本地帮助输出。

---

## 参考资料

- Anthropic — [Effective harnesses for long-running agents](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents)
- Anthropic — [Claude Code skills](https://docs.claude.com/en/docs/claude-code/skills)
- OpenAI — [Harness engineering](https://openai.com/index/harness-engineering)
- SamuelQZQ — [auto-coding-agent-demo](https://github.com/SamuelQZQ/auto-coding-agent-demo)

---

## 贡献

欢迎贡献。请先开 Issue 讨论重大变更，再提交 Pull Request。

## Star History

[![Star History Chart](https://api.star-history.com/svg?repos=Fly-Pluche/no-slacking&type=Date)](https://star-history.com/#Fly-Pluche/no-slacking&Date)
---

[MIT License](LICENSE)
