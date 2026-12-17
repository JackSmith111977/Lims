<div align="center">

# 实验室信息管理系统（LIMS）

<p><strong>面向高校科研实验室的 Web 全栈信息管理系统（毕业设计项目）</strong></p>

<p>
  <a href="https://github.com/JackSmith111977/Lims/actions/workflows/quality-gates.yml">
    <img src="https://github.com/JackSmith111977/Lims/actions/workflows/quality-gates.yml/badge.svg" alt="Quality Gates">
  </a>
  <img src="https://img.shields.io/badge/Next.js-16-000000?style=flat-square&logo=nextdotjs&logoColor=white" alt="Next.js 16">
  <img src="https://img.shields.io/badge/React-19-61DAFB?style=flat-square&logo=react&logoColor=black" alt="React 19">
  <img src="https://img.shields.io/badge/TypeScript-5-3178C6?style=flat-square&logo=typescript&logoColor=white" alt="TypeScript 5">
  <img src="https://img.shields.io/badge/Supabase-PostgreSQL%20%2B%20Auth%20%2B%20RLS-3ECF8E?style=flat-square&logo=supabase&logoColor=white" alt="Supabase">
</p>

<p>
  <a href="#核心亮点">核心亮点</a> ·
  <a href="#系统架构">系统架构</a> ·
  <a href="#核心业务闭环">核心闭环</a> ·
  <a href="#快速开始">快速开始</a> ·
  <a href="#模块现状与路线图">路线图</a> ·
  <a href="#项目文档索引">文档索引</a>
</p>

</div>

---

> **当前基线：`v0.1.0` MVP 已合入 `main`** —— 覆盖 **16 个前端业务与管理页面**、**50+ 个 `/api/v1/*` REST 端点**、**26 份 Supabase PostgreSQL 迁移脚本**、**23 个单元测试套件（95 条用例）** 及 **12 个 Playwright 权限 E2E 测试**，形成“项目 → 样品 → 任务 → 数据 → 审核 → 报告 → 追溯”的完整实验闭环。

---

## 核心亮点

- **全链路可追溯实验闭环**：围绕科研项目、样品登记与流转节点、实验任务分配、方法版本、数据采集/处理、结果审核与报告发布建立关联外键，支持从任意报告一键回溯全流程节点（`/reports/trace/[id]`）。
- **纵深三层权限与数据隔离**：基于 Supabase Auth 会话、Next.js 服务端 RBAC 细粒度权限校验以及 PostgreSQL RLS 行级安全策略，严格隔离系统管理员、实验室管理员、项目负责人与普通实验人员的数据边界。
- **原始数据不可变与 SHA-256 电子签名**：实验原始读数与规则处理结果分表存储，处理运行保留规则版本与操作人记录；已发布报告支持服务端基于不可变快照计算 SHA-256 签名并写入只追加审计日志。
- **多源数据录入与全维度资源预警**：支持手工录入、ExcelJS 解析 CSV/XLSX 批量导入与模拟仪器采集；覆盖仪器校准/维护提醒、试剂耗材低库存/临期预警及实验室温湿度超限告警。

---

## 系统架构

<div align="center">
  <img src="docs/diagrams/system-architecture.png" alt="LIMS 系统总体分层架构图" width="100%">
</div>

### 技术栈

| 层级 | 选型 |
| --- | --- |
| **前端框架与 UI** | `Next.js 16 (App Router)`、`React 19`、`TypeScript 5`、`Tailwind CSS v4` |
| **数据导入导出** | `ExcelJS 4.4`（CSV / XLSX 解析与报告导出） |
| **后端与数据平台** | Next.js Route Handlers（`/api/v1/*`）、`Supabase Auth`、`PostgreSQL`（RLS + 事务 RPC）、`Supabase Storage` |
| **工程化与质量门禁** | `ESLint 9`、`Vitest 4`、`Playwright`、`Supabase CLI`、GitHub Actions CI |

---

## 核心业务闭环

<div align="center">
  <img src="docs/diagrams/core-business-flow.png" alt="LIMS 核心业务闭环图" width="100%">
</div>

> 系统定位为单高校科研实验室 Web 管理系统。真实仪器硬件直连、跨组织多租户与外部 ERP/MES 集成不在基础交付范围内，相关能力通过模拟仪器数据、文件导入及开放接口预留扩展。

---

## 快速开始

### 环境要求

- Git、Node.js `24.x`（最低兼容 `20.9`）、npm `11.x`
- 一个你有权限使用的远程 Supabase 项目（不依赖本地 Docker）

<details>
<summary><strong>展开查看完整本地安装、数据库迁移与启动步骤</strong></summary>

### 1. 拉取仓库与安装依赖

```bash
git clone https://github.com/JackSmith111977/Lims.git
cd Lims
npm ci
```

