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

## 1. Purpose

This document states what **{{project.product}}** needs from each Software of Unknown Provenance (SOUP) component: the functions it is used for, and the requirements it has to meet.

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

---

## 5. Hardware and Software Needed

The hardware and software each SOUP component needs to run as intended.

_[TODO: State the operating system, processor, memory and other software each SOUP component needs]_


---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}
