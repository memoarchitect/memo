---
id: standards-traceability
title: Standards Traceability Matrix
category: Regulatory & Compliance
standard: ISO 13485:2016
clauses: ["7.3.2", "7.3.10", "IEC 62304:2006+AMD1:2015 §5.1", "IEC 60601-1:2005+AMD1:2012+AMD2:2020 §4.2", "ISO 14971:2019 §4.5"]
required_for: ["CE", "FDA_510k", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This matrix shows which elements of **{{project.product}}** claim which clauses of the standards.

### 1.1 What Belongs in This Document
- One table for each standard, with the clause and the element that claims it.
- The controlled documents that answer a clause.
- The standards and clauses available to claim.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Clauses that nothing claims** → *Standards Conformance Checklist* (`system/standards-checklist`).
- **Links between needs, requirements and tests** → *Software Traceability Matrix* (`iec-62304/sw-traceability`).

> **Regulatory basis:** ISO 13485 §7.3.2 asks the design plan to give the method for traceability, and §7.3.10 asks for a design file.

---

## 2. IEC 62304 Software Life Cycle

```memo-query
select: relationships
kind: conformsTo
where: target.package == "memo_artifacts_standards_iec_62304"
display: table
columns: target.clauseNumber, target.title, source, source.kind
sort: target.clauseNumber
empty: "No IEC 62304 compliance traces defined."
```

### 2.1 Documents

```memo-query
select: relationships
kind: tracesToDocument
where: source.package == "memo_artifacts_standards_iec_62304"
display: table
columns: source.clauseNumber, source.title, target, sectionReference
sort: source.clauseNumber
empty: "No IEC 62304 document traces defined."
```

---

## 3. IEC 60601-1 Safety of Medical Electrical Equipment

```memo-query
select: relationships
kind: conformsTo
where: target.package == "memo_artifacts_standards_iec_60601_1"
display: table
columns: target.clauseNumber, target.title, source, source.kind
sort: target.clauseNumber
empty: "No IEC 60601-1 compliance traces defined."
```

### 3.1 Documents

```memo-query
select: relationships
kind: tracesToDocument
where: source.package == "memo_artifacts_standards_iec_60601_1"
display: table
columns: source.clauseNumber, source.title, target, sectionReference
sort: source.clauseNumber
empty: "No IEC 60601-1 document traces defined."
```

### 3.2 IEC 60601-1-2 Electromagnetic Disturbances

```memo-query
select: relationships
kind: conformsTo
where: target.package == "memo_artifacts_standards_iec_60601_1_2"
display: table
columns: target.clauseNumber, target.title, source, source.kind
sort: target.clauseNumber
empty: "No IEC 60601-1-2 compliance traces defined."
```

---

## 4. ISO 14971 Risk Management

```memo-query
select: relationships
kind: conformsTo
where: target.package == "memo_artifacts_standards_iso_14971"
display: table
columns: target.clauseNumber, target.title, source, source.kind
sort: target.clauseNumber
empty: "No ISO 14971 compliance traces defined."
```

---

## 5. IEC 62366-1 Usability Engineering

```memo-query
select: relationships
kind: conformsTo
where: target.package == "memo_artifacts_standards_iec_62366_1"
display: table
columns: target.clauseNumber, target.title, source, source.kind
sort: target.clauseNumber
empty: "No IEC 62366-1 compliance traces defined."
```

---

## 6. ISO 13485 Quality Management

```memo-query
select: relationships
kind: conformsTo
where: target.package == "memo_artifacts_standards_iso_13485"
display: table
columns: target.clauseNumber, target.title, source, source.kind
sort: target.clauseNumber
empty: "No ISO 13485 compliance traces defined."
```

---

## 7. Cybersecurity

### 7.1 IEC 81001-5-1

```memo-query
select: relationships
kind: conformsTo
where: target.package == "memo_artifacts_standards_iec_81001_5_1"
display: table
columns: target.clauseNumber, target.title, source, source.kind
sort: target.clauseNumber
empty: "No IEC 81001-5-1 compliance traces defined."
```

### 7.2 FDA Cybersecurity Guidance

```memo-query
select: relationships
kind: conformsTo
where: target.package == "memo_artifacts_standards_fda_cybersecurity_2023"
display: table
columns: target.clauseNumber, target.title, source, source.kind
sort: target.clauseNumber
empty: "No FDA cybersecurity guidance compliance traces defined."
```

---

## 8. Standards and Clauses in Scope

```memo-query
kind: RegulatoryStandard
display: table
columns: name, designation, edition, issuer
sort: designation
empty: "No standards declared. Add RegulatoryStandard instances for the standards this project claims."
```

```memo-query
kind: StandardClause
display: table
columns: clauseNumber, title, normativeStrength, doc
sort: clauseNumber
empty: "No standard clauses declared. Add StandardClause instances for the clauses this project claims."
```

> **Authoring guidance:** Claim a clause on the element that answers it, not on the whole system. A claim says where to look. It does not prove conformity.

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
