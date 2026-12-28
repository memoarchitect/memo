---
id: hw-detailed-design
title: Hardware Component and Sub-system Design Specification
category: Architecture & Design
standard: IEC 60601-1:2005+AMD1:2012+AMD2:2020
clauses: ["8", "9", "11", "15", "IEC 60601-1-2:2014+AMD1:2020 §7", "IEC 60601-1-2:2014+AMD1:2020 §8", "21 CFR Part 820 §820.10(c)", "ISO 13485:2016 §7.3.4"]
required_for: ["CE", "FDA_510k", "FDA_PMA", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This Hardware Component and Sub-system Design Specification defines the implementation-ready engineering design for a hardware subsystem or subassembly of **{{project.product}}** in accordance with ISO 13485:2016 §7.3.4 (required by 21 CFR 820.10(c)) and applicable clauses of IEC 60601-1 and IEC 60601-1-2.

> **Authoring guidance:** Create one specification per hardware subsystem or PCBA/mechanical subassembly (e.g., Main Controller PCBA, Power & Battery Module, Fluidic/Pneumatic Manifold, Optical/Sensor Head) so design outputs, drawings, and BOMs stay modular and auditable.

### 1.1 What Belongs in This Document
- Scoped hardware subsystems, physical subassemblies, and component-level breakdown.
- Electrical and electronic components (schematics/PCBA references, ratings, derating).
- Sensing and actuation components (measurands, ranges, accuracy, actuation limits).
- Mechanical, thermal, acoustic, fluidic, pneumatic, optical, and physical operator-interface components.
- Patient-contact material declarations (biocompatibility scope per ISO 10993-1).
- Detailed connector, cable, and signal/power port specifications.
- Tolerances, thermal/EMC design margins, manufacturability/serviceability notes, and hardware design verification criteria.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Device-wide assembly topology, compute/power architecture, and system-level isolation** → *Hardware Architecture Description* (`iec-60601/had`).
- **Hardware requirements definitions** → *Hardware Requirements Specification* (`iec-60601/hrs`).
- **Embedded firmware and software unit logic** → *Software Component / Sub-system Design Specification* (`iec-62304/detailed-design`).
- **Verification test execution results and lab reports** → *Design Verification Records* (`21cfr820/design-verification`).

---

## 2. Scoped Hardware Subsystems and Subassemblies

```memo-query
kind: [HardwareSubsystem, PhysicalSubassembly]
display: table
columns: name, kind, responsibility, safetyRole, protectionClass, ipRating, doc
sort: name
empty: "No HardwareSubsystem or PhysicalSubassembly elements defined."
```

---

## 3. Electrical and Electronic Component Design

### 3.1 Electrical and Electronic Parts

```memo-query
kind: [ElectricalComponent, ElectronicComponent, HardwareComponent, PhysicalComponent]
except: [MechanicalPart, ThermalComponent, AcousticComponent, FluidicComponent, PneumaticComponent, OpticalComponent, OperatorInterfaceElement, Sensor, Actuator, Cable, PhysicalConnectorPart, ConnectorPin, NetworkMedium]
display: table
columns: name, kind, materialSummary, patientContact, doc
sort: kind
empty: "No electrical, electronic, or general hardware components defined."
```

### 3.2 Power and Protection Ratings

```memo-query
kind: ElectricalComponent
display: table
columns: name, ratedVoltageV, ratedCurrentA, doc
sort: name
empty: "No ElectricalComponent ratings defined."
```

> **Authoring guidance:** Reference controlled schematic drawing numbers, PCB layout revisions, Gerber/ODB++ packages, and component derating/worst-case circuit analysis (WCCA) files in the medical device file (ISO 13485 §4.2.3).

---

## 4. Sensing and Actuation Sub-components

### 4.1 Sensors

```memo-query
kind: Sensor
display: table
columns: name, measurand, rangeSummary, accuracySummary, patientContact, doc
sort: name
empty: "No Sensor elements defined."
```

### 4.2 Actuators

```memo-query
kind: Actuator
display: table
columns: name, actuationKind, outputRange, patientContact, doc
sort: name
empty: "No Actuator elements defined."
```

---

## 5. Mechanical, Thermal, Fluidic, Optical, and Physical UI Components

Include the domain subsections applicable to this hardware subsystem.

### 5.1 Mechanical, Thermal, and Acoustic Components

```memo-query
kind: [MechanicalPart, ThermalComponent, AcousticComponent]
except: [ManufacturingFixture, ManufacturingTooling]
display: table
columns: name, kind, materialSummary, patientContact, doc
sort: kind
empty: "No mechanical, thermal, or acoustic components defined."
```

### 5.2 Fluidic, Pneumatic, and Optical Components

```memo-query
kind: [FluidicComponent, PneumaticComponent, OpticalComponent]
display: table
columns: name, kind, materialSummary, patientContact, doc
sort: kind
empty: "No fluidic, pneumatic, or optical components defined."
```

### 5.3 Physical Operator Interface Elements

```memo-query
kind: OperatorInterfaceElement
display: table
columns: name, materialSummary, patientContact, doc
sort: name
empty: "No OperatorInterfaceElement elements defined."
```

---

## 6. Connectors, Cables, and Detailed Port Specifications

### 6.1 Connectors and Cables

```memo-query
kind: PhysicalConnectorPart
display: table
columns: name, connectorStandard, matingCycles, doc
sort: name
empty: "No PhysicalConnectorPart elements defined."
```

```memo-query
kind: Cable
display: table
columns: name, conductorCount, shielding, doc
sort: name
empty: "No Cable elements defined."
```

### 6.2 Detailed Signal and Power Ports

```memo-query
kind: [PhysicalPort, AnalogPort, DigitalPort, SerialPort, WirelessPort, DiscretePort, PulsePort, PowerPort]
display: grouped
group_by: component
columns: name, kind, doc
sort: kind
empty: "No hardware ports defined."
```

---

## 7. Patient-Contact Materials, Tolerances, and Design Margins

| Subsystem / Component | Material & Biocompatibility (ISO 10993-1) | Mechanical / Electrical Tolerance | Thermal / Environmental Margin | EMC / ESD Protection Strategy |
| --- | --- | --- | --- | --- |
| _TBD_ | _Contact nature & duration; material spec_ | _Worst-case tolerance stack_ | _Max junction / surface temp vs. IEC 60601-1 §11_ | _TVS, filtering, shielding, creepage/clearance_ |

---

## 8. Hardware Design Output & Verification Criteria (ISO 13485 §7.3.4)

- [ ] All hardware design outputs (schematics, PCB layout, CAD drawings, BOM, approved vendor list) are under configuration control.
- [ ] Every component traces to *HRS* requirements and allocated risk control measures.
- [ ] Single-fault safety (IEC 60601-1 §4.7), electrical isolation (§8), mechanical safety (§9), thermal limits (§11), and EMC (§7 and §8 of IEC 60601-1-2) margins are analyzed and verifiable.
- [ ] Patient-contacting materials are identified for biocompatibility evaluation.
- [ ] Critical-to-quality (CTQ) tolerances and incoming inspection criteria are defined for design transfer.

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
