---
id: soup-test-protocol
title: SOUP Test Protocol
category: Verification & Validation
standard: IEC 62304:2006+AMD1:2015
clauses: ["5.6", "5.7"]
required_for: []
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose

This protocol lists the tests that show each Software of Unknown Provenance (SOUP) component meets the requirements **{{project.product}}** places on it.

---

## 2. Versions Under Test

```memo-query
kind: SOUPVersion
display: table
columns: name, revision, releaseDate, endOfSupport, status
sort: name
empty: "No SOUP version is recorded. Add a SOUPVersion that is #ReleaseOf the component."
```

---

## 3. Requirements Under Test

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

## 4. Test Cases

The verification cases of those requirements:

```memo-query
where: kind is SOUPSoftwareModule
traverse: incoming satisfiedBy then outgoing verifiedBy
display: table
columns: name, methodKind, testEnvironment, acceptanceCriteria, doc
sort: name
empty: "No verification case verifies a requirement of a SOUP component."
```

---

## 5. Test Environment

_[TODO: Describe the hardware, operating system and tools the tests run on]_


---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}
