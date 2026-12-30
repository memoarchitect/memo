---
id: icd-system
title: System / Component Interface Control Document
category: Architecture & Design
standard: ISO/IEC/IEEE 42010:2022
clauses: ["5", "6", "IEC 62304:2006+AMD1:2015 §5.3.2", "IEC 60601-1:2005+AMD1:2012+AMD2:2020 §16", "21 CFR Part 820 §820.10(c)", "ISO 13485:2016 §7.3.4"]
required_for: ["CE", "FDA_510k", "FDA_PMA", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This System / Component Interface Control Document (ICD) specifies all external physical, electrical, optical/fluidic, and software interfaces exposed or consumed at the boundary of a single system, subsystem, or component of **{{project.product}}**.

### 1.1 What Belongs in This Document
- Operational context and external boundary of the single owned system or component (the "Subject").
- Complete catalog of external **hardware/physical interfaces** (connectors, cables, pinouts, mechanical mounting, electrical/power ratings, isolation, optical/fluidic/pneumatic couplings).
- Complete catalog of external **software/protocol interfaces** (software ports, APIs, transport protocols, timing, startup/shutdown, and error behavior).
- Interface-level safety, EMC, reprocessing, and cybersecurity boundary constraints owned by the Subject.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Bilateral integration contract between two specific peer systems** (e.g., an endoscope paired with a robotic console, including joint clinical workflow, mating verification, and shared IEC 60601-1 §16 ME System safety) → *System-to-System Interface Control Document* (`system/icd-interface`).
- **Detailed payload schemas, field-level wire mappings, coordinate frames, units, and data versioning** → *Data Interface Control Document* (`system/icd-data`).
- **Internal decomposition of the system** → *System / Software / Hardware Architecture Descriptions* (`system/sad`, `iec-62304/sad`, `iec-60601/had`).

---

## 2. Subject Identification and Operational Context

Identify the exact system, subsystem, or component whose boundary this ICD governs, its intended clinical/operational environment, and the actors or external systems permitted to connect to it.

### 2.1 Subject Boundary

```memo-query
kind: [System, Subsystem, HardwareSystem, HardwareSubsystem, SoftwareSystem, SoftwareSubsystem]
display: table
columns: name, kind, doc
sort: kind
empty: "No system or subsystem elements defined in the model."
```

### 2.2 Operational Use Context and External Actors

```memo-query
kind: [UseContext, UseEnvironment, User, MemoActor]
except: ThreatActor
display: table
columns: name, kind, doc
sort: kind
empty: "No UseContext, UseEnvironment, User, or MemoActor elements defined."
```

{{diagram:interface-context}}

| Context Attribute | Specification |
| --- | --- |
| **Subject Owner / Manufacturer** | _{{project.company}}_ |
| **Permitted Mating Peers** | _e.g., Approved host console, hospital network, sterile accessories_ |
| **Use Environment** | _e.g., Operating room / ICU / Home healthcare (IEC 60601-1-11)_ |
| **Sterile / Reprocessing Boundary** | _e.g., Non-sterile console with sterile-draped interface / Reusable autoclavable_ |

---

## 3. Hardware and Physical Interfaces

Define every physical port, connector, cable, mechanical mount, electrical rail, and multi-physics coupling at the Subject's external boundary. Omit subsections that do not apply to a software-only component.

### 3.1 Physical Interfaces, Connectors, and Cables

```memo-query
kind: [PhysicalInterface, PhysicalConnectorPart, Cable, NetworkMedium]
display: table
columns: name, kind, doc
sort: kind
empty: "No physical interfaces, connectors, cables, or network media defined."
```

### 3.2 Electrical, Power, and Signal Ports

```memo-query
kind: [PowerPort, MainsPowerPort, DcSupplyPort, AnalogPort, DigitalPort, SerialPort, WirelessPort, DiscretePort, PulsePort, PhysicalPort]
display: grouped
group_by: component
columns: name, kind, doc
sort: kind
empty: "No hardware ports defined."
```

### 3.3 Hardware Interface Specification Summary

| Port / Interface ID | Domain (Mech / Power / Signal / Optical / Fluidic) | Connector / Mating Standard | Electrical / Physical Rating | Isolation (MOOP / MOPP / Applied Part) | Pinout / Drawing Ref |
| --- | --- | --- | --- | --- | --- |
| _e.g., J1-PWR_ | _Power_ | _IEC 60320 C14_ | _100–240 VAC, 50/60 Hz, 3 A_ | _2x MOPP to patient circuit_ | _DWG-PWR-001_ |
| _e.g., J2-VID_ | _Signal / Video_ | _Locking medical connector_ | _12G-SDI / HDMI 2.1_ | _1x MOOP galvanic isolation_ | _DWG-VID-002_ |

### 3.4 Mechanical, Environmental, and Reprocessing Constraints

- **Mating & Retention:** Keying, polarization, locking mechanism, insertion/extraction forces, and minimum mating cycles.
- **Ingress & Cleaning:** IP rating (mated and unmated), chemical compatibility with hospital disinfectants, sterilization method (if applicable).
- **EMC & ESD:** Shield termination, grounding/equipotential stud, ESD air/contact withstand ratings (IEC 60601-1-2).

---

## 4. Software and Protocol Interfaces

Define every software port, network endpoint, API, and component exchange at the Subject's boundary. Omit this section for purely passive mechanical/electrical components.

### 4.1 Logical and Software Ports

```memo-query
kind: [LogicalInterface, LogicalPort, SoftwarePort, SoftwareDataPort, SoftwareEventPort, SoftwareEventDataPort, ComponentExchange]
display: grouped
group_by: component
columns: name, kind, doc
sort: kind
empty: "No logical or software interfaces/ports defined."
```

```memo-query
kind: MemoPort
except: [LogicalPort, PhysicalPort, SoftwarePort]
display: count
label: Ports not listed, because their type does not say whether they are physical, logical or software
```

> **Authoring guidance:** The count must be 0 before release. Give each of these ports a type under `PhysicalPort`, `LogicalPort` or `SoftwarePort`, so that it appears in section 3.2 or in the table above.

### 4.2 Protocol, Timing, and Lifecycle Contract

| Software Interface | Direction (Provided / Required) | Transport & Protocol (e.g., TCP/TLS, gRPC, CAN-FD, USB, HL7 FHIR) | Update Rate / Latency | Handshake, Heartbeat & Timeout Behavior | Data ICD Ref |
| --- | --- | --- | --- | --- | --- |
| _TBD_ | _Provided / Required_ | _TBD_ | _e.g., 60 Hz / ≤16 ms_ | _Heartbeat every 500 ms; fault after 3 misses_ | _Ref: Data ICD_ |

---

## 5. Safety, Fault Handling, and Cybersecurity Constraints

### 5.1 Isolation and Fault Containment

```memo-query
kind: [IsolationBoundary, FaultContainmentRegion]
display: table
columns: name, kind, doc
sort: kind
empty: "No IsolationBoundary or FaultContainmentRegion elements defined."
```

- **Misconnection Prevention:** Physical keying, connector incompatibility with non-intended ports (e.g., ISO 80369 small-bore connectors, non-interchangeable power/signal connectors).
- **Hot-Plug / Unexpected Disconnect:** Defined safe state when any external interface is disconnected, shorted, or loses signal during operation.
- **Cybersecurity Boundary:** Authentication, encryption, certificate/key handling, rate limiting, and untrusted-input validation for every external digital interface (cross-reference *Cybersecurity Architecture Description*).

---

## 6. Interface Verification Criteria

- [ ] Every external hardware port has verified mechanical mating, electrical ratings, dielectric/leakage safety, and EMC compliance.
- [ ] Every external software port has verified protocol conformance, timing/latency bounds, and malformed-input / disconnect fault handling.
- [ ] All interface data payloads trace to an approved *Data Interface Control Document* (`system/icd-data`).

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
