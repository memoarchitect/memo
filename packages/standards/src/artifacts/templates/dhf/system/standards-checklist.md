---
id: standards-checklist
title: Standards Conformance Checklist
category: Regulatory & Compliance
standard: ISO 13485:2016
clauses: ["4.2", "7.3.10"]
required_for: ["CE", "FDA_510k", "FDA_PMA", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This checklist lists every clause that the declared regulations of **{{project.product}}** require, and says whether the project claims it and has evidence for it.

### 1.1 What Belongs in This Document
- Coverage of each standard.
- Each required clause, also when nothing claims it.
- Clauses claimed outside the required standards.
- The open gaps, and who closes them.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Which element claims which clause** → *Standards Traceability Matrix* (`system/standards-traceability`).
- **EU safety and performance requirements** → *General Safety and Performance Requirements Checklist* (`eu-mdr/gspr-checklist`).
- **The state of the model** → *Model Health and Completeness Report* (`system/model-health-report`).

> **Regulatory basis:** ISO 13485 §4.2 and §7.3.10 ask for documents and design files that show conformity. The checklist is an aid for that work. It is not a declaration of conformity.

---

## 2. How to Read This Checklist

| Status | Meaning |
| --- | --- |
| ✅ Evidenced | Something claims the clause, and the claim reaches a verification, a risk control or an approved document. |
| 🟡 Claimed | Something claims the clause, but no evidence is linked yet. |
| ❌ Gap | Nothing in the project claims the clause. |

A gap is not an error in the model. It means that the project has not claimed that clause yet. The standards come from the jurisdictions of the regulated devices in the model. `memo validate --standards` prints the same numbers.

---

## 3. Coverage Summary

```memo-standards
display: summary
empty: "No standards are in scope. Declare a `RegulatedDevice` with a jurisdiction."
```

---

## 4. Clause-by-Clause Record

```memo-standards
display: checklist
status: all
empty: "No standards are in scope for the declared regimes."
```

---

## 5. Standards Not Required by the Declared Regimes

These clauses are claimed, but no declared regulation asks for them. They are not counted as gaps.

```memo-standards
display: checklist
scope: unrequired
status: claimed
empty: "No clauses are claimed outside the required standards."
```

---

## 6. Open Gaps

```memo-standards
display: checklist
status: gaps
empty: "No open gaps: every required clause is claimed."
```

### 6.1 Plan for the Gaps

| Clause | Applicable? If not, why | Action | Owner | Date |
| --- | --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ |

> **Authoring guidance:** The clause library covers selected clauses, not every clause of each standard. Check the standard itself before you state that the device conforms to it.

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
