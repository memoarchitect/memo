---
id: soup-test-report
title: SOUP Test Report
category: Verification & Validation
standard: IEC 62304:2006+AMD1:2015
clauses: ["5.6", "5.7"]
required_for: []
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose

This report gives the results of testing the Software of Unknown Provenance (SOUP) components used in **{{project.product}}**.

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

_[TODO: Record deviations from the protocol and state whether each SOUP component is accepted for use]_


---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}
