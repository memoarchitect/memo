---
id: vv-plan
title: Verification and Validation Plan
category: Verification & Validation
standard: 21 CFR Part 820
clauses: ["820.10(c)", "ISO 13485:2016 §7.3.6", "ISO 13485:2016 §7.3.7", "IEC 62304:2006+AMD1:2015 §5.7"]
required_for: ["FDA_510k", "FDA_PMA", "CE"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This plan sets out how **{{project.product}}** will be verified against its requirements and validated against user needs, and what counts as a pass.

### 1.1 What Belongs in This Document
- The levels of testing, and what each one covers.
- The methods, sample sizes and the statistical basis for them.
- The acceptance criteria, fixed before testing starts.
- The environment, tools, people and independence.
- How failures, deviations and repeat tests are handled.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Step-by-step procedures** → *Test Protocol* (`system/test-protocol`).
- **Results** → *V&V Report* (`21cfr820/vv-report`).
- **Usability test design** → *Usability Engineering Plan* (`iec-62366/ue-plan`).
- **Stages and dates of the whole project** → *Design and Development Plan* (`iso-13485/design-development-plan`).

> **Regulatory basis:** 21 CFR 820.10(c) applies ISO 13485 clause 7.3; this document covers clauses 7.3.6 and 7.3.7, which ask for documented verification and validation plans. The former 21 CFR 820.30 was removed on February 2, 2026.

---

## 2. Scope and Levels

| Level | What it covers | Basis | Done by |
| --- | --- | --- | --- |
| _Software unit and integration_ | _TBD_ | IEC 62304 §5.5, §5.6 | _TBD_ |
| _Software system_ | _TBD_ | IEC 62304 §5.7 | _TBD_ |
| _Hardware_ | _TBD_ | _Requirements, IEC 60601-1_ | _TBD_ |
| _System_ | _TBD_ | ISO 13485 §7.3.6 | _TBD_ |
| _Usability_ | _TBD_ | IEC 62366-1 §5.9 | _TBD_ |
| _Design validation_ | _TBD_ | ISO 13485 §7.3.7 | _TBD_ |

---

## 3. Verification Activities

### 3.1 Requirements to Verify

```memo-query
kind: Requirement
display: table
columns: name, requirementType, layer, doc, acceptanceCriteria
sort: name
empty: "No requirements defined."
```

### 3.2 Verification Test Cases

```memo-query
kind: VerificationCase
display: table
columns: name, kind, methodKind, testLevel, testEnvironment, layer, doc
sort: name
empty: "No verification test cases defined."
```

### 3.3 Requirements With a Planned Case

```memo-query
select: relationships
kind: verifiedBy
display: table
columns: source, source.kind, target, target.kind
sort: source
empty: "No requirement is linked to a verification case."
```

---

## 4. Validation Activities

```memo-query
kind: ValidationCase
display: table
columns: name, validationMethod, userParticipation, clinicalContext, acceptanceCriteria, layer, doc
sort: name
empty: "No validation activities defined."
```

State the units to be used, and why they represent production.

---

## 5. Acceptance Criteria and Sample Sizes

```memo-query
kind: VerificationCase
display: table
columns: name, acceptanceCriteria, sampleSize, sampleSizeRationale, worstCaseCondition
sort: name
empty: "No verification test cases defined."
```

> **Authoring guidance:** Take confidence and reliability from the risk of the requirement. For a pass/fail test with no failure allowed, 95 % confidence of 95 % reliability needs 59 samples; 95 % confidence of 90 % reliability needs 29.

| Overall criterion | Limit |
| --- | --- |
| **Requirements verified** | _All, or each exception justified_ |
| **Open anomalies at release** | _Each one evaluated for risk_ |

---

## 6. Test Environment

| Item | Version or identification | Calibrated or validated? | Used for |
| --- | --- | --- | --- |
| _Test equipment_ | _TBD_ | _TBD_ | _TBD_ |
| _Test software and simulators_ | _TBD_ | _TBD_ | _TBD_ |
| _Simulated or clinical surroundings_ | _TBD_ | _TBD_ | _TBD_ |

---

## 7. Failures, Deviations and Repeat Tests

| Event | What to do |
| --- | --- |
| **A test fails** | _Record it, find the cause, assess the risk. Never delete the result_ |
| **The protocol cannot be followed** | _Record the deviation and its effect; get approval_ |
| **The design changes after a test** | _Analyze which tests to repeat, and record why the others still hold_ |

---

## 8. Responsibilities

| Role | Name | Independent of the design? |
| --- | --- | --- |
| _Test lead_ | _TBD_ | _TBD_ |
| _Protocol approval_ | _TBD_ | _TBD_ |
| _Report approval_ | _TBD_ | _TBD_ |

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
