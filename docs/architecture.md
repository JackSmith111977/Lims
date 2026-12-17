# 高校科研实验室信息管理系统（LIMS）— 总体架构设计（Thin Architecture）

> **更新日期**：2026-12-17 ｜ **适用范围**：`Lims` 全栈应用（毕业设计核心系统）
> **核心原则**：**薄总体 + 垂直切片（Just Enough Architecture + Vertical Slice）** —— 全局层冻结跨模块不变量、接口契约与数据防线；已有 MVP 基线统一维护在全局契约中，后续毕业设计深化或新增专题按垂直切片在 [`docs/modules/`](modules/README.md) 独立演进。
> **架构图规范**：系统架构图与业务流程图统一使用 **draw.io** 绘制，`.drawio` 源文件与导出 `.png` 存放在 `docs/diagrams/` 并直接嵌入文档。

---

## 一、 定稿技术栈总览

| 层级 | 选定技术 | 说明 |
|---|---|---|
| **全栈框架** | `Next.js 16 (App Router)` + `React 19` + `TypeScript` | 统一承载页面渲染、Server Components、Route Handlers 与部署入口 |
| **UI 与样式** | `Tailwind CSS v4` | 原子化样式体系与组件化后台界面面板（`src/components/*`） |
| **数据导入导出** | `ExcelJS 4.4` | 服务端安全解析 CSV / XLSX 实验数据并支持结构化报告导出 |
| **认证与数据平台** | `Supabase`（`@supabase/ssr` + `@supabase/supabase-js`） | 托管 Auth 会话、PostgreSQL 关系数据库、RLS 行级权限与 Storage 文件存储 |
| **数据库演进** | `Supabase CLI` + 版本化 SQL Migrations | 26 份迁移脚本完整管理表结构、RLS 策略、触发器与事务 RPC |
| **接口契约** | REST/JSON (`/api/v1/*`) + `OpenAPI 3.2` | 统一前后端接口规范，定义于 [`api-contract.md`](api-contract.md) 与 [`openapi.yaml`](openapi.yaml) |
| **质量与测试** | `ESLint 9` + `Vitest 4` + `Playwright` | 静态检查、服务端规则/校验单元测试与权限路由 E2E 测试 |

---

## 二、 全局系统分层与调用链路

系统采用 **“Next.js 服务端统一守卫 + Supabase PostgreSQL 事务/RLS 兜底”** 的四层架构：浏览器请求经 `src/proxy.ts` 会话代理进入页面或 `/api/v1/*` Route Handlers，所有业务写操作与状态流转均经过 `src/lib/auth/permissions.ts` 权限校验与 `src/lib/server/*` 领域服务，禁止前端页面直连数据库执行越权变更。

![系统总体分层架构图](diagrams/system-architecture.png)

> 可编辑源文件：[system-architecture.drawio](diagrams/system-architecture.drawio)

---

## 三、 核心业务闭环与角色协同

系统围绕 **“项目 → 样品 → 任务 → 数据采集与规则处理 → 结果审核 → 报告签名归档 → 全链路追溯”** 构建可追溯闭环，并由人员、实验方法、仪器设备、试剂耗材与环境监控 5 大基础支撑域与全局治理层（看板、审计、RBAC）协同保障。

![LIMS 核心业务闭环图](diagrams/core-business-flow.png)

> 可编辑源文件：[core-business-flow.drawio](diagrams/core-business-flow.drawio)

---

## 四、 页面信息架构（Site Map）与代码目录边界

### 1. 页面信息架构（Site Map）

