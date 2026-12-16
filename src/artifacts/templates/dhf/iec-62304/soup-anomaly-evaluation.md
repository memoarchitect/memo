---
id: soup-anomaly-evaluation
title: SOUP Anomaly Evaluation
category: Risk Management
standard: IEC 62304:2006+AMD1:2015
clauses: ["7.1.3"]
required_for: []
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose

This record evaluates known anomalies published by suppliers of Software of Unknown Provenance (SOUP) components used in **{{project.product}}** per IEC 62304 §7.1.3, determining whether any published defect can contribute to a hazardous situation in this system.

---

## 2. SOUP Versions in Scope

The SOUP versions contained in this release and their anomaly review status:

```memo-query
kind: SOUPVersion
display: table
columns: name, revision, releaseDate, knownAnomalies, status
sort: name
empty: "No SOUP version is recorded. Add a SOUPVersion that is #ReleaseOf the component."
```

---

## 3. Published Supplier Defects

Supplier defects affecting the SOUP versions in scope:

```memo-query
select: relationships
kind: affectsRelease
where: target.kind is SOUPVersion
display: table
columns: target, source, source.doc
sort: target
empty: "No supplier defect is linked to a SOUP version."
```

---

## 4. Defect Evaluations

System-level evaluations of each published supplier defect:

```memo-query
where: kind is SOUPVersion
traverse: incoming affectsRelease then incoming dependency
display: table
columns: name, doc
sort: name
empty: "No defect evaluation is recorded yet."
```

---

## 5. SOUP Failure Modes

Failure modes of SOUP components and functions in this system:

```memo-query
where: kind is SOUPSoftwareModule
traverse: outgoing hasFailureMode
display: table
columns: name, failureModeKind, effect, doc
sort: name
empty: "No failure mode is linked to a SOUP component."
```

### 5.1 Mitigations

Requirements and controls mitigating SOUP failure modes:

```memo-query
where: kind is SOUPSoftwareModule
traverse: outgoing hasFailureMode then incoming mitigates
display: table
columns: name, doc
sort: name
empty: "No mitigation is linked to a SOUP failure mode."
```

---

## 6. Review Summary and Conclusion

_[TODO: Summarize the anomaly sources checked, review date, and conclusion on residual risk]_

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}
