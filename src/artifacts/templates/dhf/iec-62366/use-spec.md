---
id: use-spec
title: Intended Use and Indications for Use Specification
category: Needs & Requirements
standard: IEC 62366-1:2015+AMD1:2020
clauses: ["5.1"]
required_for: ["CE", "FDA_510k", "FDA_PMA", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This document states what **{{project.product}}** is for, who uses it, on whom, and where. IEC 62366-1 calls it the use specification.

### 1.1 What Belongs in This Document
- Intended use and indications for use.
- Patients, users and use environments.
- How the device works, in principle.
- Limits on its use.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **What users need** → *User Needs Document* (`21cfr820/user-needs`).
- **Tasks in detail** → *Task Analysis* (`iec-62366/task-analysis`).
- **Text for the user** → *Instructions for Use* (`labeling/ifu`).
- **Clinical evidence** → *Clinical Evaluation Plan* (`eu-mdr/cep`).

> **Regulatory basis:** IEC 62366-1 §5.1. FDA's guidance *Content of Human Factors Information in Medical Device Marketing Submissions* (May 2026), section V, describes users, uses, use environments and training in section 2 of its report.

---

## 2. Intended Use

```memo-query
kind: IntendedUse
display: table
columns: name, indication, contraindication, patientPopulation, clinicalBenefit, regulatoryClassification
sort: name
empty: "No IntendedUse defined."
```

| Topic | Answer |
| --- | --- |
| **Intended use: what the device does** | _TBD_ |
| **Indications for use: the condition and the patients** | _TBD_ |
| **Part of the body or tissue it touches or acts on** | _TBD_ |
| **Operating principle** | _TBD_ |

> **Authoring guidance:** Use the same words in this document, the labeling and the submission. FDA separates the intended use (the general purpose) from the indications for use (the disease or condition, and the patients).

---

## 3. Intended User Profile

```memo-query
kind: User
display: table
columns: name, userPopulation, clinicalRole, intendedQualification, intendedTraining, impairmentConsiderations, layCaregiver
sort: name
empty: "No User defined."
```

| User group | Knowledge and experience | Training before use | Abilities and limits: sight, hearing, strength, language | Tasks |
| --- | --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ |

> **Authoring guidance:** Make a separate group when people differ in ability or in what they do with the device. Include patients, lay carers, and the people who install, clean and repair it.

---

## 4. Use Environment

```memo-query
kind: UseEnvironment
display: table
columns: name, lighting, noise, vibration, temperatureRange, mobility, infectionControlConstraints
sort: name
empty: "No UseEnvironment defined."
```

| Environment | What can affect use: light, noise, space, movement, gloves | Other equipment and people nearby |
| --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ |

---

## 5. Use Cases

```memo-query
kind: [ClinicalUseCase, OperationalUseCase]
display: table
columns: name, layer, doc
sort: name
empty: "No UseCase elements defined."
```

---

## 6. Known Use-Related Constraints

| Topic | Answer |
| --- | --- |
| **Contraindications** | _TBD_ |
| **Patients or users the device is not for** | _TBD_ |
| **Conditions in which it must not be used** | _TBD_ |

Foreseeable misuse:

```memo-query
kind: ReasonablyForeseeableMisuse
display: table
columns: name, misuseContext, foreseeableBasis, affectedUseContext, doc
sort: name
empty: "No ReasonablyForeseeableMisuse defined."
```

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
