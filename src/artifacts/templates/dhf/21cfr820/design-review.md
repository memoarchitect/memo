---
id: design-review
title: Design Review Record
category: Project Management & Planning
standard: 21 CFR Part 820
clauses: ["820.10(c)", "ISO 13485:2016 §7.3.5"]
required_for: ["FDA_510k", "FDA_PMA"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This record holds the formal design reviews of **{{project.product}}**: what was reviewed, by whom, what was found, and whether the project may go on.

### 1.1 What Belongs in This Document
- The design under review, with its version.
- The people present, their functions, and the specialist or independent reviewer.
- Whether the results so far can meet the requirements.
- Problems found, actions and their owners.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **When reviews take place** → *Design and Development Plan* (`iso-13485/design-development-plan`).
- **Test evidence** → *V&V Report* (`21cfr820/vv-report`).
- **Changes that follow from a review** → *Design Change Record* (`21cfr820/change-record`).

> **Regulatory basis:** 21 CFR 820.10(c) applies ISO 13485 clause 7.3; this document covers clause 7.3.5, design and development review. The former 21 CFR 820.30 was removed on February 2, 2026.

---

## 2. Design Review Log

| Review | Date | Stage | Design and version reviewed | Attendees and functions | Outcome | Actions |
| --- | --- | --- | --- | --- | --- | --- |
| DR-001 | | Preliminary Design | | | | |
| DR-002 | | Critical Design | | | | |
| DR-003 | | Final Design | | | | |

---

## 3. Gate Criteria

```memo-query
kind: QualityGate
display: table
columns: name, gateStage, passCriteria, doc
sort: name
empty: "No QualityGate defined."
```

### 3.1 Questions for Every Review

| Question | Answer and evidence |
| --- | --- |
| **Can the design meet its requirements?** | _TBD_ |
| **Which requirements have no design or no test yet?** | _TBD_ |
| **Are the risk controls in the design, and do they add new risks?** | _TBD_ |
| **Are open problems acceptable at this stage?** | _TBD_ |
| **Was the independent reviewer free of direct responsibility for this stage?** | _TBD_ |

---

## 4. Open Action Items

| Action | From review | Owner | Due | Closed, with evidence |
| --- | --- | --- | --- | --- |
| _TBD_ | _DR-001_ | _TBD_ | _TBD_ | _TBD_ |

---

## 5. Design Status at Review

The counts come from the model when this document is generated. Generate it from the version that was reviewed.

```memo-query
kind: [PhysicalAssembly, PhysicalComponent, Requirement, SoftwareSystem, SoftwareComponent, SoftwareModule]
except: [ManufacturingFixture, ManufacturingTooling, ConnectorPin]
display: count
label: Total design elements at last review
```

```memo-query
kind: Requirement
display: count
label: Requirements
```

```memo-query
kind: RiskControlMeasure
except: CyberMitigation
display: count
label: Risk controls
```

```memo-query
kind: VerificationCase
display: count
label: Verification cases
```

---

## 6. Decision

| Decision | Reason | Decided by | Date |
| --- | --- | --- | --- |
| _Go on, go on with actions, or repeat the stage_ | _TBD_ | _TBD_ | _TBD_ |

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
