---
id: soup-test-protocol
title: SOUP Test Protocol
category: Verification & Validation
standard: IEC 62304:2006+AMD1:2015
clauses: ["5.6", "5.7", "9.8"]
required_for: []
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This protocol lists the tests that show that each software of unknown provenance (SOUP) component meets the requirements **{{project.product}}** places on it.

### 1.1 What Belongs in This Document
- The versions under test.
- The requirements on each component, and their test cases.
- The test environment.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **The requirements on SOUP** → *SOUP Specification* (`iec-62304/soup-specification`).
- **Results** → *SOUP Test Report* (`iec-62304/soup-test-report`).
- **Tests of the device's own software** → *Software System Test Plan* (`iec-62304/system-test`).

> **Regulatory basis:** IEC 62304 §5.6 and §5.7. The standard has no separate SOUP test: SOUP is tested as part of the software it is in.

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

| Item | Version | Same as in the device? |
| --- | --- | --- |
| Hardware | _TBD_ | _TBD_ |
| Operating system | _TBD_ | _TBD_ |
| Compiler and build settings | _TBD_ | _TBD_ |
| Test tools | _TBD_ | _TBD_ |

> **Authoring guidance:** A supplier's own test results can support this protocol. They do not replace a test of the functions the device uses, on the platform of the device.

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
