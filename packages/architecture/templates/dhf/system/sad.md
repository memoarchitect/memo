---
id: sad-system
title: System Architecture Description
category: Architecture & Design
standard: ISO/IEC/IEEE 42010:2022
clauses: ["5", "6", "IEC 62304:2006+AMD1:2015 §5.3", "IEC 60601-1:2005+AMD1:2012+AMD2:2020 §4.2", "21 CFR Part 820 §820.10(c)", "ISO 13485:2016 §7.3.4"]
required_for: ["CE", "FDA_510k", "FDA_PMA", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This System Architecture Description (SAD) defines the cyber-physical architecture of the **{{project.product}}** medical device in accordance with ISO/IEC/IEEE 42010:2022. It is part of the design output that 21 CFR 820.10(c) requires through ISO 13485:2016 §7.3.4. It establishes the authoritative bridge between system requirements (*SyRS*) and the discipline-specific hardware and software architectures.

### 1.1 What Belongs in This Document
- Logical decomposition of the single device into subsystems and logical components.
- System-level functions, functional flows, and operating modes.
- Top-level hardware/software partitioning (`HardwareSystem`, `SoftwareSystem`).
- System-level logical interfaces and ports across subsystems.
- System-level deployment and allocation (mapping software deployment units to runtime environments and processing nodes).
- System-level safety isolation boundaries, fault containment regions, and system architecture decisions.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Multi-system clinical/enterprise ecosystem & external hospital IT** → *System-of-Systems Architecture Description* (`system/sos-arch`).
- **Software item decomposition, runtime threads/processes, and SOUP** → *Software Architecture Description* (`iec-62304/sad`).
- **Hardware assemblies, power distribution, enclosures, and physical buses** → *Hardware Architecture Description* (`iec-60601/had`).
- **Software unit algorithms/data models** → *Software Component / Sub-system Design Specification* (`iec-62304/detailed-design`).
- **Hardware subassembly BOMs, sensors/actuators, and component margins** → *Hardware Component / Sub-system Design Specification* (`iec-60601/hw-detailed-design`).

---

## 2. System Boundary and Logical Architecture

This section defines the logical structure of **{{project.product}}** independent of implementation technology, showing how system responsibilities are partitioned across subsystems and logical components.

{{diagram:system-architecture}}

### 2.1 System and Subsystems

```memo-query
kind: [System, Subsystem]
display: table
columns: name, kind, systemBoundaryDescription, responsibility, doc
sort: kind
empty: "No System or Subsystem elements defined."
```

### 2.2 Logical Components

```memo-query
kind: LogicalComponent
except: [System, Subsystem, SystemOfSystems, VirtualSystem]
display: table
columns: name, componentRole, responsibility, safetyPartition, channelRole, doc
sort: name
empty: "No LogicalComponent elements defined."
```

**Total logical architecture elements:**

```memo-query
kind: [System, Subsystem, LogicalComponent]
display: count
label: Total logical architecture elements
```

---

## 3. System Functions and Operating Modes

Summarize the top-level functions allocated across the system architecture and the device operating modes (e.g., initialization, standby, therapy/monitoring, maintenance, fault/safe state).

### 3.1 System Functions and Functional Flows

```memo-query
kind: [SystemFunction, FunctionalFlow]
display: table
columns: name, kind, doc
sort: kind
empty: "No SystemFunction or FunctionalFlow elements defined."
```

### 3.2 Operating Modes and Configurations

```memo-query
kind: ModeConfiguration
display: table
columns: name, doc
sort: name
empty: "No ModeConfiguration elements defined."
```

> **Authoring guidance:** Document mode-transition guards, fail-safe state entry conditions, and how essential performance (IEC 60601-1 §4.3) is preserved or safely terminated on fault detection.

---

## 4. Hardware / Software Partitioning

Top-level partitioning of **{{project.product}}** into its hardware and software realization domains. Detailed internal decomposition of each domain is owned by the *Hardware Architecture Description* and *Software Architecture Description*.

### 4.1 Realization Domains

```memo-query
kind: [HardwareSystem, SoftwareSystem]
display: table
columns: name, kind, doc
sort: kind
empty: "No HardwareSystem or SoftwareSystem elements defined."
```

### 4.2 System-Level Logical Interfaces and Ports

```memo-query
kind: [LogicalInterface, LogicalPort]
display: grouped
group_by: component
columns: name, kind, doc
sort: kind
empty: "No LogicalInterface or LogicalPort elements defined."
```

### 4.3 Functional and Logical Allocation

```memo-query
select: relationships
kind: allocatedTo
display: table
columns: source, source.kind, target, target.kind
sort: target
empty: "No AllocatedTo relationships defined."
```

---

## 5. System Deployment View

Mapping of software deployment units onto runtime environments and physical processing nodes (SEI Allocation Viewpoint).

### 5.1 Processing Nodes and Runtime Environments

```memo-query
kind: [ProcessingNode, RuntimeEnvironment]
display: table
columns: name, kind, doc
sort: kind
empty: "No ProcessingNode or RuntimeEnvironment elements defined."
```

### 5.2 Software Deployment Mapping

```memo-query
kind: SoftwareDeploymentUnit
traverse: outgoing deployedOn
display: table
columns: name, kind, layer, doc
sort: name
empty: "No deployments defined. Add DeployedOn links from SoftwareDeploymentUnit to ProcessingNode or RuntimeEnvironment."
```

---

## 6. Safety Partitioning and Fault Containment

System-level architectural barriers that prevent single-point failures or non-safety-critical faults from propagating into safety-critical functions (ISO 14971, IEC 60601-1 single-fault safety, IEC 62304 §5.3.5).

### 6.1 Isolation Boundaries and Fault Containment Regions

```memo-query
kind: [IsolationBoundary, FaultContainmentRegion]
display: table
columns: name, kind, doc
sort: kind
empty: "No IsolationBoundary or FaultContainmentRegion elements defined."
```

### 6.2 Independence Claims

```memo-query
select: relationships
kind: independentOf
display: table
columns: source, source.kind, target, target.kind
sort: source
empty: "No IndependentOf relationships defined."
```

> **Authoring guidance:** For each isolation boundary, justify independence against common-cause failures (shared power rails, shared clocks, shared memory, or shared physical enclosures) and reference the risk control measures in the *Hazard Analysis Report*.

---

## 7. System Architecture Decisions

Record major system-level design trade-offs (e.g., HW vs. SW partitioning, redundancy topology, safety monitor independence, connectivity architecture) and their rationale.

```memo-query
kind: DesignDecision
display: table
columns: name, decisionKind, decisionStatus, doc
sort: name
empty: "No DesignDecision elements defined."
```

---

## 8. Standards Conformance and Traceability

Maps system-level architectural elements to the regulatory clauses they claim via `ConformsTo` links.

### 8.1 Conformance with ISO/IEC/IEEE 42010

```memo-query
select: relationships
kind: conformsTo
where: target.package == "memo_artifacts_standards_iso_iec_ieee_42010"
display: table
columns: source, source.kind, target.clauseNumber, target.title
sort: target.clauseNumber
empty: "No ISO/IEC/IEEE 42010 compliance traces defined."
```

### 8.2 Conformance with IEC 60601-1

```memo-query
select: relationships
kind: conformsTo
where: target.package == "memo_artifacts_standards_iec_60601_1"
display: table
columns: source, source.kind, target.clauseNumber, target.title
sort: target.clauseNumber
empty: "No IEC 60601-1 compliance traces defined."
```

### 8.3 Conformance with IEC 62304

```memo-query
select: relationships
kind: conformsTo
where: target.package == "memo_artifacts_standards_iec_62304"
display: table
columns: source, source.kind, target.clauseNumber, target.title
sort: target.clauseNumber
empty: "No IEC 62304 compliance traces defined."
```

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
