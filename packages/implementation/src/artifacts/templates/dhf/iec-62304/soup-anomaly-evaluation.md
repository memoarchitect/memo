---
id: soup-anomaly-evaluation
title: SOUP Anomaly Evaluation
category: Risk & Safety
disciplines: ["disciplineSafetyRisk"]
standard: IEC 62304:2006+AMD1:2015
clauses: ["6.1", "7.1.3", "7.1.4"]
required_for: []
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This record evaluates the anomalies that suppliers have published for the software of unknown provenance (SOUP) in **{{project.product}}**. It decides whether any of them can lead to a hazardous situation.

### 1.1 What Belongs in This Document
- The versions evaluated, and the sources checked.
- Each published anomaly that can matter, and its evaluation.
- Failure modes of SOUP and their controls.
- The conclusion for the release.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **The list of components** → *SOUP List (Software of Unknown Provenance)* (`iec-62304/soup`).
- **Security vulnerabilities and their scores** → *Vulnerability Assessment and Penetration Testing Report* (`fda-cybersecurity/vuln-assessment`).
- **Anomalies of the device's own software** → *Software System Test Plan* (`iec-62304/system-test`).
- **Risk acceptance** → *Risk Management Report* (`iso-14971/rmr`).

> **Regulatory basis:** IEC 62304 §7.1.3, for software items of class B and C: look at the published anomaly list when a failure of the SOUP item could contribute to a hazardous situation.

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

| Component and version | Anomaly list, and its date | Anomalies published | Anomalies that can matter here | Conclusion | Reviewer, date |
| --- | --- | --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ |

> **Authoring guidance:** Evaluate the version in the release. If a supplier publishes no anomaly list, record that, and say what you used in its place. An anomaly in a function the device does not use still needs one line that says so.

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
