---
id: design-validation
title: Design Validation Records
category: Verification & Validation
standard: 21 CFR Part 820
clauses: ["820.10(c)", "ISO 13485:2016 §7.3.7"]
required_for: ["FDA_510k", "FDA_PMA"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

These records show that **{{project.product}}** meets user needs and its intended use. Validation asks: _did we build the right device?_

### 1.1 What Belongs in This Document
- The validation activities, under real or simulated use.
- Why the units tested represent the product that will be sold.
- Who took part, and how they represent the intended users.
- Which need each activity covers, and the results.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Tests against requirements** → *Design Verification Records* (`21cfr820/design-verification`).
- **Usability test details** → *Summative Evaluation* (`iec-62366/summative-eval`).
- **Clinical evidence as a whole** → *Clinical Evaluation Report* (`eu-mdr/cer`).

> **Regulatory basis:** 21 CFR 820.10(c) applies ISO 13485 clause 7.3; this document covers clause 7.3.7, design and development validation. The former 21 CFR 820.30 was removed on February 2, 2026.

---

## 2. Plan and Units Tested

| Item | Content |
| --- | --- |
| **Validation plan** | _Ref: V&V Plan, revision_ |
| **Deviations from the plan** | _TBD_ |
| **Units used** | _Lot, serial number, software version_ |
| **Why they represent production** | _First production units or batches, or the evidence that they are equivalent_ |
| **Sample size and reason** | _TBD_ |

---

## 3. Validation Activities

```memo-query
kind: ValidationCase
display: table
columns: name, validationMethod, userParticipation, clinicalContext, acceptanceCriteria, layer, doc
sort: name
empty: "No validation activities defined."
```

### 3.1 Results

```memo-query
kind: TestRun
display: table
columns: name, verdict, executedAt, softwareVersion, resultSummary
sort: name
empty: "No TestRun defined."
```

---

## 4. User Need Coverage

### 4.1 Needs and Requirements

```memo-query
kind: [Requirement, Need]
display: table
columns: name, kind, layer, doc
sort: name
empty: "No user needs defined."
```

### 4.2 What Has Been Validated

Each row is a validated element and the case that covers it.

```memo-query
select: relationships
kind: validates
display: table
columns: source, source.kind, target
sort: source
empty: "No Validates link defined."
```

| Need without a validation | Reason, or other evidence |
| --- | --- |
| _TBD_ | _TBD_ |

---

## 5. Conclusion

| Question | Answer |
| --- | --- |
| **Does the device meet each user need?** | _TBD_ |
| **Were the users, tasks and surroundings realistic?** | _TBD_ |
| **Were new hazards or use errors found?** | _TBD; send them to risk management_ |
| **Conditions and follow-up** | _TBD_ |

Finish validation before the product is released to the customer.

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
