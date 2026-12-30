---
id: design-development-plan
title: Design and Development Plan
category: Project Management & Planning
standard: ISO 13485:2016
clauses: ["7.3.2", "7.3.3", "7.3.5", "7.3.6", "7.3.7", "7.3.8", "21 CFR Part 820 §820.10(c)", "ISO 14971:2019 §4.4"]
required_for: ["FDA_510k", "FDA_PMA", "CE", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This plan sets the stages, reviews, responsibilities and deliverables for the design and development of **{{project.product}}**. It is kept up to date as the design moves on.

### 1.1 What Belongs in This Document
- The stages of the project, and what must be true to leave each one.
- The design reviews, and who takes part.
- The verification, validation and transfer activities at each stage.
- Who is responsible, who may approve, and the skills and resources needed.
- How outputs are traced to inputs.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **How software is developed** → *Software Development Plan* (`iec-62304/sdp`).
- **Risk acceptance and risk activities** → *Risk Management Plan* (`iso-14971/rmp`).
- **Test strategy in detail** → *V&V Plan* (`21cfr820/vv-plan`).
- **Usability activities** → *Usability Engineering Plan* (`iec-62366/ue-plan`).
- **Production start** → *Design Transfer Plan* (`21cfr820/transfer-plan`).

> **Regulatory basis:** 21 CFR 820.10(c) applies ISO 13485 clause 7.3 to class II and class III devices, and to the class I devices it lists. The former 21 CFR 820.30 no longer exists.

---

## 2. Project

| Item | Content |
| --- | --- |
| **Product** | {{project.product}} |
| **Intended use in one sentence** | _TBD_ |
| **Type of project** | _New device, new version, or change to a released device_ |
| **Markets and route to each** | _TBD_ |

### 2.1 Regulated Devices

```memo-query
kind: RegulatedDevice
display: table
columns: name, jurisdiction, submissionId, doc
sort: name
empty: "No RegulatedDevice defined."
```

### 2.2 Standards in Scope

```memo-standards
display: summary
empty: "No standards are in scope. Declare a `RegulatedDevice` with a jurisdiction."
```

---

## 3. Stages and Gates

ISO 13485 §7.3.2 leaves the choice of stages to the manufacturer. Change the rows to match the project. State what may overlap.

| Stage | Main outputs | Verification, validation or transfer activity | Review at the end | Planned date |
| --- | --- | --- | --- | --- |
| _Planning_ | _This plan, risk management plan_ | _—_ | _Planning review_ | _TBD_ |
| _Inputs_ | _User needs, requirements, first hazard analysis_ | _Check that requirements can be tested_ | _Input review_ | _TBD_ |
| _Design_ | _Architecture, detailed design, risk controls_ | _Unit and integration tests_ | _Output review_ | _TBD_ |
| _Verification_ | _Test reports_ | _System verification_ | _Verification review_ | _TBD_ |
| _Validation_ | _Validation and usability reports, clinical evaluation_ | _On production-equivalent units_ | _Validation review_ | _TBD_ |
| _Transfer and release_ | _Medical device file, transfer records_ | _Process validation_ | _Release review_ | _TBD_ |

### 3.1 Gates in the Model

```memo-query
kind: QualityGate
display: table
columns: name, gateStage, passCriteria, doc
sort: name
empty: "No QualityGate defined."
```

---

## 4. Responsibilities and Resources

| Role | Name | Responsible for | Approves |
| --- | --- | --- | --- |
| _Project lead_ | _TBD_ | _TBD_ | _TBD_ |
| _Regulatory_ | _TBD_ | _TBD_ | _TBD_ |
| _Quality_ | _TBD_ | _TBD_ | _TBD_ |
| _Risk management_ | _TBD_ | _TBD_ | _TBD_ |

| Skill or resource needed | Available? | Action |
| --- | --- | --- |
| _TBD_ | _TBD_ | _Hire, train or contract_ |

### 4.1 Interfaces Between Groups and Suppliers

| Group or supplier | Gives | Receives | Agreement |
| --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _Quality agreement or contract_ |

---

## 5. Design Reviews

Each review needs people from the functions concerned, and a specialist where the subject calls for one. Record who took part, the date, the findings and the actions.

| Review | Question it answers | Must take part | Independent reviewer |
| --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ |

---

## 6. Traceability, Tools and Records

| Topic | Method |
| --- | --- |
| **Inputs to outputs** | _Traced in the model; see the Traceability Matrix_ |
| **Inputs to verification and validation** | _Traced in the model_ |
| **Risk controls to requirements and tests** | _Traced in the model_ |
| **Tools that need validation** | _Tool, use, evidence_ |
| **Where records are kept** | _TBD_ |
| **Control of changes during design** | _Point from which a change needs approval_ |

### 6.1 Planned Documents

```memo-query
kind: DocumentDefinition
display: table
columns: name, documentNumber, documentKind, author
sort: name
empty: "No DocumentDefinition defined."
```

---

## 7. Plan Updates

| Trigger | What is checked |
| --- | --- |
| _End of each stage_ | _Dates, resources, open actions_ |
| _Change of intended use, market or supplier_ | _Stages, standards, risk plan_ |

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
