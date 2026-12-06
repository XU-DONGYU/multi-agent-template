# Antigravity Remote Agents Cloud Automations

本目录定义多 Agent 协作闭环中可选的 3 个云端定时自动化规格（适合托管在隔离 Linux 云端容器内无状态运行，不依赖本地电脑开机或本地磁盘工作区）。

> 注意：请按需开启自动化开关；当项目进入人工主导收敛期或需要控制成本时，建议暂停每日/每小时定时触发，仅保留手动按需调度。

---

## 1. Remote Project 前置配置

1. **关联 GitHub 仓库**：
   - 在云端 Agent 项目中关联你的目标仓库 `<OWNER>/<REPO>`。
   - 新对话启动时会自动执行仓库根目录的 `.agents/environment.json`（调用 `.agents/scripts/remote_env_setup.sh` 构建项目、确认/安装 `gh` CLI 并配置默认 Git 提交身份）。
2. **环境变量（Environment variables）**：
   | 变量名 | 用途 | 备注 |
   |---|---|---|
   | `GH_TOKEN` | GitHub CLI (`gh`) 与 `git push` 鉴权 | 需具备 `<OWNER>/<REPO>` 的 `repo` 与 `workflow` 权限 |
   | `TELEMETRY_HOST` | （可选）生产主机连接目标 | 例如 `readonly@your-server.example.com` |
   | `TELEMETRY_HOST_KEY` | （可选）生产主机 SSH Ed25519 公钥指纹 | 格式：`<host> ssh-ed25519 AAAA...` |
   | `TELEMETRY_SSH_KEY_B64` | （可选）单行 Base64 编码的只读遥测私钥 | 建议在服务端 `authorized_keys` 通过 `ForceCommand` + `restrict` 锁死只读遥测 |

> **Architect 状态持久化**：周报连续休眠计数 `ARCHITECT_SLEEP_STREAK` 与 `ARCHITECT_LAST_RUN` 保存在 GitHub Repository Variables 中，由 `.agents/scripts/architect_sleep_state.py` 读写，确保云端无状态容器跨次运行不丢失计数。

---

## 2. 3 个云端定时自动化规格（Automations）

---

### Automation 1：`PM, Architect & Security Poll`
- **Schedule (Cron)**：`CRON_TZ=Asia/Shanghai 0 * * * *`（每小时整点，按需开启）
- **Prompt**：

```text
Run the hourly reactive triage, architecture gate, and PR audit loop for <OWNER>/<REPO> in this remote environment.
First run `unset HTTP_PROXY HTTPS_PROXY http_proxy https_proxy`, ensure `origin/main` is fetched (`git fetch origin && git checkout -B main origin/main`), and verify `gh auth status` works via `GH_TOKEN`. Never edit `src/`, `tests/`, `.github/`, or `AGENTS.md` directly.

1) PM Role — Triage open `user-feedback` issues:
- List open issues: `gh issue list -R <OWNER>/<REPO> --label user-feedback --state open --json number,title,body,comments`.
- All `user-feedback` issues MUST be triaged by PM first (never add `ready-for-dev` directly onto a `user-feedback` issue).
- For each open `user-feedback` issue, read `.agents/prompts/pm.md` and verify the real implementation read-only in `src/` and `tests/`.
  - Case A (not an issue / already implemented with test evidence / duplicate / invalid): post a verification comment citing exact `src/...` and `tests/...` (or `docs/product/...`) evidence and close the issue (`gh issue close`). If "already implemented" lacks test evidence, do NOT close; route to Case B to open a test-gap issue.
  - Case B (valid issue needing changes):
    - For localized fixes or small enhancements: create a separate issue referencing `来源反馈：#<vu_id>` with label `ready-for-dev` (<=5 ACs, each mapped to tests or manual steps, plus `## 回归影响面`).
    - For new subsystems, cross-layer refactors, schema/DB changes, or public API contract changes: create a separate issue labeled `needs-arch` (NOT `ready-for-dev`).
    - If `docs/product/` needs updating, open a PR off `origin/main` with `Closes #<vu_id>` if docs alone resolve it.
    - Comment on the original `user-feedback` issue linking the new issue/PR and immediately close the original `user-feedback` issue.

