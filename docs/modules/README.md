# 专题模块文档（Vertical Slices）

> 本目录用于沉淀后续毕业设计重点深化或新增的垂直切片专题文档。已有 MVP 基础模块保持在全局文档（[`docs/requirements.md`](../requirements.md)、[`docs/data-model.md`](../data-model.md)、[`docs/api-contract.md`](../api-contract.md)）中维护，不强行拆散。

## 推荐专题结构

新增重要专题（如“真实仪器数据接入”、“高级统计分析”或“报告 PDF 模板引擎”）时，可按以下结构在 `docs/modules/<module-name>/` 下组织：

```text
docs/modules/<module-name>/
├── README.md        # 专题概述、文档状态冻结表与待办清单
├── data-model.md    # 增量表结构与约束
├── api-contract.md  # 增量 API 契约
├── ui-spec.md       # 页面交互与状态流转
└── diagrams/        # 专属 .drawio 源文件与导出 .png
```
