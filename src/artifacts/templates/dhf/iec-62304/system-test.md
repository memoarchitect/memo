---
id: system-test
title: Software System Test Plan
category: Verification & Validation
standard: IEC 62304:2006+AMD1:2015
clauses: ["5.7", "5.7.1", "5.7.2", "5.7.3", "5.7.4", "5.7.5", "5.8.2", "5.8.3", "9.8"]
required_for: ["CE", "FDA_510k", "FDA_PMA", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This plan says how the complete software of **{{project.product}}** is tested against its requirements, and records what remains open at release.

### 1.1 What Belongs in This Document
- A test for each software requirement.
- The test environment and the version under test.
- What is tested again after a change.
- The unresolved anomalies of the release, with their evaluation.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Tests of combined items** → *Software Integration Test Plan* (`iec-62304/integration-test`).
- **Tests of the complete device** → *Verification and Validation Plan* (`21cfr820/vv-plan`).
- **Validation with users** → *Design Validation Records* (`21cfr820/design-validation`).
- **Anomalies published by SOUP suppliers** → *SOUP Anomaly Evaluation* (`iec-62304/soup-anomaly-evaluation`).
- **Security weaknesses and their assessment** → *Vulnerability Assessment and Penetration Testing Report* (`fda-cybersecurity/vuln-assessment`).

> **Regulatory basis:** IEC 62304 §5.7 and §5.8. FDA's guidance on device software functions (2023), sections VI.H and VI.J, recommends the system test protocol and report, a regression analysis, and the list of unresolved anomalies at both documentation levels.

---

## 2. Requirements Under Test

### 2.1 Software Requirements

```memo-query
kind: Requirement
where: requirementType == "RequirementTypeKind::software"
display: table
columns: name, safetyClass, acceptanceCriteria, doc
sort: name
empty: "No software requirements defined."
```

### 2.2 All Requirements

```memo-query
kind: Requirement
display: table
columns: name, requirementType, layer, doc
sort: name
empty: "No requirements defined."
```

---

## 3. System Test Cases

```memo-query
kind: VerificationCase
where: testLevel == "TestLevelKind::system"
display: table
columns: name, methodKind, testEnvironment, acceptanceCriteria, doc
sort: name
empty: "No verification case has test level system."
```

### 3.1 All Verification and Validation Cases

```memo-query
kind: [VerificationCase, ValidationCase]
display: table
columns: name, kind, testLevel, layer, doc
sort: name
empty: "No test cases defined."
```

### 3.2 Requirement to Test

```memo-query
select: relationships
kind: verifiedBy
where: source.requirementType == "RequirementTypeKind::software"
display: table
columns: source, target, target.kind
sort: source
empty: "No software requirement is linked to a verification case."
```

> **Authoring guidance:** Derive the expected result from the requirement, not from what the software does. Test limits and wrong inputs as well as normal use.

---

## 4. Test Environment

| Item | Version or serial number | Differs from the released device? |
| --- | --- | --- |
| Software under test | _TBD_ | _TBD_ |
| Hardware | _TBD_ | _TBD_ |
| Simulators and test tools | _TBD_ | _TBD_ |
| Test data | _TBD_ | _TBD_ |

---

## 5. Changes and Regression

| Change | Requirements, design and code it affects | Tests repeated | Reason for this choice | Result |
| --- | --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ |

> **Authoring guidance:** Record this analysis also when you decide that no test is repeated. For a change made because a test failed, show that the change works.

---

## 6. Results

```memo-query
kind: TestRun
display: table
columns: name, verdict, softwareVersion, executedAt, resultSummary
sort: name
empty: "No TestRun defined."
```

### 6.1 Failed Runs

```memo-query
kind: TestRun
where: verdict == "fail"
display: table
columns: name, softwareVersion, executedAt, resultSummary
sort: name
empty: "No failed test run is recorded in the model."
```

---

## 7. Unresolved Anomalies

Anomalies that stay in the release:

| Anomaly | How it was found, and root cause | Effect on safety and effectiveness, including on use | Security effect | Outcome | Reason it is not fixed | What users are told |
| --- | --- | --- | --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ |

> **Authoring guidance:** Judge each anomaly by what it can do in the intended use, not by how often it was seen. Check whether it is also a security weakness. A classification such as ANSI/AAMI SW91 makes anomalies easier to compare.

---

## 8. Evaluation

| Check | Result |
| --- | --- |
| Each software requirement has a test, and it was run | _TBD_ |
| The results meet the acceptance criteria | _TBD_ |
| The version tested is the version released, or the differences are assessed | _TBD_ |
| Each failed test led to a problem report | _TBD_ |

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
