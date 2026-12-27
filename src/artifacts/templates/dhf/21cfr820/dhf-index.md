---
id: dhf-index
title: Design History File Index
category: Regulatory & Compliance
standard: 21 CFR Part 820
clauses: ["820.10(c)", "ISO 13485:2016 §7.3.10", "ISO 13485:2016 §4.2.3"]
required_for: ["FDA_510k", "FDA_PMA", "CE", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This index lists the design and development records of **{{project.product}}**, so that a reader can find each one and see its status.

### 1.1 What Belongs in This Document
- Every design record, with its number, revision and status.
- Where records held outside this project are kept.
- A summary of the model the records were generated from.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **The content of the records** → each document listed.
- **Status against each clause of a standard** → *Standards Conformance Checklist* (`system/standards-checklist`).
- **Records of each unit or batch made** → the production records of the quality system.

> **Regulatory basis:** The current 21 CFR Part 820 no longer uses the term *design history file*. It applies ISO 13485 clause 7.3.10, which asks for a design and development file for each device type or family. This index serves that file. The medical device file (clause 4.2.3) is a separate set and may refer to the same documents.

---

## 2. Device Summary

| Field | Value |
| --- | --- |
| Device Name | {{project.product}} |
| Company | {{project.company}} |
| Device Type | {{project.device_type}} |
| Development Phase | {{project.phase}} |
| Version | {{project.version}} |

---

## 3. DHF Documents

Delete the rows that do not apply, and give the reason in the *Design and Development Plan*.

### Planning and Design Controls

| Document | Standard | Number and revision | Status |
| --- | --- | --- | --- |
| Design and Development Plan | ISO 13485:2016 §7.3.2 | | |
| User Needs | ISO 13485:2016 §7.2.1 | | |
| Design Input Plan | ISO 13485:2016 §7.3.3 | | |
| Design Output Plan | ISO 13485:2016 §7.3.4 | | |
| Design Review Record | ISO 13485:2016 §7.3.5 | | |
| V&V Plan | ISO 13485:2016 §7.3.6, §7.3.7 | | |
| V&V Report | ISO 13485:2016 §7.3.6, §7.3.7 | | |
| Design Transfer Plan | ISO 13485:2016 §7.3.8 | | |
| Design Change Record | ISO 13485:2016 §7.3.9 | | |

### Architecture and Design

| Document | Standard | Number and revision | Status |
| --- | --- | --- | --- |
| System Architecture Description | ISO/IEC/IEEE 42010:2022 | | |
| Interface Control Documents | ISO 13485:2016 §7.3.4 | | |
| Hardware Detailed Design | IEC 60601-1 | | |

### Risk Management

| Document | Standard | Number and revision | Status |
| --- | --- | --- | --- |
| Risk Management Plan | ISO 14971:2019 §4.4 | | |
| Hazard Analysis Report | ISO 14971:2019 §5 to §7 | | |
| FMEA | IEC 60812:2018 | | |
| Risk Management Report | ISO 14971:2019 §9 | | |

### Software Documentation

| Document | Standard | Number and revision | Status |
| --- | --- | --- | --- |
| Software Development Plan | IEC 62304 §5.1 | | |
| Software Requirements Specification | IEC 62304 §5.2 | | |
| Software Architecture Description | IEC 62304 §5.3 | | |
| SOUP List | IEC 62304 §8.1.2 | | |
| Software Traceability Matrix | IEC 62304 §5.1.1, §7.3.3 | | |

### Usability Engineering

| Document | Standard | Number and revision | Status |
| --- | --- | --- | --- |
| Usability Engineering Plan | IEC 62366-1 §5 | | |
| Use-Related Risk Analysis | IEC 62366-1 §5.2 to §5.5 | | |
| Summative Evaluation Report | IEC 62366-1 §5.9 | | |

### Cybersecurity

| Document | Standard | Number and revision | Status |
| --- | --- | --- | --- |
| Security Architecture | FDA cybersecurity guidance (2026) | | |
| Threat Model | FDA cybersecurity guidance (2026) | | |
| Software Bill of Materials | FDA cybersecurity guidance (2026) | | |

### Clinical, Labeling and Regulatory

| Document | Standard | Number and revision | Status |
| --- | --- | --- | --- |
| Clinical Evaluation Report | EU MDR Article 61, Annex XIV | | |
| Labeling Specification | 21 CFR Part 801; EU MDR Annex I §23.2 | | |
| Instructions for Use | EU MDR Annex I §23.4 | | |
| GSPR Checklist | EU MDR Annex I | | |
| Post-Market Surveillance Plan | EU MDR Article 84 | | |

### Documents in the Model

```memo-query
kind: DocumentDefinition
display: table
columns: name, documentNumber, documentKind, author
sort: name
empty: "No DocumentDefinition defined."
```

---

## 4. Model Summary

```memo-query
kind: Requirement
display: count
label: Total requirements
```

```memo-query
kind: Hazard
except: CyberHazard
display: count
label: Total hazards
```

```memo-query
kind: VerificationCase
display: count
label: Total test cases
```

---

## 5. All Model Elements

{{glossary}}

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
