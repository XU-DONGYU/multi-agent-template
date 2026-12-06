# AGENTS.md — 全局多 Agent 协作宪法

## 1. 仓库铁律
- 禁止直接向 `main` 分支 commit 或 push；所有改动必须通过 Pull Request。
- 每个 PR 只解决 1 个 GitHub Issue，且必须在描述中写明 `Closes #<id>`。
- 严禁在代码、测试或日志中硬编码任何 API Key、Token 或本地绝对路径。
- 禁止修改 `.github/workflows/`、`.github/CODEOWNERS` 或降低测试覆盖率阈值（此类变更仅限人类维护者审批）。

## 2. 构建与验证命令（提交 PR 前必跑）
- 构建项目: `make build`
- 运行测试: `make test`（必须全部通过且无跳过的新增用例）
- 静态检查: `make lint`

## 3. 文档同步契约（Docs-as-Code）
- 修改 `src/` 下的对外 CLI / API / 界面行为时，必须同步更新 `docs/product/USER_GUIDE.md`（若 PR 带 `user-facing` 标签，CI 将强制校验 `docs/product/` 变更）。
- 修改 `src/` 下的模块架构、接口签名、数据结构或部署参数时，必须同步更新 `docs/technical/ARCHITECTURE.md` 或 `docs/technical/API_SPEC.md`（CI 强制校验 `src/` 变更必伴随 `docs/technical/` 更新）。
- 发布前由测试与安全 Agent 归档 `docs/reports/qa-summary.md` 与 `docs/reports/security-audit.md`。

## 4. 6 类 Agent 角色边界与协作拓扑
启动前请先加载 `.agents/prompts/` 中对应角色的专属提示词：
1. `pm.md`（产品经理，**云端 Remote Agent 或本地 `wt-pm` / `wt-pm-proactive`**）：聚焦 What & Why，只读核查源码与测试覆盖后裁决 `user-feedback`、维护 `docs/product/` 与产品优先级；小修/局部缺陷经 AC≤5 拆解后绿灯直通 `ready-for-dev`，重大/跨层/Schema/公共 API 需求打 `needs-arch` 转交架构师；禁止改 `src/` 或 `tests/`。
2. `architect.md`（首席软件架构师，**云端 Remote Agent、`wt-architect` 或手动 `agent-architect.yml`**）：结合运行态遥测（`.agents/scripts/fetch_prod_telemetry.sh` / `scripts/collect_telemetry.py`）、休眠状态持久化（`.agents/scripts/architect_sleep_state.py`）与北极星矩阵（`docs/product/NORTH_STAR.md`）审视全局代码库，提出高价值 `[RFC]` 提案（无重大优化则强制休眠输出 `NO_HIGH_IMPACT_PROPOSAL`，连续休眠且阶段饱和则发起 `[STRATEGIC-PROPOSAL]` 战略换挡），把关 `needs-arch` 需求补齐技术边界与接口契约后放行 `ready-for-dev`，维护 `docs/technical/` 顶层设计，并对重大/跨层 PR 发表 `<!-- [ARCH-REVIEW] -->` 结构复核；禁止直接改 `src/`、`tests/` 或 `.github/`。
3. `dev.md`（开发，**GitHub Actions + Coding Agent**）：认领 `ready-for-dev`（含 `rfc`）Issue，在独立 `git worktree` 分支 `feat/issue-<id>` 严格遵循架构方案写 `src/`、`tests/` 与 `docs/technical/`，并负责处理 `CONFLICTING` 冲突解决与 `<!-- [QA-REVIEW] -->` / `<!-- [SEC-AUDIT] -->` / `<!-- [ARCH-REVIEW] -->` / `<!-- [CI-FAILED] -->` 返工。
4. `qa-architect.md`（测试架构）：写 `tests/` 与 `docs/reports/qa-summary.md`，审查 PR 验收覆盖（`<!-- [QA-REVIEW] -->`，基于完整文件与测试清单核对，防止 Diff 截断误报）。
5. `security.md`（安全审计，**云端 Remote Agent 或本地 `wt-security`**）：只读源码 + 发表 `<!-- [SEC-AUDIT] -->`（精简 <10 行）+ 归档 `docs/reports/security-audit.md` + 阻塞 Critical/High 风险 PR。
6. `virtual-user.md`（虚拟用户）：**严禁读取 `src/` 或技术手册**，仅凭 `docs/product/USER_GUIDE.md` 按 `L1~L4` 四级渐进场景黑盒试用，并按 `bug` / `ux_gap` / `capability_gap` 分类提交 `user-feedback` Issue。

### 协作流转门禁
- `Virtual User (user-feedback)` → `PM` 裁决分流：
  - **绿灯直通**：小修/局部功能 → `ready-for-dev` → `Dev`
  - **架构门禁**：新子系统/跨层/Schema/公共契约 → `needs-arch` → `Architect` 补齐设计并放行 `ready-for-dev` → `Dev`
- `Architect` 主动全局巡检 → 满足准入门槛发 `[RFC]` (`rfc`)，无重大优化则休眠输出 `NO_HIGH_IMPACT_PROPOSAL`。
- `Dev PR` → 并发评审门禁：`Multi-Agent PR Gate` + `QA (<!-- [QA-REVIEW] -->)` + `Security (<!-- [SEC-AUDIT] -->)` + 重大 PR 由 `Architect (<!-- [ARCH-REVIEW] -->)` 结构复核；打回或门禁失败自动派发 `agent-dev-rework.yml`（上限 3 轮熔断），合入冲突自动触发 `agent-dev-conflict.yml`（上限 2 轮熔断），合入 `main` 后自动关联关单与 SemVer 发版。
