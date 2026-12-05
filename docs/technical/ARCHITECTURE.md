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
3. **主动全局演进（Proactive RFC）与强制休眠**：
   - 架构师按准入门槛（核心功能跃升 / 量化性能突破 >30% / 关键架构解耦 / 核心体验重塑）提出 `[RFC]` Issue（`rfc` 标签）；不存在满足门槛的重大优化点时严禁凑数，强制输出 `NO_HIGH_IMPACT_PROPOSAL`。
4. **PR 三审门禁**：
   - QA 审查验收覆盖（`<!-- [QA-REVIEW] -->`），Security 审查安全漏洞（`<!-- [SEC-AUDIT] -->`），重大/跨层 PR 由架构师补充结构合规复核（`<!-- [ARCH-REVIEW] -->`）。

## 3. 架构决策记录（ADR）
- 重大演进（`[RFC]`）合入后，应在此补充关键设计取舍、允许的破坏性变更与迁移说明。
