---
id: design-verification
title: Design Verification Records
category: Verification & Validation
standard: 21 CFR Part 820
clauses: ["820.10(c)", "ISO 13485:2016 §7.3.6"]
required_for: ["FDA_510k", "FDA_PMA"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

These records show that the design outputs of **{{project.product}}** meet the design inputs. Verification asks: _did we build the device as specified?_

### 1.1 What Belongs in This Document
- The verification cases, with method and acceptance criteria.
- The reason for each sample size, where statistics are used.
- The results, with the version tested.
- Which requirement each case verifies, and which have none.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Strategy, environment and schedule** → *V&V Plan* (`21cfr820/vv-plan`).
- **Test steps** → *Test Protocol* (`system/test-protocol`).
- **Whether the device meets user needs** → *Design Validation Records* (`21cfr820/design-validation`).

> **Regulatory basis:** 21 CFR 820.10(c) applies ISO 13485 clause 7.3; this document covers clause 7.3.6, design and development verification. The former 21 CFR 820.30 was removed on February 2, 2026.

---

## 2. Verification Cases

```memo-query
kind: VerificationCase
display: table
columns: name, methodKind, testLevel, acceptanceCriteria, layer, doc
sort: name
empty: "No verification activities defined."
```

### 2.1 Sample Sizes

```memo-query
kind: VerificationCase
display: table
columns: name, sampleSize, sampleSizeRationale, worstCaseCondition
sort: name
empty: "No test cases defined."
```

---

## 3. Test Results

```memo-query
kind: TestRun
display: table
columns: name, verdict, executedAt, softwareVersion, resultSummary
sort: name
empty: "No TestRun defined."
```

A result counts only for the version it was run on. For a failed run, record the cause, the correction and the repeat run.

| Failed run | Cause | Correction | Repeat run |
| --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ |

---

## 4. Design Input Coverage

Each row is a requirement and a case that verifies it. A requirement that is missing here has no verification.

```memo-query
select: relationships
kind: verifiedBy
display: table
columns: source, source.kind, target, target.kind
sort: source
empty: "No requirement is linked to a verification case."
```

| Requirement without a case | Reason, or other evidence |
| --- | --- |
| _TBD_ | _Inspection, analysis, or validated instead_ |

---

## 5. Connected Devices and Interfaces

If the device must connect to other devices, verify it while connected.

| Interface | Other device and version | Case | Result |
| --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ |

---

## 6. Conclusion

_State whether every design output meets its inputs, with each exception and why it is acceptable._

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