> Windows PowerShell 如提示禁止执行 `npm.ps1`，改用 `npm.cmd`（例如 `npm.cmd ci`、`npm.cmd run dev`）。

### 2. 配置本地环境变量

```powershell
Copy-Item .env.example .env.local
```

编辑 `.env.local` 填入你的 Supabase 项目信息（严禁提交或泄露 `SUPABASE_SERVICE_ROLE_KEY`）：

```dotenv
NEXT_PUBLIC_SUPABASE_URL=https://<your-project-ref>.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=<Supabase anon 或 publishable public key>
SUPABASE_SERVICE_ROLE_KEY=<Supabase service_role secret key>
```

### 3. 推送数据库迁移

```powershell
npx.cmd supabase login
npx.cmd supabase link --project-ref <your-project-ref>
npm.cmd run supabase:migrations
npm.cmd run supabase:dry-run
npm.cmd run supabase:push
```

### 4. 初始化首个管理员

```powershell
$env:BOOTSTRAP_ADMIN_EMAIL = "admin@example.com"
$env:BOOTSTRAP_ADMIN_PASSWORD = "请使用至少 8 位的强密码"
npm.cmd run bootstrap:admin
Remove-Item Env:BOOTSTRAP_ADMIN_EMAIL -ErrorAction SilentlyContinue
Remove-Item Env:BOOTSTRAP_ADMIN_PASSWORD -ErrorAction SilentlyContinue
```

详细说明见 [`docs/ops/initial-admin-bootstrap.md`](docs/ops/initial-admin-bootstrap.md)。

### 5. 启动与验证

```powershell
npm.cmd run dev        # 启动开发服务器（http://localhost:3000/login）
npm.cmd run lint       # ESLint 检查
npm.cmd test           # Vitest 单元测试
npm.cmd run build      # Next.js 生产构建
npm.cmd run test:e2e   # Playwright E2E 测试
```

</details>

---

## 模块现状与路线图

| 模块 / 专题 | 状态 | 覆盖能力 |
| --- | --- | --- |
| **用户权限与系统治理** | `✅ 已落地` | 登录认证、RBAC 角色/权限管理、基础字典设置、只追加审计日志 |
| **项目、样品与实验任务** | `✅ 已落地` | 科研项目、样品唯一编号与流转节点、方法多版本、任务分配与状态流转 |
| **实验数据、审核与报告追溯** | `✅ 已落地` | 数据录入与 CSV/XLSX 导入、规则处理、退回重做审核、模板/SHA-256 签名/归档与全链路追溯 |
| **仪器、耗材、环境与看板** | `✅ 已落地` | 设备台账与模拟采集、校准提醒、出入库流水与低库存预警、环境阈值告警、按权限过滤看板 |
| **毕业设计深化专题** | `🚧 规划中` | 见 [`未来开发计划（roadmap.md）`](docs/roadmap.md)、[`参考能力差距分析`](docs/references/LIMS-capability-gap-analysis.md) 与 [`专题模块目录`](docs/modules/README.md) |

---

## 项目文档索引

- **核心设计契约**：
  - [系统需求基线（requirements.md）](docs/requirements.md)
  - [总体架构设计（architecture.md）](docs/architecture.md)
  - [全局数据模型（data-model.md）](docs/data-model.md)
  - [REST API 契约（api-contract.md）](docs/api-contract.md) 与 [OpenAPI 3.2 规范（openapi.yaml）](docs/openapi.yaml)
- **工程与专题规范**：
  - [未来开发计划与待开发清单（roadmap.md）](docs/roadmap.md)
  - [工程管理与开发规范（engineering-rules.md）](docs/engineering-rules.md)
  - [专题模块目录（docs/modules/）](docs/modules/README.md)
  - [界面截图目录（docs/assets/screenshots/）](docs/assets/screenshots/README.md)
- **演示与运维手册**：
  - [答辩演示运行手册（demo-runbook.md）](docs/demo/demo-runbook.md) 与 [演示脚本目录（scripts/demo/）](scripts/demo/)
  - [数据库备份与恢复手册（backup-recovery.md）](docs/ops/backup-recovery.md)
  - [首个管理员初始化手册（initial-admin-bootstrap.md）](docs/ops/initial-admin-bootstrap.md)
- **标准与论文参考资料**：
  - [GB/T 40343—2021 项目化分析](docs/references/GB-T-40343-2021-智能实验室信息管理系统功能要求-分析.md)（[标准原文 PDF](docs/references/GBT+40343-2021.pdf)）
  - [LIMS 能力差距分析与下一阶段规划](docs/references/LIMS-capability-gap-analysis.md)
- **变更记录**：[CHANGELOG.md](CHANGELOG.md)
