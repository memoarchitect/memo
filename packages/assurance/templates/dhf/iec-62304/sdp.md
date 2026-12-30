---
id: sdp
title: Software Development Plan
category: Project Management & Planning
standard: IEC 62304:2006+AMD1:2015
clauses: ["4.3", "5.1", "5.1.1", "5.1.2", "5.1.3", "5.1.4", "5.1.5", "5.1.6", "5.1.7", "5.1.8", "5.1.9", "5.1.10", "5.1.11", "5.1.12"]
required_for: ["CE", "FDA_510k", "FDA_PMA", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This Software Development Plan (SDP) says how the software of **{{project.product}}** is developed, verified, released and controlled. It is kept up to date as the work progresses.

### 1.1 What Belongs in This Document
- The software safety class and the reason for it.
- The activities, their deliverables, and who is responsible.
- The standards, methods and tools for each activity.
- The plans for integration, verification, risk management, documents and configuration management.
- How problems are reported and resolved.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **The plan for the whole device** → *Design and Development Plan* (`iso-13485/design-development-plan`).
- **What the software must do** → *Software Requirements Specification* (`iec-62304/srs`).
- **Software structure** → *Software Architecture Description* (`iec-62304/sad`).
- **The risk management plan** → *Risk Management Plan* (`iso-14971/rmp`).
- **The record of each change** → *Software Change Control Log* (`iec-62304/change-control`).

> **Regulatory basis:** IEC 62304 §5.1 asks for the plan. FDA's guidance on device software functions (2023), section VI.G, accepts a summary of these practices at the Basic documentation level, and the complete configuration management and maintenance plans at the Enhanced level. A declaration of conformity to the clauses it lists is the alternative.

---

## 2. Software Classification

### 2.1 Software Safety Class

State the class of the software system and of each item that has a different class. An item has the class of its parent unless you record why it can have a lower one.

```memo-query
kind: [SoftwareSystem, SoftwareComponent, SoftwareModule]
display: table
columns: name, kind, safetyClass, layer, doc
sort: name
empty: "No software items defined."
```

```memo-query
kind: SoftwareSubsystem
display: table
columns: name, safetyClass, complexity, doc
sort: name
empty: "No SoftwareSubsystem defined."
```

| Software item | Class | Reason |
| --- | --- | --- |
| {{project.product}} software system | _A, B or C_ | _TBD_ |

> **Authoring guidance:** Decide the class from the harm that a software failure can lead to, after risk controls outside the software. Class A: no unacceptable risk. Class B: unacceptable risk, but no serious injury. Class C: death or serious injury is possible. Treat software that is not yet classified as class C. Do not use a low failure probability as the reason, because software failures cannot be given a reliable probability.

### 2.2 FDA Documentation Level

| Topic | Answer |
| --- | --- |
| **Documentation level: Basic or Enhanced** | _TBD_ |
| **Reason** | _TBD_ |

> **Authoring guidance:** The documentation level is not the safety class, and one does not follow from the other. Enhanced applies when a failure or flaw of a device software function could present a hazardous situation with a probable risk of death or serious injury, judged before risk control measures. FDA also generally recommends Enhanced for class III devices, combination products, and certain blood donation and blood bank devices.

---

## 3. Development Standards and Procedures

| Activity | Clause | Deliverable | Method, standard or tool | Responsible |
| --- | --- | --- | --- | --- |
| Requirements | IEC 62304 §5.2 | `iec-62304/srs` | _TBD_ | _TBD_ |
| Architecture | IEC 62304 §5.3 | `iec-62304/sad` | _TBD_ | _TBD_ |
| Detailed design | IEC 62304 §5.4 | `iec-62304/detailed-design` | _TBD_ | _TBD_ |
| Units: coding and verification | IEC 62304 §5.5 | _Code, review and unit test records_ | _Coding standard_ | _TBD_ |
| Integration and its tests | IEC 62304 §5.6 | `iec-62304/integration-test` | _TBD_ | _TBD_ |
| System testing | IEC 62304 §5.7 | `iec-62304/system-test` | _TBD_ | _TBD_ |
| Release | IEC 62304 §5.8 | _Release record_ | _TBD_ | _TBD_ |

> **Authoring guidance:** Some activities are not required for class A, and some only for class C. For each activity you leave out, name the class that allows it.

### 3.1 Link to System Development

| Topic | Answer |
| --- | --- |
| **Which system plan this plan follows** | _TBD_ |
| **How system requirements reach the software team** | _TBD_ |
| **When the software is combined with the hardware** | _TBD_ |

### 3.2 Traceability

| Topic | Answer |
| --- | --- |
| **Tool that links requirements, design, tests and risk controls** | _TBD_ |
| **When the links are checked** | _TBD_ |

### 3.3 Common Software Defects

| Topic | Answer |
| --- | --- |
| **Kinds of defect that the chosen language and design are prone to** | _TBD_ |
| **How each kind is prevented or found** | _TBD_ |

---

## 4. Software Safety Activities

### 4.1 Software Items of Unknown Provenance (SOUP)

```memo-query
kind: [SOUPSoftwareModule, OTSSoftwareModule]
display: table
columns: name, supplier, safetyClass, doc, layer
sort: name
empty: "No SOUP components defined."
```

### 4.2 Software Failure Modes

```memo-query
select: relationships
kind: hasFailureMode
where: source.kind is SoftwareElement
display: table
columns: source, source.kind, target, target.doc
sort: source
empty: "No failure mode is linked to a software item."
```

### 4.3 Software Risk Management

| Topic | Answer |
| --- | --- |
| **Who analyses how software can contribute to a hazardous situation** | _TBD_ |
| **When the analysis is repeated** | _TBD_ |
| **How SOUP anomalies are watched** | _TBD_ |

---

## 5. Configuration Management

### 5.1 Items Under Control

```memo-query
kind: ConfigurationItem
display: table
columns: name, controlLevel, doc
sort: name
empty: "No ConfigurationItem defined."
```

### 5.2 How Items Are Controlled

| Topic | Answer |
| --- | --- |
| **Version control system and repository** | _TBD_ |
| **Branches and who may merge** | _TBD_ |
| **When an item comes under control (before it is verified, at the latest)** | _TBD_ |
| **Tools, settings and build files under control** | _TBD_ |
| **How a released version is rebuilt** | _TBD_ |
| **Where releases are kept, and for how long** | _TBD_ |

---

## 6. Problem Resolution

| Topic | Answer |
| --- | --- |
| **Where problems are recorded** | _TBD_ |
| **Who assesses the effect on safety** | _TBD_ |
| **When a problem leads to a change request** | _TBD_ |
| **Who is told** | _TBD_ |
| **How trends are looked for** | _TBD_ |

---

## 7. Development Environment

| Tool | Version | Used for | Can a tool fault reach the device unnoticed? | Validation record |
| --- | --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ |

> **Authoring guidance:** Include compilers, libraries of the build, static analysis, test and continuous integration tools. Software used in the quality system is validated in proportion to its risk (ISO 13485 §4.1.6).

---

## 8. Changes to This Plan

| Topic | Answer |
| --- | --- |
| **What triggers an update** | _TBD_ |
| **Who approves it** | _TBD_ |

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
