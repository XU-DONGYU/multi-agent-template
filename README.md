# Multi-Agent GitHub Engineering Template

用 **GitHub 状态机（Issues + PR + Actions 门禁）**、**Git Worktree 并发隔离**、**首席架构师演进把关（RFC + `needs-arch`）** 与 **虚拟用户定时黑盒验收** 驱动 **6 类 Agent** 并行交付并持续演进的标准项目模板。

## 6 类角色与协作流

1. **Virtual User (`virtual-user.md`)**：按 `L1~L4` 四级渐进场景黑盒试用 → 分类提交 `user-feedback` Issue（`bug` / `ux_gap` / `capability_gap`）；
2. **PM (`pm.md`)**：裁决 `user-feedback` 与 `capability_gap`、对照 `docs/product/NORTH_STAR.md` 推进阶段演进、分级派单（小修绿灯直通 `ready-for-dev`；重大/跨层/Schema/公共 API 变更打 `needs-arch`）；
3. **Chief Software Architect (`architect.md`)**：结合运行态遥测与 `NORTH_STAR.md` 把关 `needs-arch`、全局巡检提 `[RFC]`（连续 2 次 `NO_HIGH_IMPACT_PROPOSAL` 且阶段饱和则发 `[STRATEGIC-PROPOSAL]` 战略换挡），并对重大 PR 做 `<!-- [ARCH-REVIEW] -->` 结构复核；
4. **Dev (`dev.md`)**：认领 `ready-for-dev` / `rfc` Issue，在独立分支完成实现与测试；
5. **QA Architect (`qa-architect.md`)**：PR 阶段审查 AC 覆盖与边界用例（`<!-- [QA-REVIEW] -->`）；
6. **Security (`security.md`)**：审查 PR 漏洞/凭证/CVE（`<!-- [SEC-AUDIT] -->`），阻塞高危合并。

## 目录结构

```text
├── AGENTS.md                        # 全局 Agent 宪法：6 类角色边界、分支规范、文档契约
├── Makefile                         # 统一 build / test / lint 入口
├── src/                             # 核心业务源码（开发 Agent 主责）
├── tests/                           # 单元 / 集成 / E2E 测试（测试架构 Agent 主责）
├── docs/
│   ├── product/                     # 产品手册：PRD.md, NORTH_STAR.md, USER_GUIDE.md, ROADMAP.md
│   ├── technical/                   # 技术手册：ARCHITECTURE.md, API_SPEC.md, DEPLOYMENT.md
│   └── reports/                     # 质量与安全报告：qa-summary.md, security-audit.md
├── .agents/
│   ├── prompts/                     # 6 类 Agent 标准化 System Prompt（含 architect.md）
│   └── scripts/                     # init-worktrees.sh / run-sprint.sh 并发调度脚本
└── .github/
    ├── CODEOWNERS                   # 路径级治理归属（锁定门禁与宪法）
    ├── PULL_REQUEST_TEMPLATE.md     # PR 强制自检清单
    └── workflows/
        ├── agent-architect.yml      # 手动触发：首席架构师 RFC 扫描 / needs-arch 设计 / PR 结构复核
        ├── agent-dev.yml            # 自动认领 ready-for-dev（全局排除 user-feedback 与 needs-arch）
        ├── agent-qa.yml             # PR 自动 QA 审查
        ├── agent-security.yml       # 安全审计兜底
        ├── multi-agent-gate.yml     # PR 门禁：构建测试 + CodeQL + 文档同步检查
        └── virtual-user-loop.yml    # 云端定时/手动触发：虚拟用户黑盒验收与 Issue 反馈
```

## 快速开始

1. 点击 GitHub 页面上的 **Use this template** 创建你的新项目仓库并克隆到本地。
2. 将 `.github/CODEOWNERS` 中的 `@your-github-handle` 替换为你的 GitHub 用户名。
3. 在 GitHub Settings 开启 `main` 分支保护（Rulesets，要求 PR + 状态检查通过）、CodeQL 与 Secret Scanning，并创建 `ready-for-dev`、`user-feedback`、`needs-arch`、`rfc` 标签。
4. （可选，用于云端 Agent 与虚拟用户闭环）在仓库 **Settings → Secrets and variables → Actions** 配置 `DEEPSEEK_API_KEY`（或其他模型 Key）。
5. 在本地（Linux / WSL2 / Git Bash）初始化 5 个写工作区：
   ```bash
   bash .agents/scripts/init-worktrees.sh
   AGENT_CLI=deepseek-harness bash .agents/scripts/run-sprint.sh <ISSUE_ID>
   ```
