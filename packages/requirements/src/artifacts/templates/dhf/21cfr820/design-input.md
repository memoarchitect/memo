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

## 1. Purpose and Document Scope

This document gathers the design inputs for **{{project.product}}** and records their review. A design input is a requirement the design must meet, complete and clear enough to test.

### 1.1 What Belongs in This Document
- Function, performance, usability and safety requirements, derived from the intended use.
- Requirements from regulations and standards.
- Requirements that come from risk management.
- What was taken over from earlier, similar designs.
- The review that found the inputs complete, clear, testable and free of conflict.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **The needs behind the inputs** → *User Needs Document* (`21cfr820/user-needs`).
- **The requirements in full** → *System*, *Software* and *Hardware Requirements Specifications* (`system/syrs`, `iec-62304/srs`, `iec-60601/hrs`).
- **What the design produced** → *Design Output Plan* (`21cfr820/design-output`).

> **Regulatory basis:** 21 CFR 820.10(c) applies ISO 13485 clause 7.3; this document covers clause 7.3.3, design and development inputs. The former 21 CFR 820.30 was removed on February 2, 2026.

---

## 2. Design Input Requirements

### 2.1 Requirements

```memo-query
kind: Requirement
display: table
columns: name, requirementType, layer, doc, acceptanceCriteria
sort: name
empty: "No system requirements defined."
```

### 2.2 Needs and Requirements Together

```memo-query
kind: [Requirement, Need]
display: table
columns: name, kind, layer, doc
sort: name
empty: "No design inputs defined. Add Need or Requirement elements."
```

### 2.3 Where Each Input Comes From

```memo-query
select: relationships
kind: derivesFrom
display: table
columns: source, source.kind, target, target.kind
sort: source
empty: "No DerivesFrom link defined."
```

### 2.4 Inputs From Risk Management

A risk control that the design must carry out is a design input.

```memo-query
kind: RiskControlMeasure
except: CyberMitigation
display: table
columns: name, controlKind, implementationKind, doc
sort: name
empty: "No RiskControlMeasure defined."
```

---

## 3. Regulatory and Standards Requirements

```memo-standards
display: summary
empty: "No standards are in scope. Declare a `RegulatedDevice` with a jurisdiction."
```

| Standard or regulation | What it demands of the design | Input |
| --- | --- | --- |
| 21 CFR 820.10(c) and ISO 13485 clause 7.3 | _Controlled design and development_ | _TBD_ |
| ISO 14971 | _Risk controls_ | _TBD_ |
| IEC 62304 | _Software development_ | _TBD_ |

### 3.1 Inputs From Similar Designs

| Earlier design | What is taken over | Known problems to avoid |
| --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ |

---

## 4. Design Input Review

| Check | Result | Action |
| --- | --- | --- |
| Every need leads to at least one input | _TBD_ | _TBD_ |
| Every input can be verified or validated, with a stated limit | _TBD_ | _TBD_ |
| No input is unclear or conflicts with another | _TBD_ | _TBD_ |
| Every risk control for the design is included | _TBD_ | _TBD_ |
| Applicable standards and regulations are covered | _TBD_ | _TBD_ |

| Reviewers | Date | Decision |
| --- | --- | --- |
| _TBD_ | _TBD_ | _Approved, or approved with actions_ |

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
