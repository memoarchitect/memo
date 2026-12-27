---
id: design-output
title: Design Output Plan
category: Project Management & Planning
standard: 21 CFR Part 820
clauses: ["820.10(c)", "ISO 13485:2016 §7.3.4", "ISO 13485:2016 §4.2.3"]
required_for: ["FDA_510k", "FDA_PMA"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This document lists the design outputs of **{{project.product}}**: the results of design that are used to buy, make, inspect, install and service the device. It shows that each output meets its inputs.

### 1.1 What Belongs in This Document
- The hardware and software items that make up the design.
- The specifications, drawings, code and procedures that define them.
- The acceptance criteria, or where to find them.
- The characteristics that safe and proper use depends on.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **The requirements** → *Design Input Plan* (`21cfr820/design-input`).
- **How the design works** → the architecture and detailed design descriptions.
- **Proof that outputs meet inputs** → *Design Verification Records* (`21cfr820/design-verification`).
- **Release to production** → *Design Transfer Plan* (`21cfr820/transfer-plan`).

> **Regulatory basis:** 21 CFR 820.10(c) applies ISO 13485 clause 7.3; this document covers clause 7.3.4, design and development outputs. The outputs feed the medical device file (clause 4.2.3). The former 21 CFR 820.30 was removed on February 2, 2026.

---

## 2. Design Outputs

### 2.1 Hardware and Software in the Implementation Layer

```memo-query
kind: [PhysicalAssembly, PhysicalComponent, SoftwareComponent, SoftwareSystem]
except: [ManufacturingFixture, ManufacturingTooling, ConnectorPin]
where: layer == "implementation"
display: table
columns: name, kind, layer, doc
sort: name
empty: "No hardware design outputs defined."
```

### 2.2 Software Design Outputs

```memo-query
kind: [SoftwareSystem, SoftwareComponent, SoftwareModule]
where: layer == "implementation"
display: table
columns: name, kind, layer, doc
sort: name
empty: "No software design outputs defined."
```

### 2.3 All Design Outputs

```memo-query
kind: [PhysicalAssembly, PhysicalComponent, SoftwareSystem, SoftwareComponent, SoftwareModule]
except: [ManufacturingFixture, ManufacturingTooling, ConnectorPin]
display: table
columns: name, kind, layer, doc
sort: name
empty: "No design outputs defined."
```

---

## 3. Outputs Traced to Inputs

Each row is a requirement and the design element that satisfies it.

```memo-query
select: relationships
kind: satisfiedBy
display: table
columns: source, target, target.kind
sort: source
empty: "No requirement is linked to a design element that satisfies it."
```

---

## 4. Characteristics Essential for Safe and Proper Use

```memo-query
kind: SafetyRelatedCharacteristic
display: table
columns: name, doc
sort: name
empty: "No SafetyRelatedCharacteristic defined."
```

| Characteristic | Output that defines it | Limit | How it is controlled in production |
| --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ |

---

## 5. Output Documents

| Document | What it defines | Acceptance criteria | Revision | Status |
| --- | --- | --- | --- | --- |
| Engineering drawings | _Form, dimensions, materials_ | _TBD_ | _TBD_ | _TBD_ |
| Software architecture and source code | _Software design and build_ | _TBD_ | _TBD_ | _TBD_ |
| Manufacturing specifications | _Production steps and settings_ | _TBD_ | _TBD_ | _TBD_ |
| Purchasing specifications | _Bought parts and services_ | _TBD_ | _TBD_ | _TBD_ |
| Labeling | _Labels and instructions for use_ | _TBD_ | _TBD_ | _TBD_ |
| Service instructions | _Installation and maintenance_ | _TBD_ | _TBD_ | _TBD_ |

Outputs are approved before release.

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
