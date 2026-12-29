---
id: transfer-plan
title: Design Transfer Plan
category: Project Management & Planning
standard: 21 CFR Part 820
clauses: ["820.10(c)", "ISO 13485:2016 §7.3.8", "ISO 13485:2016 §7.5.6", "ISO 13485:2016 §4.2.3"]
required_for: ["FDA_510k", "FDA_PMA"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This plan sets out how the design of **{{project.product}}** becomes production specifications, and how it is shown that production can make the device as designed.

### 1.1 What Belongs in This Document
- The outputs handed over, and the production specification each one becomes.
- The checks that production can meet the product requirements.
- Process validation where the result cannot be fully inspected.
- Suppliers, equipment, training and the first production units.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **The design outputs themselves** → *Design Output Plan* (`21cfr820/design-output`).
- **Label content** → *Labeling Specification* (`labeling/labeling-spec`).
- **Validation of the device in use** → *Design Validation Records* (`21cfr820/design-validation`).
- **Routine production records** → the quality system.

> **Regulatory basis:** 21 CFR 820.10(c) applies ISO 13485 clause 7.3; this document covers clause 7.3.8, design and development transfer. The former 21 CFR 820.30 was removed on February 2, 2026.

---

## 2. Transfer Checklist

| Activity | Responsible | Evidence | Completion Date | Status |
| --- | --- | --- | --- | --- |
| Engineering drawings released to production | | | | |
| Software build process documented and repeatable | | | | |
| Production procedures validated | | | | |
| Test equipment calibrated | | | | |
| Production personnel trained | | | | |
| Suppliers approved for each critical part | | | | |
| First article inspection completed | | | | |
| Medical device file complete | | | | |

---

## 3. Production Specifications

### 3.1 Design Outputs to Transfer

```memo-query
kind: [PhysicalAssembly, PhysicalComponent, SoftwareSystem, SoftwareComponent, SoftwareModule]
except: [ManufacturingFixture, ManufacturingTooling, ConnectorPin]
display: table
columns: name, kind, layer, doc
sort: name
empty: "No design outputs defined."
```

### 3.2 Specification for Each Output

| Design output | Production specification | Acceptance check | Revision |
| --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ |

### 3.3 Characteristics to Control in Production

```memo-query
kind: SafetyRelatedCharacteristic
display: table
columns: name, doc
sort: name
empty: "No SafetyRelatedCharacteristic defined."
```

---

## 4. Process Validation

ISO 13485 §7.5.6 asks for validation where later inspection cannot, or does not, show that the result is right.

| Process | Can the result be fully checked? | Validation needed | Report |
| --- | --- | --- | --- |
| _e.g., sealing, sterilization, bonding, software installation_ | _TBD_ | _TBD_ | _TBD_ |

---

## 5. Risks of Production

| What can go wrong in production | Effect on the user or patient | Control | Linked risk |
| --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ |

---

## 6. Release to Production

```memo-query
kind: ReleaseRecord
except: [DocumentRevision, SOUPVersion]
display: table
columns: name, partNumber, revision, softwareVersion, releaseDate
sort: name
empty: "No ReleaseRecord defined."
```

| Question | Answer |
| --- | --- |
| **Did the first units meet every specification?** | _TBD_ |
| **Is there any open transfer action?** | _TBD_ |
| **Decision, by whom, and date** | _TBD_ |

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
