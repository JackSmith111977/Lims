# AGENTS.md

## 项目定位与技术栈

- 本项目是面向高校科研实验室的 Web 实验室信息管理系统（LIMS，毕业设计项目）。
- 核心技术栈：Next.js 16（App Router）、React 19、TypeScript、Tailwind CSS v4、ExcelJS、Supabase（Auth / PostgreSQL / RLS / Storage）。

## 核心权威参考

开展需求分析、架构调整或功能开发时，优先查阅以下核心文档：

- 系统需求：`docs/requirements.md`
- 总体架构：`docs/architecture.md`（配套图表位于 `docs/diagrams/`）
- 数据模型：`docs/data-model.md`
- 接口契约：`docs/api-contract.md` 与 `docs/openapi.yaml`
- 工程规范：`docs/engineering-rules.md`
- 专题扩展：`docs/modules/README.md`
- 演示与运维：`docs/demo/demo-runbook.md`、`docs/ops/backup-recovery.md`、`docs/ops/initial-admin-bootstrap.md`
- 标准与规划参考：`docs/references/`

## 工程协作底线

- **数据库演进**：所有表结构、RLS 策略和 RPC 变更必须通过 `supabase/migrations/` 管理，严禁只改线上库而不留迁移脚本。
- **契约同步**：当新增或修改数据表结构、API 路由或核心业务状态流转时，同步更新 `docs/data-model.md`、`docs/api-contract.md` / `docs/openapi.yaml` 或 `docs/requirements.md`。
- **架构图规范**：新增或修改架构图/流程图统一使用 draw.io 维护 `.drawio` 源文件与导出 `.png`。
- **安全与敏感信息**：严禁读取、回显或提交 `.env.local`、`.env.demo.local`、Service Role Key、数据库密码、Access Token 或真实用户敏感数据。
- **交付验证**：修改代码后提交前，至少在本地跑通 `npm run lint`、`npm run test` 和 `npm run build`；涉及页面权限或主流程变更时补充对应单元测试或 Playwright E2E 测试。

## 问题定位与排障原则

- 现有信息不足或连续试错未解决时，停止盲目修改，优先核对本地配置、迁移历史、类型定义和官方一手文档，先明确根因再实施修复。