```text
├── /                         # 入口重定向（按登录状态跳转 /dashboard 或 /login）
├── /login                    # 统一登录页（系统不开放自助注册，账号由管理员创建）
├── /auth/callback            # Supabase Auth 回调入口
├── /dashboard                # 实验室运行看板（样品/任务/待审核/异常/库存预警统计）
├── /projects                 # 科研项目管理
├── /samples                  # 样品登记与流转节点追踪
├── /tasks                    # 实验任务创建、分配与状态流转
├── /methods                  # 实验方法与多版本管理（含附件存储）
├── /data                     # 实验数据录入、CSV/XLSX 导入、模拟采集与规则处理
├── /reviews                  # 实验结果审核（通过 / 退回 / 需补充）
├── /reports                  # 报告生成、模板、发布、SHA-256 电子签名与归档
│   └── /trace/[id]           # 报告全链路追溯视图（报告 → 审核 → 数据 → 任务 → 样品）
├── /personnel                # 实验室人员档案与资质记录
├── /instruments              # 仪器设备台账、校准维护提醒与模拟数据生成
├── /inventory                # 试剂耗材主档、出入库流水与低库存/临期预警
├── /environment              # 实验室环境监控阈值配置与超限告警记录
└── /admin                    # 系统管理（仅 SYSTEM_ADMIN 等授权角色可见）
    ├── /users                # 用户创建、状态启停与角色分配
    ├── /roles                # RBAC 角色与细粒度权限配置
    ├── /settings             # 实验室、区域、分类与计量单位等基础字典
    └── /audit                # 操作审计日志检索
```

### 2. 源码目录边界（`src/`）

```text
src/
├── proxy.ts                  # Next.js 16 请求代理（会话刷新与未登录拦截）
├── app/                      # App Router 页面与 /api/v1/* Route Handlers
├── components/               # 按业务域拆分的交互面板与导航组件
├── lib/
│   ├── env.ts                # 环境变量解析与运行时守卫
│   ├── sample-flow.ts        # 样品流转状态辅助逻辑
│   ├── admin/                # 管理端序列化与类型定义
│   ├── auth/permissions.ts   # RBAC 角色与权限校验辅助
│   ├── server/               # 核心领域服务层（24 个服务端业务模块）
│   └── supabase/             # client / server / admin / proxy 客户端封装
└── types/
    └── database.ts           # 数据库强类型定义
```

---

## 五、 核心数据域骨架

数据库基于 Supabase PostgreSQL 构建，通过 `supabase/migrations/` 下的 26 份迁移脚本演进，详细字段与约束见 [`docs/data-model.md`](data-model.md)：

1. **认证与权限域**：`sys_user`、`sys_role`、`sys_permission`、`sys_user_role`、`sys_role_permission`、`personnel_profile` 等。
2. **项目与基础字典域**：`laboratory`、`lab_zone`、`dict_item`、`experiment_project`、`experiment_method`、`experiment_method_version`。
3. **样品与任务域**：`sample`、`sample_flow`、`experiment_task`、`task_assignment`、`task_status_history`。
4. **实验数据与处理域**：`experiment_data`、`processing_rule`、`data_processing_run`。
5. **审核与报告域**：`result_review`、`experiment_report`、`experiment_report_history`、`experiment_report_signature`。
6. **设备与维护域**：`instrument`、`instrument_maintenance`。
7. **库存与环境域**：`inventory_item`、`inventory_transaction`、`environment_threshold`、`environment_record`。
8. **附件与审计域**：`attachment`、`audit_log`。

---

## 六、 全局统一契约（跨模块不变量）

1. **三层纵深权限防线**：浏览器端仅使用受限客户端；所有 `/api/v1/*` Route Handlers 必须执行服务端会话与权限校验；PostgreSQL 业务表全部启用 RLS 策略兜底。`SUPABASE_SERVICE_ROLE_KEY` 仅允许在受控服务端运行（如用户管理与管理员初始化），严禁暴露至客户端包。
2. **原始数据不可覆盖**：实验原始读数与规则处理结果分离保存；处理运行记录关联规则版本、操作人及说明；已审核或已归档的数据受状态机保护，禁止静默篡改。
3. **业务编号唯一性与状态机约束**：样品编号、任务编号、设备编号与报告编号（`report_code + version_no`）全局唯一且由后端生成；核心状态流转（样品、任务、审核、报告）必须由服务端校验或事务 RPC 推进。
4. **审计日志只追加不修改**：所有关键写操作、权限调整、审核决定、报告发布/签名与资源变动均写入只追加的 `audit_log`，且不记录密码、Token 等敏感凭据。
5. **数据库迁移铁律**：任何表结构、RLS 策略或 RPC 函数变更必须通过 `supabase/migrations/` 管理，严禁只改线上控制台而不留迁移脚本。
