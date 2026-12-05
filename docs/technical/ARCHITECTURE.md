# Technical Architecture

> 本文件由 **首席软件架构师 (`architect.md`)** 与 **开发 Agent (`dev.md`)** 共同维护；架构师主责顶层分层与 ADR 演进，Dev 修改 `src/` 时须同步更新受影响的接口与模块说明。

## 1. 模块分层与数据流
- 待补充（按具体项目填写分层依赖方向与核心数据流）

## 2. 六角色多 Agent 协作拓扑与门禁

1. **PM vs Architect 职责分离**：
   - PM（`pm.md`）负责 What & Why（用户反馈裁决、`docs/product/`、业务验收标准 AC）；
   - 首席软件架构师（`architect.md`）负责 How & Boundaries（跨层架构、Schema/公共 API 契约、性能瓶颈突破与解耦演进），严禁直接修改 `src/`、`tests/` 或 `.github/`。
2. **分级派单（Fast-Path vs Arch-Gate）**：
   - 小修、文案调整、局部缺陷由 PM 经自检后直接打 `ready-for-dev` 放行 Dev；
   - 新增子系统/页面、修改数据库 Schema、变更公共 API 契约或跨层重构先打 `needs-arch`（`agent-dev.yml` 全局屏蔽 `needs-arch`），经架构师补齐技术边界与子任务后再移除 `needs-arch` 并打上 `ready-for-dev` 放行。
3. **主动全局演进（Proactive RFC）、战略换挡与遥测钩子**：
   - 架构师结合 `docs/product/NORTH_STAR.md` 与可选运行态遥测（`scripts/collect_telemetry.py`），仅在满足准入门槛时提出 `[RFC]`（`rfc` 标签）；无重大优化点时强制休眠输出 `NO_HIGH_IMPACT_PROPOSAL`。
   - 当连续 2 次主动扫描休眠且 `NORTH_STAR.md` 活跃阶段（`Stage B`）已全部完成或推进中时，联合 PM 生成 `[STRATEGIC-PROPOSAL]`（`rfc` + `needs-human-decision`）请维护者拍板下一阶段方向。
4. **PR 三审门禁与防 Diff 截断误报**：
   - QA 审查验收覆盖（`<!-- [QA-REVIEW] -->`），Security 审查安全漏洞（`<!-- [SEC-AUDIT] -->`），重大/跨层 PR 由架构师补充结构合规复核（`<!-- [ARCH-REVIEW] -->`）。
   - `.github/workflows/agent-qa.yml` 先注入完整改动文件清单（`Changed Files (Complete List)`）与全量测试函数清单（`Test Functions Added/Modified in PR`），再优先展示 `Tests Diff`，防止大 PR 因 Diff 截断导致 QA 误报熔断。
5. **四级渐进式虚拟用户（`L1~L4`）**：
   - `.github/workflows/virtual-user-loop.yml` 每日轮换 `L1~L4` 场景层级，按 `bug` / `ux_gap` / `capability_gap` 回流反馈至 PM 与北极星队列。

## 3. 架构决策记录（ADR）
- 重大演进（`[RFC]`）合入后，应在此补充关键设计取舍、允许的破坏性变更与迁移说明。
