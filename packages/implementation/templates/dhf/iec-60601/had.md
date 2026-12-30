---
id: had
title: Hardware Architecture Description
category: Architecture & Design
standard: IEC 60601-1:2005+AMD1:2012+AMD2:2020
clauses: ["4.2", "8", "9", "11", "15", "IEC 60601-1-2:2014+AMD1:2020 §7", "IEC 60601-1-2:2014+AMD1:2020 §8", "ISO/IEC/IEEE 42010:2022 §5", "21 CFR Part 820 §820.10(c)", "ISO 13485:2016 §7.3.4"]
required_for: ["CE", "FDA_510k", "FDA_PMA", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This Hardware Architecture Description (HAD) defines the top-level physical, electrical, electronic, and mechanical architecture of **{{project.product}}** in accordance with IEC 60601-1, IEC 60601-1-2, ISO/IEC/IEEE 42010:2022, and ISO 13485:2016 §7.3.4 (required by 21 CFR 820.10(c)).

### 1.1 What Belongs in This Document
- Top-level hardware systems, assemblies, and major hardware subsystems.
- Compute and memory architecture (`ProcessingNode`, `MemoryDevice`).
- Power architecture: mains/DC power distribution, battery management, and protection classes.
- Mechanical enclosure architecture, ingress protection (IP rating), and physical/electrical safety isolation (MOOP/MOPP, fault containment).
- Inter-assembly physical buses, network media, cables, and physical interfaces.
- Hardware architecture decisions and IEC 60601-1 / 60601-1-2 conformance traces.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **System-level logical partitioning and HW/SW allocation** → *System Architecture Description* (`system/sad`).
- **Software structure, firmware threads, and SOUP** → *Software Architecture Description* (`iec-62304/sad`).
- **Detailed subassembly BOMs, sensor/actuator specs, schematics, pinouts, mechanical/thermal/fluidic/optical component design, and tolerances** → *Hardware Component / Sub-system Design Specification* (`iec-60601/hw-detailed-design`).
- **Hardware requirements definitions** → *Hardware Requirements Specification* (`iec-60601/hrs`).

---

## 2. Hardware System Overview and Assembly Hierarchy

Define the physical assemblies and hardware subsystems that compose **{{project.product}}**, including their safety role, protection class (Class I, Class II, Internally Powered), and ingress protection (IP) rating.

{{diagram:hardware-architecture}}

### 2.1 Hardware Systems, Assemblies, and Subsystems

```memo-query
kind: [HardwareSystem, HardwareSubsystem, HardwareAssembly, PhysicalAssembly, PhysicalSubassembly]
display: table
columns: name, kind, responsibility, safetyRole, protectionClass, ipRating, doc
sort: kind
empty: "No hardware systems or assemblies defined."
```

**Total hardware assemblies:**

```memo-query
kind: [HardwareSystem, HardwareSubsystem, HardwareAssembly, PhysicalAssembly, PhysicalSubassembly]
display: count
label: Total hardware assemblies
```

---

## 3. Compute and Memory Architecture

Document the processing nodes (MCUs, MPUs, FPGAs, SoCs, workstations) and memory devices that host device software and safety monitors, including real-time capability and safety partitioning.

### 3.1 Processing Nodes

```memo-query
kind: ProcessingNode
display: table
columns: name, nodeKind, processorArchitecture, safetyPartition, redundancyKind, realTimeCapable, doc
sort: name
empty: "No ProcessingNode elements defined."
```

### 3.2 Memory Devices

```memo-query
kind: MemoryDevice
display: table
columns: name, memoryKind, capacityMB, nonVolatile, doc
sort: name
empty: "No MemoryDevice elements defined."
```

---

## 4. Power Distribution and Energy Architecture

Summarize the power architecture from mains or battery input through isolation barriers and regulated rails, including backup power behavior and single-fault power protection (IEC 60601-1 §8).

### 4.1 Power Supplies

```memo-query
kind: PowerSupply
display: table
columns: name, ratedVoltageV, ratedCurrentA, inputRange, outputRails, doc
sort: name
empty: "No PowerSupply elements defined."
```

### 4.2 Batteries and Energy Storage

```memo-query
kind: Battery
display: table
columns: name, chemistry, capacity, rechargeable, doc
sort: name
empty: "No Battery elements defined."
```

### 4.3 Power Ports

```memo-query
kind: [PowerPort, MainsPowerPort, DcSupplyPort]
display: grouped
group_by: component
columns: name, kind, doc
sort: kind
empty: "No power ports defined."
```

---

## 5. Enclosure, Electrical Isolation, and Fault Containment

Document physical containment, means of protection (MOOP/MOPP), applied part classification (Type B, BF, CF), creepage/clearance strategy, and hardware fault containment (IEC 60601-1 §8, §9, §11, §15).

### 5.1 Enclosures

```memo-query
kind: Enclosure
display: table
columns: name, materialSummary, patientContact, doc
sort: name
empty: "No Enclosure elements defined."
```

### 5.2 Physical Isolation Boundaries and Fault Containment Regions

```memo-query
kind: [IsolationBoundary, FaultContainmentRegion]
display: table
columns: name, kind, doc
sort: kind
empty: "No IsolationBoundary or FaultContainmentRegion elements defined."
```

| Safety Barrier | Barrier Type (MOPP / MOOP / Mechanical / Thermal) | Working Voltage / Stress Limit | Applied Part Type (B / BF / CF / N/A) | Applicable IEC 60601-1 Clause |
| --- | --- | --- | --- | --- |
| _e.g., Mains-to-Secondary PSU_ | _2x MOPP_ | _250 Vrms_ | _BF_ | _§8.5, §8.8, §8.9_ |

---

## 6. Inter-Assembly Physical Interfaces and Buses

Top-level physical communication media, harnesses, and inter-assembly ports. Pin-level electrical characteristics belong in the *Hardware Component / Sub-system Design Specification*.

### 6.1 Physical Interfaces and Network Media

```memo-query
kind: [PhysicalInterface, NetworkMedium]
display: table
columns: name, kind, doc
sort: kind
empty: "No PhysicalInterface or NetworkMedium elements defined."
```

### 6.2 Inter-Assembly Cables and Connectors

```memo-query
kind: [Cable, PhysicalConnectorPart]
display: table
columns: name, kind, doc
sort: kind
empty: "No Cable or PhysicalConnectorPart elements defined."
```

---

## 7. Hardware Architecture Decisions

Record major hardware trade-offs (e.g., processor selection, power isolation topology, EMC shielding strategy, thermal management approach, manufacturability/serviceability choices).

```memo-query
kind: DesignDecision
display: table
columns: name, decisionKind, decisionStatus, doc
sort: name
empty: "No DesignDecision elements defined."
```

---

## 8. Standards Conformance

### 8.1 Conformance with IEC 60601-1

```memo-query
select: relationships
kind: conformsTo
where: target.package == "memo_artifacts_standards_iec_60601_1"
display: table
columns: source, source.kind, target.clauseNumber, target.title
sort: target.clauseNumber
empty: "No IEC 60601-1 compliance traces defined."
```

### 8.2 Conformance with IEC 60601-1-2 (EMC)

```memo-query
select: relationships
kind: conformsTo
where: target.package == "memo_artifacts_standards_iec_60601_1_2"
display: table
columns: source, source.kind, target.clauseNumber, target.title
sort: target.clauseNumber
empty: "No IEC 60601-1-2 compliance traces defined."
```

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
