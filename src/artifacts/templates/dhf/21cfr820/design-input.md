---
id: design-input
title: Design Input Plan
category: Project Management & Planning
standard: 21 CFR Part 820
clauses: ["820.10(c)", "ISO 13485:2016 §7.3.3"]
required_for: ["FDA_510k", "FDA_PMA"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose

Defines design inputs for **{{project.product}}** per 21 CFR 820.10(c) and ISO 13485:2016 §7.3.3. Design inputs are the physical and performance requirements to which the device design must conform.

---

## 2. Design Input Requirements

### 2.1 Performance Requirements

```memo-query
kind: Requirement
display: table
columns: name, layer, doc
sort: name
empty: "No system requirements defined."
```

### 2.2 Design Inputs from User Needs

```memo-query
kind: [Requirement, Need]
display: table
columns: name, layer, doc
sort: name
empty: "No design inputs defined. Add DesignInput elements."
```

---

## 3. Regulatory and Standards Requirements

Complete the table below for **{{project.product}}**:

| Standard | Requirement | Input Reference |
| --- | --- | --- |
| 21 CFR 820.10(c), ISO 13485:2016 §7.3 | Design and development | |
| ISO 14971 | Risk management requirements | |
| IEC 62304 | Software development | |

---

## 4. Design Input Review

Record the review of design inputs for completeness, unambiguity, and absence of conflicts per 21 CFR 820.10(c) and ISO 13485:2016 §7.3.3.

_[TODO: Document the design input review process and sign-off]_

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}
