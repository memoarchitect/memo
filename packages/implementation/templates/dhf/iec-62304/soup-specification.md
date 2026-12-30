---
id: soup-specification
title: SOUP Specification
category: Architecture & Design
standard: IEC 62304:2006+AMD1:2015
clauses: ["5.3.3", "5.3.4"]
required_for: []
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This document states what **{{project.product}}** needs from each software of unknown provenance (SOUP) component.

### 1.1 What Belongs in This Document
- The functions each component is used for.
- The functional and performance requirements it has to meet.
- The hardware and software it needs to run.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **The list of components** → *SOUP List (Software of Unknown Provenance)* (`iec-62304/soup`).
- **Tests that show the requirements are met** → *SOUP Test Protocol* (`iec-62304/soup-test-protocol`).
- **Published anomalies** → *SOUP Anomaly Evaluation* (`iec-62304/soup-anomaly-evaluation`).
- **How the component fits the software** → *Software Architecture Description* (`iec-62304/sad`).

> **Regulatory basis:** IEC 62304 §5.3.3 and §5.3.4, for software items of class B and C.

---

## 2. SOUP Components and Versions

```memo-query
kind: SOUPVersion
display: table
columns: name, revision, releaseDate, endOfSupport, status
sort: name
empty: "No SOUP version is recorded. Add a SOUPVersion that is #ReleaseOf the component."
```

---

## 3. Functions

The functions allocated to each SOUP component:

```memo-query
select: relationships
kind: allocatedTo
where: target.kind is SOUPSoftwareModule
display: table
columns: target, source, source.doc
sort: target
empty: "No function is allocated to a SOUP component."
```

---

## 4. Requirements

The functional and performance requirements each SOUP component has to meet:

```memo-query
select: relationships
kind: satisfiedBy
where: target.kind is SOUPSoftwareModule
display: table
columns: target, source, source.doc
sort: target
empty: "No requirement is satisfied by a SOUP component."
```

> **Authoring guidance:** State what the device needs, not all that the component offers. Include limits: data rates, memory, response time, and how the component reports an error.

---

## 5. Hardware and Software Needed

The hardware and software each SOUP component needs to run as intended.

| Component | Operating system | Processor and memory | Other software | Does the device provide it? |
| --- | --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ |

Execution environments and processors of the device:

```memo-query
kind: [RuntimeEnvironment, ProcessingNode]
display: table
columns: name, kind, osOrRtos, processorArchitecture, doc
sort: name
empty: "No execution environment or processor defined."
```

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
