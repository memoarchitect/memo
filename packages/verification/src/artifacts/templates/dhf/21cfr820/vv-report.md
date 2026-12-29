---
id: vv-report
title: Verification and Validation Report
category: Verification & Validation
standard: 21 CFR Part 820
clauses: ["820.10(c)", "ISO 13485:2016 §7.3.6", "ISO 13485:2016 §7.3.7"]
required_for: ["FDA_510k", "FDA_PMA", "CE"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This report sums up the verification and validation of **{{project.product}}**, and states whether the device meets its requirements and its intended use.

State the conclusion first: _pass, pass with conditions, or fail_.

### 1.1 What Belongs in This Document
- What was tested, in which version, against which plan.
- Results, failures, deviations and repeat tests.
- Which requirements and needs are covered, and which are not.
- Open anomalies, with the reason each is acceptable.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Methods and acceptance criteria** → *V&V Plan* (`21cfr820/vv-plan`).
- **Raw data** → the individual test records, named here.
- **Bench test detail** → *Bench Test Report* (`system/bench-test-report`).

> **Regulatory basis:** 21 CFR 820.10(c) applies ISO 13485 clause 7.3; this document covers clauses 7.3.6 and 7.3.7, which ask for records of results and conclusions. The former 21 CFR 820.30 was removed on February 2, 2026.

---

## 2. Summary

```memo-query
kind: VerificationCase
display: count
label: Total test cases
```

```memo-query
kind: [VerificationCase, ValidationCase]
display: count
label: V&V activities
```

```memo-query
kind: TestRun
display: count
label: Test runs
```

### 2.1 Configuration Tested

```memo-query
kind: ReleaseRecord
except: [DocumentRevision, SOUPVersion]
display: table
columns: name, partNumber, revision, softwareVersion, releaseDate
sort: name
empty: "No ReleaseRecord defined."
```

---

## 3. Verification Results

### 3.1 Verification Cases

```memo-query
kind: VerificationCase
display: table
columns: name, kind, methodKind, acceptanceCriteria, layer, doc
sort: name
empty: "No verification activities defined."
```

### 3.2 Test Runs

```memo-query
kind: TestRun
display: table
columns: name, verdict, executedAt, softwareVersion, resultSummary
sort: name
empty: "No TestRun defined."
```

Runs that failed:

```memo-query
kind: TestRun
where: verdict == "fail"
display: table
columns: name, softwareVersion, executedAt, resultSummary, doc
sort: name
empty: "No failed test run recorded."
```

### 3.3 Coverage of Requirements

```memo-query
select: relationships
kind: verifiedBy
display: table
columns: source, source.kind, target, target.kind
sort: source
empty: "No requirement is linked to a verification case."
```

---

## 4. Validation Results

```memo-query
kind: ValidationCase
display: table
columns: name, validationMethod, userParticipation, clinicalContext, acceptanceCriteria, layer, doc
sort: name
empty: "No validation activities defined."
```

### 4.1 What Has Been Validated

```memo-query
select: relationships
kind: validates
display: table
columns: source, source.kind, target
sort: source
empty: "No Validates link defined."
```

---

## 5. Anomalies and Deviations

### 5.1 Open Anomalies

| Anomaly | Effect on safety and performance | Why it is acceptable | Approved by |
| --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ |

### 5.2 Deviations From the Plan

| Deviation | Reason | Effect on the conclusion |
| --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ |

---

## 6. V&V Conclusion

| Question | Answer |
| --- | --- |
| **Are all requirements verified?** | _TBD_ |
| **Are the user needs and the intended use validated?** | _TBD_ |
| **Are the risk controls verified, in place and effective?** | _TBD_ |
| **Was every result obtained on the version to be released, or justified?** | _TBD_ |
| **Conditions and follow-up** | _TBD_ |

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
