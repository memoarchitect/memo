---
id: gspr-checklist
title: General Safety and Performance Requirements Checklist
category: Regulatory & Compliance
standard: Regulation (EU) 2017/745
clauses: ["Annex I", "Regulation (EU) 2017/745 §Annex II §4", "Article 8", "Article 9"]
required_for: ["CE", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This checklist records, for each general safety and performance requirement (GSPR) in Annex I of the EU MDR, whether it applies to **{{project.product}}**, how it is met, and where the evidence is. Annex II Section 4 asks for exactly these points.

### 1.1 What Belongs in This Document
- Every section of Annex I, with a decision on whether it applies.
- The reason, for each one that does not apply.
- The harmonised standard, common specification (CS) or other method used.
- The exact document, revision and section that holds the evidence.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **The evidence itself** → the documents named in the last column.
- **Clause-by-clause status against standards** → *Standards Conformance Checklist* (`system/standards-checklist`).
- **The signed statement of conformity** → *EU Declaration of Conformity* (`eu-mdr/declaration-of-conformity`).

---

## 2. Device and Standards

### 2.1 Regulated Devices

```memo-query
kind: RegulatedDevice
display: table
columns: name, jurisdiction, submissionId, doc
sort: name
empty: "No RegulatedDevice defined."
```

### 2.2 Requirements That Come From Regulation

```memo-query
kind: Requirement
where: requirementType == "RequirementTypeKind::regulatory"
display: table
columns: name, doc, acceptanceCriteria
sort: name
empty: "No regulatory requirement defined."
```

### 2.3 Standards Claimed in the Model

```memo-standards
display: summary
empty: "No standards are in scope. Declare a `RegulatedDevice` with a jurisdiction."
```

> **Authoring guidance:** Only a harmonised standard whose reference is published in the Official Journal of the EU gives a presumption of conformity, and only for the requirements it covers (Article 8). For a newer edition or another standard, explain how it meets the requirement. Common specifications apply unless an equivalent solution is justified (Article 9).

---

## 3. Checklist

The topics are short labels, not the legal text. Read the section in the regulation before deciding.

### 3.1 Chapter I: General requirements

| Section | Topic | Applies? If not, why | Standard, CS or other method | Evidence: document, revision, section |
| --- | --- | --- | --- | --- |
| 1 | Performs as intended, is safe, and benefits outweigh risks | _TBD_ | _TBD_ | _e.g., Clinical evaluation report_ |
| 2 | Reduces risk as far as possible without harming the benefit-risk ratio | _TBD_ | _TBD_ | _TBD_ |
| 3 | A risk management system runs through the whole life cycle | _TBD_ | _TBD_ | _e.g., Risk management plan and report_ |
| 4 | Risk controls follow the order of priority; users are told of remaining risks | _TBD_ | _TBD_ | _e.g., Risk management report_ |
| 5 | Risks from use error are reduced | _TBD_ | _TBD_ | _e.g., Usability engineering file_ |
| 6 | Performance holds over the stated lifetime | _TBD_ | _TBD_ | _TBD_ |
| 7 | Withstands transport and storage | _TBD_ | _TBD_ | _TBD_ |
| 8 | Known risks and side-effects are minimized and acceptable | _TBD_ | _TBD_ | _e.g., Risk management report; clinical evaluation report_ |
| 9 | Products without a medical purpose (Annex XVI): risk is absent or no more than acceptable | _TBD_ | _TBD_ | _TBD_ |

### 3.2 Chapter II: Design and manufacture

| Section | Topic | Applies? If not, why | Standard, CS or other method | Evidence: document, revision, section |
| --- | --- | --- | --- | --- |
| 10.1 | Materials, compatibility and physical properties | _TBD_ | _TBD_ | _TBD_ |
| 10.2 | Contaminants and residues | _TBD_ | _TBD_ | _TBD_ |
| 10.3 | Safe use with the materials, substances and gases it meets | _TBD_ | _TBD_ | _TBD_ |
| 10.4 | Substances released from the device, including CMR and endocrine-disrupting substances | _TBD_ | _TBD_ | _TBD_ |
| 10.5 | Unwanted entry of substances into the device | _TBD_ | _TBD_ | _TBD_ |
| 10.6 | Particles and nanomaterials | _TBD_ | _TBD_ | _TBD_ |
| 11.1 | Infection risk to patients, users and others | _TBD_ | _TBD_ | _TBD_ |
| 11.2 | Design for cleaning, disinfection or sterilization | _TBD_ | _TBD_ | _TBD_ |
| 11.3 | Specific microbial state is kept | _TBD_ | _TBD_ | _TBD_ |
| 11.4 | Sterile delivery and packaging | _TBD_ | _TBD_ | _TBD_ |
| 11.5 | Validated sterilization | _TBD_ | _TBD_ | _TBD_ |
| 11.6 | Controlled manufacturing conditions | _TBD_ | _TBD_ | _TBD_ |
| 11.7 | Packaging of non-sterile devices | _TBD_ | _TBD_ | _TBD_ |
| 11.8 | Labels tell sterile and non-sterile versions apart | _TBD_ | _TBD_ | _TBD_ |
| 12.1 | Medicinal substance as part of the device | _TBD_ | _TBD_ | _TBD_ |
| 12.2 | Substances absorbed by or dispersed in the body | _TBD_ | _TBD_ | _TBD_ |
| 13.1 | Tissues or cells of human origin | _TBD_ | _TBD_ | _TBD_ |
| 13.2 | Tissues or cells of animal origin | _TBD_ | _TBD_ | _TBD_ |
| 13.3 | Other biological substances | _TBD_ | _TBD_ | _TBD_ |
| 14.1 | Use in combination with other devices; connections | _TBD_ | _TBD_ | _TBD_ |
| 14.2 | Injury, environment, software and IT interaction, aging | _TBD_ | _TBD_ | _TBD_ |
| 14.3 | Fire and explosion | _TBD_ | _TBD_ | _TBD_ |
| 14.4 | Adjustment, calibration and maintenance | _TBD_ | _TBD_ | _TBD_ |
| 14.5 | Interoperability | _TBD_ | _TBD_ | _TBD_ |
| 14.6 | Ergonomics of scales and displays | _TBD_ | _TBD_ | _TBD_ |
| 14.7 | Disposal | _TBD_ | _TBD_ | _TBD_ |
| 15.1 | Accuracy, precision and stability of measurement | _TBD_ | _TBD_ | _TBD_ |
| 15.2 | Legal units of measurement | _TBD_ | _TBD_ | _TBD_ |
| 16.1 | Radiation: general | _TBD_ | _TBD_ | _TBD_ |
| 16.2 | Radiation: intended | _TBD_ | _TBD_ | _TBD_ |
| 16.3 | Radiation: unintended | _TBD_ | _TBD_ | _TBD_ |
| 16.4 | Ionizing radiation | _TBD_ | _TBD_ | _TBD_ |
| 17.1 | Repeatable and reliable performance; single fault | _TBD_ | _TBD_ | _TBD_ |
| 17.2 | Software life cycle, risk management, security, verification and validation | _TBD_ | _TBD_ | _e.g., Software life cycle records; security records_ |
| 17.3 | Use on mobile platforms | _TBD_ | _TBD_ | _TBD_ |
| 17.4 | Minimum hardware, network and security conditions | _TBD_ | _TBD_ | _TBD_ |
| 18.1 | Single fault condition of active devices | _TBD_ | _TBD_ | _TBD_ |
| 18.2 | Internal power supply | _TBD_ | _TBD_ | _TBD_ |
| 18.3 | External power supply | _TBD_ | _TBD_ | _TBD_ |
| 18.4 | Alarms for monitored patient parameters | _TBD_ | _TBD_ | _TBD_ |
| 18.5 | Electromagnetic emission | _TBD_ | _TBD_ | _e.g., EMC test report_ |
| 18.6 | Electromagnetic immunity | _TBD_ | _TBD_ | _e.g., EMC test report_ |
| 18.7 | Electric shock | _TBD_ | _TBD_ | _TBD_ |
| 18.8 | Unauthorized access | _TBD_ | _TBD_ | _TBD_ |
| 19.1 | Active implants: energy, treatment and service risks | _TBD_ | _TBD_ | _TBD_ |
| 19.2 | Active implants: compatibility and energy sources | _TBD_ | _TBD_ | _TBD_ |
| 19.3 | Active implants: identification of the parts | _TBD_ | _TBD_ | _TBD_ |
| 19.4 | Active implants: code readable without surgery | _TBD_ | _TBD_ | _TBD_ |
| 20.1 | Mechanical injury | _TBD_ | _TBD_ | _TBD_ |
| 20.2 | Vibration | _TBD_ | _TBD_ | _TBD_ |
| 20.3 | Noise | _TBD_ | _TBD_ | _TBD_ |
| 20.4 | Energy and gas connectors | _TBD_ | _TBD_ | _TBD_ |
| 20.5 | Wrong fitting of parts | _TBD_ | _TBD_ | _TBD_ |
| 20.6 | Surface temperature | _TBD_ | _TBD_ | _TBD_ |
| 21.1 | Accuracy of delivered energy or substances | _TBD_ | _TBD_ | _TBD_ |
| 21.2 | Detection and prevention of a dangerous amount | _TBD_ | _TBD_ | _TBD_ |
| 21.3 | Clear controls and indicators | _TBD_ | _TBD_ | _TBD_ |
| 22.1 | Lay use: suits their skills and surroundings | _TBD_ | _TBD_ | _TBD_ |
| 22.2 | Lay use: safe at every step; less use error | _TBD_ | _TBD_ | _TBD_ |
| 22.3 | Lay use: a way to check that it works | _TBD_ | _TBD_ | _TBD_ |

### 3.3 Chapter III: Information supplied with the device

| Section | Topic | Applies? If not, why | Standard, CS or other method | Evidence: document, revision, section |
| --- | --- | --- | --- | --- |
| 23.1 | General rules for labels and instructions | _TBD_ | _TBD_ | _TBD_ |
| 23.2 | Label | _TBD_ | _TBD_ | _e.g., Labeling specification_ |
| 23.3 | Sterile packaging | _TBD_ | _TBD_ | _TBD_ |
| 23.4 | Instructions for use | _TBD_ | _TBD_ | _e.g., Instructions for use_ |

---

## 4. Requirements Not Yet Met

| Section | What is missing | Owner | Due |
| --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ |

This checklist is complete when this table is empty and no row in Section 3 reads _TBD_.

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