2) Architect Reactive Role — Design `needs-arch` issues & review major open PRs:
- 2a) List open `needs-arch` issues: `gh issue list -R <OWNER>/<REPO> --label needs-arch --state open --json number,title,body,comments`. For each, read `.agents/prompts/architect.md`, inspect the codebase read-only, post a concrete design comment (module boundaries, interface/data-flow contract, allowed breaking changes, sequential subtasks, and objective test ACs), open a `docs/technical/` PR off `origin/main` if top-level architecture docs need updating, and hand off to Dev via `gh issue edit <num> -R <OWNER>/<REPO> --remove-label needs-arch --add-label ready-for-dev`.
- 2b) List open PRs: `gh pr list -R <OWNER>/<REPO> --state open --json number,title,headRefName,labels,comments`. For any PR labeled `rfc` or touching cross-layer architecture / `docs/technical/ARCHITECTURE.md` / multiple top-level packages that does NOT yet have a `<!-- [ARCH-REVIEW] -->` comment: inspect `gh pr diff <num> -R <OWNER>/<REPO>`, verify architecture layering, and post a structured comment starting with `<!-- [ARCH-REVIEW] -->`. If changes are required (and PR lacks `needs-human-decision` and does not touch `.github/`/`AGENTS.md`), dispatch `gh workflow run agent-dev-rework.yml -R <OWNER>/<REPO> -f pr_number=<num>`.

3) Security Role — Audit unreviewed open PRs:
- List open PRs (`gh pr list -R <OWNER>/<REPO> --state open --json number,title,headRefName,comments`). Skip any PR that already has a `<!-- [SEC-AUDIT] -->` comment.
- For each unreviewed open PR, follow `.agents/prompts/security.md`, inspect `gh pr diff <num> -R <OWNER>/<REPO>`, and post a concise (<10 lines) audit comment starting with `<!-- [SEC-AUDIT] -->`.
- If risk is Critical or High (and PR lacks `needs-human-decision` and does not touch `.github/`/`AGENTS.md`), dispatch `gh workflow run agent-dev-rework.yml -R <OWNER>/<REPO> -f pr_number=<num>`.

4) Output a concise summary of all actions taken (or confirm everything is up to date if no action was needed).
```

---

### Automation 2：`PM Proactive Review`
- **Schedule (Cron)**：`CRON_TZ=Asia/Shanghai 0 10 * * *`（每天 10:00，按需开启）
- **Prompt**：

```text
Perform the daily proactive PM review for <OWNER>/<REPO> in this remote environment.
First run `unset HTTP_PROXY HTTPS_PROXY http_proxy https_proxy` and sync cleanly to `origin/main` (`git fetch origin && git checkout -B main origin/main`). Never modify `src/`, `tests/`, `.github/`, or `AGENTS.md`.

1) Check queue & reconcile product docs:
- List open `ready-for-dev` issues (`gh issue list -R <OWNER>/<REPO> --label ready-for-dev --state open --json number,title`) and recent merged PRs (`gh pr list -R <OWNER>/<REPO> --state merged --limit 15 --json number,title`).
- Reconcile `docs/product/ROADMAP.md` and `docs/product/NORTH_STAR.md` if any merged PRs / closed issues are out of sync.

2) Check queue saturation:
- If there are already 3 or more open `ready-for-dev` issues and no doc reconciliation PR was needed, reply briefly that the queue is full and stop.

3) Proactive Stage B planning:
- Read `.agents/prompts/pm.md`, `docs/product/NORTH_STAR.md` (active `Stage B`), `docs/product/PRD.md`, `docs/product/ROADMAP.md`, and `docs/product/USER_GUIDE.md`.
- List all open issues (`gh issue list -R <OWNER>/<REPO> --state open --json number,title,labels`) to avoid duplicates, and inspect relevant `src/` and `tests/` files read-only.
- Prioritize remaining `Stage B` items in `NORTH_STAR.md` (strictly forbidden to start `Stage C` without human approval).
- Propose 1-2 high-value, non-duplicate atomic issues citing exact file paths/symbols and test expectations (`ready-for-dev` for localized items; `needs-arch` for cross-layer/new-subsystem/schema/public-API items).
- Update `docs/product/ROADMAP.md` on a dedicated branch off `origin/main`, run `make test`, commit, push, and open a PR (`gh pr create`).

