# Multi-Agent GitHub Engineering Template

用 **GitHub 状态机（Issues + PR + Actions 门禁）**、**Git Worktree 并发隔离** 与 **虚拟用户定时黑盒验收** 驱动 5 类 Agent 并行交付并持续迭代的标准项目模板。

## 目录结构

```text
├── AGENTS.md                        # 全局 Agent 宪法：构建命令、分支规范、文档契约
├── Makefile                         # 统一 build / test / lint 入口
├── src/                             # 核心业务源码（开发 Agent 主责）
├── tests/                           # 单元 / 集成 / E2E 测试（测试架构 Agent 主责）
├── docs/
│   ├── product/                     # 产品手册：PRD.md, USER_GUIDE.md, ROADMAP.md
│   ├── technical/                   # 技术手册：ARCHITECTURE.md, API_SPEC.md, DEPLOYMENT.md
│   └── reports/                     # 质量与安全报告：qa-summary.md, security-audit.md
├── .agents/
│   ├── prompts/                     # 5 类 Agent 标准化 System Prompt
│   └── scripts/                     # init-worktrees.sh / run-sprint.sh 并发调度脚本
└── .github/
    ├── CODEOWNERS                   # 路径级治理归属（锁定门禁与宪法）
    ├── PULL_REQUEST_TEMPLATE.md     # PR 强制自检清单
    └── workflows/
        ├── multi-agent-gate.yml     # PR 门禁：构建测试 + CodeQL + 文档同步检查
        └── virtual-user-loop.yml    # 云端定时/手动触发：虚拟用户黑盒验收与 Issue 反馈
```

## 快速开始

1. 点击 GitHub 页面上的 **Use this template** 创建你的新项目仓库并克隆到本地。
2. 将 `.github/CODEOWNERS` 中的 `@your-github-handle` 替换为你的 GitHub 用户名。
3. 在 GitHub Settings 开启 `main` 分支保护（Rulesets，要求 PR + 状态检查通过）、CodeQL 与 Secret Scanning。
4. （可选，用于云端定时虚拟用户闭环）在仓库 **Settings → Secrets and variables → Actions** 配置 `DEEPSEEK_API_KEY`（或其他模型 Key）。
5. 在本地（Linux / WSL2）初始化 4 个并行工作区：
   ```bash
   bash .agents/scripts/init-worktrees.sh
   AGENT_CLI=deepseek-harness bash .agents/scripts/run-sprint.sh <ISSUE_ID>
   ```
