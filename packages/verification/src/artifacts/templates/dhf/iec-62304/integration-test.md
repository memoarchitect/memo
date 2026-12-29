---
id: integration-test
title: Software Integration Test Plan
category: Verification & Validation
standard: IEC 62304:2006+AMD1:2015
clauses: ["5.1.5", "5.6", "5.6.1", "5.6.2", "5.6.3", "5.6.4", "5.6.5", "5.6.6", "5.6.7", "5.6.8"]
required_for: ["CE", "FDA_510k", "FDA_PMA", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This plan says how the software items of **{{project.product}}** are combined, and how the combination is tested.

### 1.1 What Belongs in This Document
- The order in which items are combined.
- The integration tests and their acceptance criteria.
- What is tested again when an item changes.
- The record of each run, and the problems found.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Tests of single units** → *Software Component and Sub-system Design Specification* (`iec-62304/detailed-design`).
- **Tests of the complete software against its requirements** → *Software System Test Plan* (`iec-62304/system-test`).
- **Interfaces between items** → *Software Architecture Description* (`iec-62304/sad`).
- **Tests of SOUP** → *SOUP Test Protocol* (`iec-62304/soup-test-protocol`).

> **Regulatory basis:** IEC 62304 §5.6. FDA's guidance on device software functions (2023), section VI.H, recommends a summary of integration testing at the Basic documentation level, and the integration test protocols and reports at the Enhanced level.

---

## 2. Software Items Under Test

```memo-query
kind: [SoftwareSystem, SoftwareComponent, SoftwareModule]
display: table
columns: name, kind, safetyClass, layer, doc
sort: name
empty: "No software items defined."
```

```memo-query
kind: SoftwareSubsystem
display: table
columns: name, safetyClass, complexity, doc
sort: name
empty: "No SoftwareSubsystem defined."
```

### 2.1 Interfaces Between Items

```memo-query
kind: [SoftwarePort, SoftwareDataPort, SoftwareEventPort, SoftwareEventDataPort, ComponentExchange]
display: grouped
group_by: component
columns: name, kind, layer, doc
sort: kind
empty: "No software ports or component exchanges defined."
```

---

## 3. Integration Test Cases

```memo-query
kind: VerificationCase
where: testLevel == "TestLevelKind::integration"
display: table
columns: name, methodKind, testEnvironment, acceptanceCriteria, doc
sort: name
empty: "No verification case has test level integration."
```

### 3.1 All Verification Cases of the Verification Layer

```memo-query
kind: VerificationCase
where: layer == "verification_validation"
display: table
columns: name, testLevel, layer, doc
sort: name
empty: "No verification case is in the verification and validation layer."
```

### 3.2 What the Tests Must Cover

| Subject | Test cases, or why none |
| --- | --- |
| Required functions that need more than one item | _TBD_ |
| Risk controls in software | _TBD_ |
| Timing and use of shared resources | _TBD_ |
| Internal and external interfaces | _TBD_ |
| Wrong, missing and late inputs | _TBD_ |
| Foreseeable misuse | _TBD_ |

---

## 4. Integration Sequence

| Step | Items combined | Stubs or simulators | Test cases | Reason for this order |
| --- | --- | --- | --- | --- |
| 1 | _TBD_ | _TBD_ | _TBD_ | _TBD_ |

> **Authoring guidance:** Combine items in small steps, so that a failure points to the last item added. Test risk controls and their interfaces early.

---

## 5. Pass/Fail Criteria

State the expected result of each test before the run. A test passes when the observed result agrees with it.

| Topic | Answer |
| --- | --- |
| **How expected results are compared with observed results** | _TBD_ |
| **What stops integration** | _TBD_ |
| **Who may accept a failed test, and on what grounds** | _TBD_ |

---

## 6. Tests After a Change

| Topic | Answer |
| --- | --- |
| **How the tests to repeat are chosen** | _TBD_ |
| **Tests that always run** | _TBD_ |

---

## 7. Results

```memo-query
kind: TestRun
display: table
columns: name, verdict, softwareVersion, executedAt, resultSummary
sort: name
empty: "No TestRun defined."
```

### 7.1 Failed Runs

```memo-query
kind: TestRun
where: verdict == "fail"
display: table
columns: name, softwareVersion, executedAt, resultSummary
sort: name
empty: "No failed test run is recorded in the model."
```

> **Authoring guidance:** A record holds the result, the problems found, the versions tested, the test configuration, the date and the tester, so that someone else can repeat the test. Each problem goes into the problem resolution process.

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