4) Summarize all created issues/PRs or doc updates cleanly.
```

---

### Automation 3：`Chief Architect RFC Review`
- **Schedule (Cron)**：`CRON_TZ=Asia/Shanghai 0 11 * * 1`（每周一 11:00，按需开启）
- **Prompt**：

```text
Perform the weekly Chief Software Architect global RFC review for <OWNER>/<REPO> in this remote environment.
First run `unset HTTP_PROXY HTTPS_PROXY http_proxy https_proxy` and sync cleanly to `origin/main` (`git fetch origin && git checkout -B main origin/main`). Never edit `src/`, `tests/`, `.github/`, or `AGENTS.md`.

1) Check open Architect queues:
- Check `gh issue list -R <OWNER>/<REPO> --label rfc --state open --json number,title` and `gh issue list -R <OWNER>/<REPO> --label needs-arch --state open --json number,title`.
- If there are already 2 or more combined open items, run `python3 .agents/scripts/architect_sleep_state.py record --repo <OWNER>/<REPO> --outcome queue-full --detail "open>=2"` and output `NO_HIGH_IMPACT_PROPOSAL`.

2) Collect read-only production telemetry, sleep streak, and global context:
- Read previous consecutive sleep streak: `python3 .agents/scripts/architect_sleep_state.py get --repo <OWNER>/<REPO> --json`.
- Read `docs/product/NORTH_STAR.md` and count open Stage B work / high-priority blockers (`gh issue list -R <OWNER>/<REPO> --state open --json number,title,labels`).
- Collect telemetry via `bash .agents/scripts/fetch_prod_telemetry.sh --sleep-streak <STREAK> --stage-b-open-work <OPEN_STAGE_B> --high-blockers <HIGH_BLOCKERS>`.
- Read `.agents/prompts/architect.md`, `docs/technical/ARCHITECTURE.md`, `docs/product/PRD.md`, recent merged PRs (`gh pr list -R <OWNER>/<REPO> --state merged --limit 15 --json number,title`), and inspect `src/`.

3) Enforce admission & forbidden rules:
- Strictly reject forbidden low-value work (formatting, lint, naming, unused imports, micro-refactors, doc-only tweaks, unneeded dependency upgrades, excessive try-catch).
- Require at least one of the 4 admission thresholds: core capability leap, >30% quantifiable performance breakthrough, critical architectural decoupling, or core UX/IA reshape.

4) Decide outcome (Strategic Shift vs Sleep vs RFC):
- Strategic Shift: ONLY if `strategic_shift.eligible` is `true` (sleep streak >= 2 AND Stage B saturated AND high_blockers == 0), open 1 `## [STRATEGIC-PROPOSAL] <next-stage options>` Issue with labels `rfc` and `needs-human-decision`, run `python3 .agents/scripts/architect_sleep_state.py record --repo <OWNER>/<REPO> --outcome strategic-proposal --detail "#<num>"`, and summarize.
- Sleep: Otherwise if no high-impact proposal qualifies, NEVER pad — run `python3 .agents/scripts/architect_sleep_state.py record --repo <OWNER>/<REPO> --outcome sleep`, and output ONLY `NO_HIGH_IMPACT_PROPOSAL`.
- High-Impact RFC: If one proposal qualifies, create at most 1 GitHub Issue strictly following `## [RFC] <重大优化标题>` with labels `rfc` and `ready-for-dev` (or `needs-human-decision` if breaking), optionally open a `docs/technical/` PR off `origin/main`, run `python3 .agents/scripts/architect_sleep_state.py record --repo <OWNER>/<REPO> --outcome rfc --detail "#<num>"`, and summarize.
```
