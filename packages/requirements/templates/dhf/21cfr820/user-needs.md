---
id: user-needs
title: User Needs Document
category: Needs & Requirements
standard: 21 CFR Part 820
clauses: ["820.10(c)", "ISO 13485:2016 §7.2.1", "ISO 13485:2016 §7.3.3", "IEC 62366-1:2015+AMD1:2020 §5.1"]
required_for: ["FDA_510k", "FDA_PMA"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This document records what users, patients and other stakeholders need from **{{project.product}}**. The needs are the starting point for the requirements, and design validation checks the finished device against them.

### 1.1 What Belongs in This Document
- Who uses the device, on whom, and where.
- Each need, in the user's own terms, with whose need it is.
- The use cases the needs come from.
- Needs that come from customers and from regulation.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Measurable requirements** → *System Requirements Specification* (`system/syrs`).
- **The complete set of design inputs and its review** → *Design Input Plan* (`21cfr820/design-input`).
- **User profiles and use environments in detail** → *Use Specification* (`iec-62366/use-spec`).
- **Proof that the needs are met** → *Design Validation Records* (`21cfr820/design-validation`).

> **Regulatory basis:** 21 CFR 820.10(c) applies ISO 13485 clause 7.3; this document covers customer requirements (clause 7.2.1) and design inputs (clause 7.3.3). The former 21 CFR 820.30 was removed on February 2, 2026.

---

## 2. Intended Use and Users

```memo-query
kind: IntendedUse
display: table
columns: name, indication, contraindication, patientPopulation, clinicalBenefit, regulatoryClassification
sort: name
empty: "No IntendedUse defined."
```

### 2.1 Intended Users

Include everyone who handles the device: operators, patients, carers, cleaning and service staff.

```memo-query
kind: User
display: table
columns: name, userPopulation, intendedQualification, intendedTraining, doc
sort: name
empty: "No User defined."
```

---

## 3. User Needs

```memo-query
kind: [Requirement, Need]
display: table
columns: name, kind, layer, doc
sort: name
empty: "No user need elements defined. Add Need or Requirement elements."
```

> **Authoring guidance:** Write a need as a goal, not a solution: "The nurse needs to see from the doorway that the infusion runs", not "The display shall have a green lamp". Give each need a source, such as an interview, an observation, or a complaint about an earlier device.

### 3.1 What Each Need Leads To

Each need should lead to at least one requirement.

```memo-query
select: relationships
kind: derivesFrom
display: table
columns: source, source.kind, target, target.kind
sort: source
empty: "No DerivesFrom link defined."
```

---

## 4. Use Cases

```memo-query
kind: [ClinicalUseCase, OperationalUseCase]
display: table
columns: name, layer, doc
sort: name
empty: "No use cases defined."
```

---

## 5. Customer Requirements

Include needs for delivery, installation, training and service, and needs the customer did not state but the intended use demands.

| Requirement | Customer or source | Date | Need or requirement it leads to |
| --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ |

---

## 6. Regulatory Requirements

```memo-standards
display: summary
empty: "No standards are in scope. Declare a `RegulatedDevice` with a jurisdiction."
```

| Standard or regulation | Why it applies | Notes |
| --- | --- | --- |
| 21 CFR Part 820 | _US quality management system regulation_ | _TBD_ |
| ISO 14971 | _Risk management_ | _TBD_ |
| IEC 62304 | _Software life cycle, if the device contains or is software_ | _TBD_ |

---

## 7. Confirmation of the Needs

| Method | Who took part | Result | Date |
| --- | --- | --- | --- |
| _Interviews, observation, review with users_ | _TBD_ | _TBD_ | _TBD_ |

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
