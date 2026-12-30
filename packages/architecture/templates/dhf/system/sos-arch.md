---
id: sos-arch
title: System-of-Systems Architecture Description
category: Architecture & Design
standard: ISO/IEC/IEEE 42010:2022
clauses: ["5", "6", "21 CFR Part 820 §820.10(c)", "ISO 13485:2016 §7.3.4"]
required_for: ["CE", "FDA_510k", "FDA_PMA", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This System-of-Systems (SoS) Architecture Description defines the multi-system operational ecosystem in which **{{project.product}}** participates, in accordance with ISO/IEC/IEEE 42010:2022, ISO 13485:2016 §7.3.4 (required by 21 CFR 820.10(c)), and EU MDR Annex II.

### 1.1 What Belongs in This Document
- The overall System-of-Systems boundary, constituent systems (medical devices, hospital IT/EHR, cloud services, external accessories), and ownership boundaries.
- Clinical and operational stakeholders, external actors, use environments, and operational capabilities.
- Clinical and operational workflows spanning multiple systems.
- Inter-system logical interfaces, end-to-end flows, latency budgets, and interoperability boundaries.
- System-of-Systems architecture decisions and cross-system governance constraints.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Internal decomposition of a single medical device** (logical subsystems, HW/SW partitioning, deployment) → *System Architecture Description* (`system/sad`).
- **Software item decomposition, runtime processes/threads, and SOUP** → *Software Architecture Description* (`iec-62304/sad`).
- **Physical assemblies, power distribution, and compute boards** → *Hardware Architecture Description* (`iec-60601/had`).
- **Threat modeling and attack paths across trust boundaries** → *Cybersecurity Threat Model* (`fda-cybersecurity/threat-model`).

---

## 2. System-of-Systems Boundary and Constituent Systems

Identify the System-of-Systems and every constituent or virtual system participating in the clinical or operational mission, including whether each constituent is developed internally, supplied by a third party, or operated by the healthcare delivery organization.

### 2.1 System-of-Systems Overview

```memo-query
kind: SystemOfSystems
display: table
columns: name, systemBoundaryDescription, constituentOwnership, origin, doc
sort: name
empty: "No SystemOfSystems defined in the model."
```

### 2.2 Constituent and Virtual Systems

```memo-query
kind: [System, VirtualSystem]
display: table
columns: name, kind, systemBoundaryDescription, doc
sort: name
empty: "No constituent System or VirtualSystem elements defined."
```

**Constituent system count:**

```memo-query
kind: [SystemOfSystems, System, VirtualSystem]
display: count
label: Total SoS and constituent systems
```

### 2.3 Operational Context View

{{diagram:operational-context}}

> **Authoring guidance:** Confirm that every external system interacting with **{{project.product}}** (e.g., EHR/EMR, PACS, nurse-call, cloud telemetry, clinical workstation, power/gas infrastructure) is explicitly represented and clearly marked as inside or outside the regulated device boundary.

---

## 3. Operational Context, Actors, and Capabilities

Document the clinical and operational entities, human users, external actors, and use environments that shape SoS-level requirements and interoperability constraints.

### 3.1 Operational Entities and Capabilities

```memo-query
kind: [OperationalEntity, OperationalCapability]
display: table
columns: name, kind, doc
sort: kind
empty: "No OperationalEntity or OperationalCapability elements defined."
```

### 3.2 Users and External Actors

```memo-query
kind: [User, MemoActor]
except: ThreatActor
display: table
columns: name, kind, doc
sort: kind
empty: "No User or MemoActor elements defined."
```

### 3.3 Use Contexts and Use Environments

```memo-query
kind: [UseContext, UseEnvironment]
display: table
columns: name, kind, doc
sort: kind
empty: "No UseContext or UseEnvironment elements defined."
```

---

## 4. Cross-System Clinical and Operational Workflows

Describe how constituent systems collaborate to deliver end-to-end clinical and operational workflows, including handoffs, synchronization points, and degraded-mode operation when an external system is unavailable.

### 4.1 Clinical and Operational Workflows

```memo-query
kind: [ClinicalWorkflow, OperationalWorkflow]
display: table
columns: name, kind, doc
sort: name
empty: "No ClinicalWorkflow or OperationalWorkflow elements defined."
```

### 4.2 Degraded-Mode and Independence Guarantees

| External Constituent System | Dependency Type (Essential / Optional) | Behavior When Unavailable | Clinical / Safety Impact |
| --- | --- | --- | --- |
| _e.g., Hospital EHR_ | _Optional for acute therapy_ | _Local buffering; sync on reconnect_ | _No interruption to essential performance_ |

---

## 5. Inter-System Interfaces and End-to-End Flows

Capture the system-to-system interfaces, exchange protocols, and end-to-end timing/latency budgets across constituent systems.

### 5.1 Inter-System Logical Interfaces

```memo-query
kind: LogicalInterface
display: table
columns: name, contentKind, doc
sort: name
empty: "No LogicalInterface elements defined."
```

### 5.2 End-to-End Flows and Latency Budgets

```memo-query
kind: EndToEndFlow
display: table
columns: name, latencyBudgetMs, analysisPurpose, doc
sort: name
empty: "No EndToEndFlow elements defined."
```

### 5.3 Interoperability and Data Standards

| Interface | External System | Standard / Protocol (e.g., HL7 FHIR, DICOM, IEEE 11073) | Data Direction | Cybersecurity / Trust Boundary Reference |
| --- | --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _In / Out / Bidirectional_ | _Ref: Cybersecurity Architecture_ |

---

## 6. System-of-Systems Architecture Decisions

Record architectural decisions that govern the allocation of responsibilities across constituent systems, interoperability standards, and ownership boundaries.

```memo-query
kind: DesignDecision
display: table
columns: name, decisionKind, decisionStatus, doc
sort: name
empty: "No DesignDecision elements recorded."
```

### 6.1 Decision-to-Element Traceability

```memo-query
select: relationships
kind: decides
display: table
columns: source, target, target.kind
sort: source
empty: "No Decides links recorded."
```

---

## 7. Standards Conformance

```memo-query
select: relationships
kind: conformsTo
where: target.package == "memo_artifacts_standards_iso_iec_ieee_42010"
display: table
columns: source, source.kind, target.clauseNumber, target.title
sort: target.clauseNumber
empty: "No ISO/IEC/IEEE 42010 compliance traces defined."
```

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
