# Multi-Agent GitHub Engineering Template

用 **GitHub 状态机（Issues + PR + Actions 门禁）**、**Git Worktree 并发隔离**、**首席架构师演进把关（RFC + `needs-arch`）**、**Antigravity Remote Agents 云端自动化** 与 **虚拟用户定时黑盒验收** 驱动 **6 类 Agent** 并行交付并持续演进的标准项目模板。

## 6 类角色与协作流

1. **Virtual User (`virtual-user.md`)**：按 `L1~L4` 四级渐进场景黑盒试用 → 分类提交 `user-feedback` Issue（`bug` / `ux_gap` / `capability_gap`，支持历史相似单自动去重）；
2. **PM (`pm.md`)**：只读核查源码与测试覆盖后裁决 `user-feedback`（强约束关闭门槛：AC 须映射测试或人工验收记录）、对照 `docs/product/NORTH_STAR.md` 推进阶段演进、分级派单（小修绿灯直通 `ready-for-dev`；重大/跨层/Schema/公共 API 变更打 `needs-arch`）；
3. **Chief Software Architect (`architect.md`)**：结合生产遥测（`fetch_prod_telemetry.sh`）、休眠状态持久化（`architect_sleep_state.py`）与 `NORTH_STAR.md` 把关 `needs-arch`、全局巡检提 `[RFC]`（连续 2 次 `NO_HIGH_IMPACT_PROPOSAL` 且阶段饱和则发 `[STRATEGIC-PROPOSAL]` 战略换挡），并对重大 PR 做 `<!-- [ARCH-REVIEW] -->` 结构复核；
4. **Dev (`dev.md`)**：认领 `ready-for-dev` / `rfc` Issue，在独立分支完成实现与测试，并在 `agent-dev-rework.yml` / `agent-dev-conflict.yml` 闭环中自动修复返工与合并冲突；
5. **QA Architect (`qa-architect.md`)**：PR 阶段基于完整文件与测试函数索引审查 AC 覆盖与边界用例（`<!-- [QA-REVIEW] -->`，防 DSML 幻觉与截断误报），打回时自动派发 Dev 返工；
6. **Security (`security.md`)**：审查 PR 漏洞/凭证/CVE（`<!-- [SEC-AUDIT] -->`），发现 Critical/High 风险时阻塞合并并派发 Dev 返工。

## 目录结构

```text
├── AGENTS.md                              # 全局 Agent 宪法：6 类角色边界、分支规范、文档契约
├── Makefile                               # 统一 build / test / lint 入口
├── src/                                   # 核心业务源码（开发 Agent 主责）
├── tests/                                 # 单元 / 集成 / E2E 测试（测试架构 Agent 主责）
├── docs/
│   ├── product/                           # 产品手册：PRD.md, NORTH_STAR.md, USER_GUIDE.md, ROADMAP.md
│   ├── technical/                         # 技术手册：ARCHITECTURE.md, API_SPEC.md, DEPLOYMENT.md
│   └── reports/                           # 质量与安全报告：qa-summary.md, security-audit.md
├── .agents/
│   ├── environment.json                   # 云端 Remote Agent 环境初始化入口
│   ├── prompts/                           # 6 类 Agent 标准化 System Prompt
│   ├── remote-automations/README.md       # 3 个 Antigravity Remote Agents 定时自动化规格
│   └── scripts/
│       ├── agent_runner.py                # DeepSeek API 轻量调用器（含输入/Token 熔断）
│       ├── architect_sleep_state.py       # 架构师休眠连击计数（GitHub Repository Variables）
│       ├── fetch_prod_telemetry.sh        # 只读 SSH 遥测拉取（支持离线降级）
│       ├── init-worktrees.sh              # 本地 5 写工作区初始化
│       ├── remote_env_setup.sh            # 云端容器依赖与 gh CLI 初始化
│       ├── run-sprint.sh                  # 本地并发 Sprint 调度脚本
│       └── virtual_user_runner.py         # 黑盒虚拟用户评估与相似度去重脚本
└── .github/
    ├── CODEOWNERS                         # 路径级治理归属（锁定门禁与宪法）
    ├── PULL_REQUEST_TEMPLATE.md           # PR 强制自检清单
    └── workflows/
        ├── agent-architect.yml            # 手动触发：首席架构师 RFC 扫描 / needs-arch 设计 / PR 结构复核
        ├── agent-dev.yml                  # 自动认领 ready-for-dev（全局排除 user-feedback 与 needs-arch）
        ├── agent-dev-conflict.yml         # main 推进后自动检测并 rebase 解决 Open PR 合并冲突（上限 2 轮熔断）
        ├── agent-dev-rework.yml           # 按 SHA 去重响应 QA/Sec/Arch/CI 返工（上限 3 轮熔断）
        ├── agent-gate-rework.yml          # Multi-Agent PR Gate 失败自动派发 Dev 返工
        ├── agent-pm.yml                   # PM 异步分诊与巡检
        ├── agent-qa.yml                   # PR 自动 QA 审查（测试 Diff 优先 + 截断防误报 + DSML 拦截）
        ├── agent-security.yml             # PR 安全审计（Critical/High 自动触发返工）
        ├── auto-merge.yml                 # 安全 PR 自动开启 Auto-Merge
        ├── close-linked-issues.yml        # PR 合入后自动关闭关联 OPEN Issue
        ├── multi-agent-gate.yml           # PR 门禁：构建测试 + CodeQL + 文档同步检查
        ├── release-version.yml            # 合入 main 自动计算 SemVer 并原子推送 Tag/Release
        └── virtual-user-loop.yml          # 定时/手动触发：虚拟用户黑盒验收与 Issue 反馈
```

## 快速开始

1. 点击 GitHub 页面上的 **Use this template** 创建你的新项目仓库并克隆到本地。
2. 将 `.github/CODEOWNERS` 中的 `@your-github-handle` 替换为你的 GitHub 用户名。
3. 在 GitHub Settings 开启 `main` 分支保护（Rulesets，要求 PR + 状态检查通过）、CodeQL 与 Secret Scanning，并创建 `ready-for-dev`、`user-feedback`、`needs-arch`、`rfc`、`in-progress`、`needs-human-decision` 标签。
4. （可选，用于云端 Agent 与自动合入/发版）在仓库 **Settings → Secrets and variables → Actions** 配置 `DEEPSEEK_API_KEY` 与 `GH_PAT`。
5. （可选，使用 Antigravity Remote Agents 托管 PM/架构师/安全定时巡检）参考 `.agents/remote-automations/README.md` 配置云端自动化与环境变量（`GH_TOKEN` 及可选 `TELEMETRY_HOST` / `TELEMETRY_SSH_KEY_B64`）。
6. 在本地（Linux / WSL2 / Git Bash）初始化 5 个写工作区：
   ```bash
   bash .agents/scripts/init-worktrees.sh
   AGENT_CLI=deepseek-harness bash .agents/scripts/run-sprint.sh <ISSUE_ID>
   ```
