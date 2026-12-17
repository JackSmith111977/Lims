# 高校科研实验室信息管理系统（LIMS）— 工程管理与开发规范

> **更新日期**：2026-12-17 ｜ **适用范围**：`Lims` 仓库（毕业设计全栈工程）
> 本文档确立本仓库的 Git 协作、数据库迁移、文档与绘图以及提交前验证规范，兼顾现代 AI Agent 协作效率与工程可追溯性。

---

## 一、 仓库边界与安全红线

- **严禁提交至 Git（仅保留在本地）**：
  - 环境变量与本地凭据文件：`.env`、`.env.local`、`.env.*.local`（仅允许提交 `.env.example` 与 `docs/demo/demo.env.local.example` 占位模板）。
  - 任何 Supabase Service Role Key、Access Token、数据库密码或真实用户个人数据。
  - 构建与运行产物：`node_modules/`、`.next/`、Playwright 报告与临时日志文件。
- **开发准入**：修改代码或需求前，优先查阅 [`AGENTS.md`](../AGENTS.md) 与 `docs/` 下的核心权威文档（[`requirements.md`](requirements.md)、[`architecture.md`](architecture.md)、[`data-model.md`](data-model.md)、[`api-contract.md`](api-contract.md)）。

---

## 二、 分支模型与 Commit 规范

### 1. 分支模型
采用简洁的 **单主干 + 短期特性分支** 模型：
- `main`：主干分支，始终保持 `lint`、`test` 与 `build` 可通过状态。
- 开发新功能、毕业设计深化专题或修复缺陷时，从 `main` 切出短期分支：
  - 新功能：`feat/<scope>-<desc>`（例如 `feat/instrument-csv-parser`）
  - 缺陷修复：`fix/<scope>-<desc>`（例如 `fix/report-signature-hash`）
  - 文档或重构：`docs/<desc>` / `refactor/<scope>-<desc>`
- 验证通过合并至 `main` 后及时清理已合并分支。

### 2. Commit 信息格式
推荐采用 **Conventional Commits** 格式：

```text
<type>(<scope>): <简体中文简述>
```

常用 `type`：`feat`（新功能）、`fix`（缺陷修复）、`docs`（文档/架构图）、`refactor`（重构）、`test`（测试）、`chore`（配置/杂项）、`ci`（CI 流程）。

---

## 三、 版本管理与数据库迁移铁律

1. **语义化版本（SemVer）**：`package.json` 中的版本号遵循 `MAJOR.MINOR.PATCH`。重要阶段性交付或论文定稿里程碑可在 `main` 打 Git Tag，并在 [`CHANGELOG.md`](../CHANGELOG.md) 中归档面向使用者的关键变更。
2. **数据库迁移铁律（Supabase Migrations）**：
   - 严禁直接在远程 Supabase Dashboard 手工修改已纳管的表结构、RLS 策略或 RPC 而不留脚本。
   - 所有数据库变更必须通过 `supabase/migrations/` 下的增量 SQL 脚本推进，确保任意新建 Supabase 项目按顺序执行 `supabase db push` 即可完整还原结构。
3. **契约同步**：当新增或修改数据表字段、`/api/v1/*` 路由或核心业务状态流转时，同步更新 [`data-model.md`](data-model.md)、[`api-contract.md`](api-contract.md) / [`openapi.yaml`](openapi.yaml) 或 [`requirements.md`](requirements.md)。

---

## 四、 注释、文档与绘图规范

1. **语言约定**：项目文档、代码注释与 Docstring 默认使用**简体中文**；代码标识符、配置键、路由路径与常用技术术语保留英文。注释重点写清**业务意图（Why）与状态/权限边界**，不写复述语法的废话。
2. **全局基线 vs. 专题切片**：
   - 已有 MVP 模块的需求、表结构与接口统一维护在 `docs/` 根目录核心文档，不按菜单过度拆散。
   - 后续毕设重点深化或新增的独立专题，在 [`docs/modules/`](modules/README.md) 下按垂直切片组织。
3. **draw.io 绘图规范**：
   - 架构图、业务流程图与 ER 图统一使用 **draw.io** 绘制，同时保留可编辑 `.drawio` 源文件与导出 `.png`（存放在 `docs/diagrams/` 或 `docs/modules/<name>/diagrams/`），禁止使用粗糙 ASCII 框图代替正式架构图。

---

## 五、 提交前质量门禁

代码或配置修改后提交前，本地需跑通以下检查（GitHub Actions [`.github/workflows/quality-gates.yml`](../.github/workflows/quality-gates.yml) 同步执行）：

```powershell
npm.cmd run lint
npm.cmd run test
npm.cmd run build
```

涉及页面权限守卫、核心业务状态流转或新建 API 路由时，应补充对应 Vitest 单元测试或 Playwright E2E 用例（`tests/`）。
