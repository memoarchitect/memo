---
id: transfer-plan
title: Design Transfer Plan
category: Project Management & Planning
standard: 21 CFR Part 820
clauses: ["820.10(c)", "ISO 13485:2016 §7.3.8"]
required_for: ["FDA_510k", "FDA_PMA"]
---

{{include:shared/snippets/document-control-header.md}}

---

## 1. Purpose

Defines design transfer activities for **{{project.product}}** per 21 CFR 820.10(c) and ISO 13485:2016 §7.3.8, ensuring device design is correctly translated to production specifications.

---

## 2. Transfer Checklist

Checklist of items required before design transfer to production is complete:

| Activity | Responsible | Completion Date | Status |
| --- | --- | --- | --- |
| Engineering drawings released to production | | | |
| Software build process documented | | | |
| Production procedures validated | | | |
| Test equipment calibrated | | | |
| Production personnel trained | | | |
| First article inspection completed | | | |

---

## 3. Production Specifications

Production specifications derived from the design outputs:

```memo-query
kind: [HardwareComponent, HardwareAssembly, SoftwareSystem, SoftwareComponent, SoftwareModule]
display: table
columns: name, layer, doc
sort: name
empty: "No design outputs defined."
```

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}
