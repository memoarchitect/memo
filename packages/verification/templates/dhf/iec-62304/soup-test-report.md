---
id: soup-test-report
title: SOUP Test Report
category: Verification & Validation
standard: IEC 62304:2006+AMD1:2015
clauses: ["5.6.7", "5.7.5", "9.8"]
required_for: []
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This report gives the results of testing the software of unknown provenance (SOUP) components of **{{project.product}}**.

### 1.1 What Belongs in This Document
- The versions tested, and the results.
- Deviations from the protocol.
- The decision to accept each component.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Test cases** → *SOUP Test Protocol* (`iec-62304/soup-test-protocol`).
- **Published anomalies** → *SOUP Anomaly Evaluation* (`iec-62304/soup-anomaly-evaluation`).

> **Regulatory basis:** IEC 62304 §5.6.7, §5.7.5 and §9.8 say what a test record holds.

---

## 2. Versions

```memo-query
kind: SOUPVersion
display: table
columns: name, revision, releaseDate, endOfSupport, status
sort: name
empty: "No SOUP version is recorded. Add a SOUPVersion that is #ReleaseOf the component."
```

---

## 3. Results

The test runs of the verification cases in the SOUP test protocol. A run states the version it tested in `softwareVersion`: a run of another version than the one listed in section 2 is not evidence for this release.

```memo-query
where: kind is SOUPSoftwareModule
traverse: incoming satisfiedBy then outgoing verifiedBy then outgoing producesEvidence
display: table
columns: name, softwareVersion, verdict, executedAt
sort: name
empty: "No test run is recorded for a SOUP component."
```

---

## 4. Deviations and Conclusion

### 4.1 Failed Runs

Failed runs of the whole model. Keep the ones that concern SOUP:

```memo-query
kind: TestRun
where: verdict == "fail"
display: table
columns: name, softwareVersion, executedAt, resultSummary
sort: name
empty: "No failed test run is recorded in the model."
```

### 4.2 Deviations

| Deviation from the protocol | Effect on the result | Decision |
| --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ |

### 4.3 Decision

| Component and version | Accepted for use? | Conditions | By, date |
| --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ |

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
