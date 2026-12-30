---
id: sad
title: Software Architecture Description
category: Architecture & Design
standard: IEC 62304:2006+AMD1:2015
clauses: ["5.3", "5.3.1", "5.3.2", "5.3.3", "5.3.4", "5.3.5", "5.3.6", "ISO/IEC/IEEE 42010:2022 §5"]
required_for: ["CE", "FDA_510k", "FDA_PMA", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This Software Architecture Description (SAD) defines the software architecture of **{{project.product}}** in accordance with IEC 62304:2006+AMD1:2015 §5.3, ISO/IEC/IEEE 42010:2022, and the FDA Guidance *Content of Premarket Submissions for Device Software Functions* (2023).

### 1.1 What Belongs in This Document
- Decomposition of the software system into software subsystems and architectural software items (IEC 62304 §5.3.1) with assigned software safety classes.
- Runtime component-and-connector (C&C) architecture: processes, threads, firmware components, cloud services, and data stores.
- Software interfaces, ports, and component exchanges between software items and with external hardware/software (IEC 62304 §5.3.2).
- Execution environments, operating systems/RTOS partitions, containers, and software deployment units.
- SOUP / OTS software inventory, integration modes, and functional/platform requirements (IEC 62304 §5.3.3–§5.3.4).
- Software safety-class segregation, architectural layering rules, and software architecture decisions (IEC 62304 §5.3.5).

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Physical hardware assemblies, power rails, and enclosures** → *Hardware Architecture Description* (`iec-60601/had`).
- **System-level HW/SW partitioning and operating modes** → *System Architecture Description* (`system/sad`).
- **Unit-level algorithms, data schemas, callable subprograms, UI states, and unit verification criteria** → *Software Component / Sub-system Design Specification* (`iec-62304/detailed-design`).
- **Threat modeling, attack trees, and vulnerability scoring** → *Cybersecurity Threat Model* (`fda-cybersecurity/threat-model`).
- **Full machine-readable SBOM and SOUP anomaly evaluations** → *SBOM* (`iec-62304/sbom`) and *SOUP Anomaly Evaluation* (`iec-62304/soup-anomaly-evaluation`).

---

## 2. Software System Overview and Safety Classification

Summarize the software system boundary, documentation level (Basic vs. Enhanced per FDA 2023 Software Guidance), and highest IEC 62304 software safety class (Class A, B, or C).

{{diagram:software-architecture}}

### 2.1 Software Systems and Subsystems

```memo-query
kind: [SoftwareSystem, SoftwareSubsystem]
display: table
columns: name, kind, safetyClass, complexity, doc
sort: kind
empty: "No SoftwareSystem or SoftwareSubsystem elements defined."
```

**Total software structural elements:**

```memo-query
kind: [SoftwareSystem, SoftwareSubsystem, SoftwareModule]
except: SOUPSoftwareModule
display: count
label: Total software structural elements
```

---

## 3. Software Decomposition — Module View (IEC 62304 §5.3.1)

Static decomposition of **{{project.product}}** software into software items/modules, showing each module's safety class, responsibility, and implementation language.

```memo-query
kind: SoftwareModule
except: SOUPSoftwareModule
display: table
columns: name, moduleKind, safetyClass, complexity, implementationLanguage, responsibility, doc
sort: name
empty: "No SoftwareModule elements defined."
```

### 3.1 Architectural Layers and Dependency Rules

```memo-query
kind: Layer
display: table
columns: name, doc
sort: name
empty: "No architectural Layer elements defined."
```

```memo-query
select: relationships
kind: allowedToUse
display: table
columns: source, target
sort: source
empty: "No AllowedToUse layer dependency rules defined."
```

---

## 4. Runtime Architecture — Component-and-Connector View

Dynamic execution structure: active processes, real-time threads, firmware components, and off-device cloud services/data stores, together with their activation, fault containment, and cybersecurity criticality.

### 4.1 Runtime Software Components

```memo-query
kind: [SoftwareComponent, SoftwareProcess, SoftwareThread, FirmwareComponent, CloudService, CloudDataStore]
display: table
columns: name, kind, safetyClass, activation, faultContainment, cybersecurityCriticality, doc
sort: kind
empty: "No runtime SoftwareComponent elements defined."
```

### 4.2 Software Interfaces and Component Exchanges (IEC 62304 §5.3.2)

Interfaces between software items, and between software items and external hardware or systems:

```memo-query
kind: [SoftwarePort, SoftwareDataPort, SoftwareEventPort, SoftwareEventDataPort, ComponentExchange]
display: grouped
group_by: component
columns: name, kind, doc
sort: kind
empty: "No software ports or component exchanges defined."
```

---

## 5. Execution Environments and Deployment

Operating systems, RTOS partitions, hypervisors, container runtimes, and deployable software units.

### 5.1 Runtime Environments and Partitions

```memo-query
kind: [RuntimeEnvironment, OperatingSystem, OperatingSystemKernel, RTOSPartition, Hypervisor, ContainerRuntime, Container]
display: table
columns: name, kind, environmentKind, osOrRtos, doc
sort: kind
empty: "No RuntimeEnvironment elements defined."
```

### 5.2 Software Deployment Units

```memo-query
kind: [SoftwareDeploymentUnit, ContainerImage]
display: table
columns: name, kind, unitKind, version, integrityProtection, installationMechanism, doc
sort: name
empty: "No SoftwareDeploymentUnit elements defined."
```

---

## 6. SOUP and OTS Software Items (IEC 62304 §5.3.3–§5.3.4)

Software of Unknown Provenance (SOUP) and Off-the-Shelf (OTS) software items integrated into **{{project.product}}**. Detailed functional/hardware/software requirements and anomaly evaluations are maintained in the *SOUP Specification* and *SOUP Anomaly Evaluation* documents.

### 6.1 SOUP / OTS Inventory

```memo-query
kind: [SOUPSoftwareModule, OTSSoftwareModule]
display: table
columns: name, libraryName, supplier, safetyClass, integrationKind, documentationLevel, anomalyReviewRequired, doc
sort: name
empty: "No SOUP or OTS software modules defined."
```

### 6.2 Software-to-SOUP Dependencies

```memo-query
select: relationships
kind: dependsOnSoup
display: table
columns: source, source.kind, target, target.kind
sort: source
empty: "No DependsOnSoup relationships defined."
```

---

## 7. Segregation of Software Items for Risk Control (IEC 62304 §5.3.5)

Document the architectural mechanisms that isolate software items of different safety classes (e.g., separate processors, MMU/MPU address spaces, RTOS time/space partitions, containers, or hardware watchdogs) and justify why those mechanisms remain effective under fault conditions.

### 7.1 Isolation Boundaries and Fault Containment

```memo-query
kind: [IsolationBoundary, FaultContainmentRegion]
display: table
columns: name, kind, doc
sort: kind
empty: "No IsolationBoundary or FaultContainmentRegion elements defined."
```

### 7.2 Independence Claims

```memo-query
select: relationships
kind: independentOf
display: table
columns: source, source.kind, target, target.kind
sort: source
empty: "No IndependentOf relationships defined."
```

| Segregation Boundary | Higher-Class Item | Lower-Class / Unclassified Item | Mechanism (Hardware / MMU / RTOS / Process) | Shared Resource Analysis | Verification Method |
| --- | --- | --- | --- | --- | --- |
| _TBD_ | _Class C item_ | _Class A/B item_ | _e.g., Separate MCU / MPU region_ | _No shared writable RAM or bus starvation_ | _Static analysis + fault injection_ |

---

## 8. Software Architecture Decisions and Verification (IEC 62304 §5.3.6)

### 8.1 Architecture Decisions

```memo-query
kind: DesignDecision
display: table
columns: name, decisionKind, decisionStatus, doc
sort: name
empty: "No DesignDecision elements defined."
```

### 8.2 Architecture Verification Checklist (IEC 62304 §5.3.6)

- [ ] Each software requirement, and each risk control assigned to software, can be traced to at least one software item.
- [ ] Every connection in Section 4.2 names both of its ends and has an owner.
- [ ] The processor, memory and operating system each SOUP item needs are available on the node it runs on.
- [ ] Any item with a lower safety class than the software system has a segregation argument in Section 7.

---

## 9. Standards Conformance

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
