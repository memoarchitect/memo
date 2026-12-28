---
id: icd-interface
title: System-to-System / Inter-Component Interface Control Document
category: Architecture & Design
standard: ISO/IEC/IEEE 42010:2022
clauses: ["5", "6", "IEC 60601-1:2005+AMD1:2012+AMD2:2020 §16", "IEC 62304:2006+AMD1:2015 §5.3.2", "21 CFR Part 820 §820.10(c)", "ISO 13485:2016 §7.3.4"]
required_for: ["CE", "FDA_510k", "FDA_PMA", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This System-to-System / Inter-Component Interface Control Document (Bilateral ICD) defines the complete, mutually binding technical and clinical-context contract between **Party A** and **Party B** (for example, an imaging endoscope connecting to a surgical robotic system, a patient monitor connecting to an infusion pump, or two tightly coupled subsystems within **{{project.product}}**).

### 1.1 What Belongs in This Document
- **Bilateral operational and clinical context:** how Party A and Party B collaborate during setup, clinical use, fault recovery, and teardown, including ownership and regulatory responsibility (e.g., IEC 60601-1 §16 Medical Electrical System).
- **Hardware & multi-physics coupling across the boundary:** mechanical mounting/alignment/sterile drape interface, electrical power/grounding/isolation, optical/video, fluidic/pneumatic, and thermal interactions between Party A and Party B.
- **Software, control & synchronization across the boundary:** discovery, capability negotiation, time synchronization, command/telemetry channels, state coupling, and disconnect/fail-safe behavior.
- **Joint cybersecurity trust boundary and bilateral integration verification criteria.**

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Full external port catalog of Party A or Party B in isolation** → *System / Component Interface Control Document* (`system/icd-system`).
- **Field-level message schemas, units, coordinate frames, and wire encodings** → *Data Interface Control Document* (`system/icd-data`).
- **Overall multi-system hospital/enterprise ecosystem** → *System-of-Systems Architecture Description* (`system/sos-arch`).

---

## 2. Interfacing Parties and Clinical / Operational Context

| Attribute | Party A (e.g., Endoscope / Peripheral System) | Party B (e.g., Robotic / Host System) |
| --- | --- | --- |
| **System / Component Name** | _TBD_ | _TBD_ |
| **Owner / Legal Manufacturer** | _TBD_ | _TBD_ |
| **Regulatory Classification & Safety Class** | _e.g., Class II / IEC 62304 Class B_ | _e.g., Class II / IEC 62304 Class C_ |
| **Role in Interface** | _e.g., Video & optical source / applied part_ | _e.g., Mechanical positioning, power & display host_ |
| **Applicable Individual ICD** | _Ref: Party A System ICD_ | _Ref: Party B System ICD_ |

### 2.1 Participating Systems and Workflows

```memo-query
kind: [System, Subsystem, ClinicalWorkflow, OperationalWorkflow]
display: table
columns: name, kind, doc
sort: kind
empty: "No System, Subsystem, or Workflow elements defined."
```

{{diagram:interconnection-view}}

### 2.2 Operational Lifecycle Across the Boundary

Document the exact sequence of clinical/operational phases across Party A and Party B:
1. **Pre-use & Assembly:** Mechanical docking/mating, sterile drape pass-through, cable connection, power-on order, self-test and identity/compatibility verification.
2. **Active Clinical Use:** Real-time data/video/control exchange, coordinate-frame alignment or calibration handoff, user-facing status/alarm coordination.
3. **Abnormal & Fault States:** Behavior on cable pull-out, power brownout, frame drop, thermal limit, or emergency stop (E-Stop) assertion from either party.
4. **Teardown & Reprocessing:** Safe undocking, power-down sequence, separation of sterile/reusable vs. non-sterile assemblies.

---

## 3. Hardware and Multi-Physics Interface Contract

Specify every physical coupling between Party A and Party B. Complete only the domains that cross this boundary.

### 3.1 Physical Interfaces, Connectors, and Cables

```memo-query
kind: [PhysicalInterface, PhysicalConnectorPart, Cable, NetworkMedium]
display: table
columns: name, kind, doc
sort: kind
empty: "No physical interfaces, connectors, cables, or network media defined."
```

### 3.2 Mechanical & Sterile-Boundary Coupling
- **Mating Geometry & Datums:** Mounting interface, alignment pins, tolerances, locking/quick-release latch, load/torque limits (static and dynamic).
- **Sterile Barrier / Draping:** Which side is sterile vs. non-sterile, drape adapter/coupler requirements, ingress and reprocessing compatibility.
- **Cable Management:** Minimum bend radius, cable length limits, strain relief, routing clearance through articulated joints (if robotic/movable).

### 3.3 Electrical, Power, and ME System Safety (IEC 60601-1 §8 & §16)

```memo-query
kind: [PowerPort, MainsPowerPort, DcSupplyPort, IsolationBoundary, FaultContainmentRegion]
display: grouped
group_by: component
columns: name, kind, doc
sort: kind
empty: "No power ports or isolation boundaries defined."
```

| Electrical Parameter | Party A Side | Party B Side | Joint Boundary Limit / Standard |
| --- | --- | --- | --- |
| **Power Transfer (Source / Sink)** | _e.g., Sink 24 VDC max 2 A_ | _e.g., Source 24 VDC current-limited_ | _Overcurrent & short-circuit protected_ |
| **Isolation Barrier (MOOP / MOPP)** | _e.g., BF Applied Part_ | _e.g., Class I Host_ | _2x MOPP / IEC 60601-1 §8.5 & §16_ |
| **Leakage Current Allocation** | _≤ XX µA_ | _≤ YY µA_ | _Combined ME System ≤ IEC 60601-1 §8.7 limit_ |
| **EMC / Shield Grounding** | _360° backshell shield_ | _Chassis ground / star point_ | _No ground loops; IEC 60601-1-2 §7 and §8_ |

### 3.4 Optical, Video, Fluidic, Pneumatic, and Thermal Coupling *(If Applicable)*

| Domain | Parameter | Specification Across Boundary |
| --- | --- | --- |
| **Optical / Video** | _Resolution, frame rate, color space, light-source fiber coupling, optical power limits_ | _e.g., 4K 60 fps uncompressed; IEC 60825 / IEC 60601-2-18 thermal/optical limits_ |
| **Fluidic / Pneumatic** | _Media, pressure/flow range, connector keying (ISO 80369), leak rate_ | _N/A or specify_ |
| **Thermal** | _Max surface temperature at mating interface, heat dissipation budget_ | _IEC 60601-1 §11 accessible surface limits_ |

---

## 4. Software, Control, and Synchronization Contract

### 4.1 Software Interfaces and End-to-End Flows

```memo-query
kind: [LogicalInterface, SoftwareDataPort, SoftwareEventPort, SoftwareEventDataPort, ComponentExchange]
display: grouped
group_by: component
columns: name, kind, doc
sort: kind
empty: "No logical or software interfaces defined."
```

```memo-query
kind: EndToEndFlow
display: table
columns: name, latencyBudgetMs, analysisPurpose, doc
sort: name
empty: "No EndToEndFlow latency budgets defined."
```

### 4.2 Interaction Protocol and State Synchronization

| Mechanism | Party A Responsibility | Party B Responsibility | Timing / Failure Policy |
| --- | --- | --- | --- |
| **Discovery & Version Handshake** | _Expose model, serial, FW/ICD version_ | _Verify compatibility before enabling clinical mode_ | _Reject incompatible version with operator alert_ |
| **Time / Frame Synchronization** | _Timestamp frames / telemetry_ | _Align with control loop / display clock_ | _Max skew ≤ X ms (e.g., PTP / hardware sync pulse)_ |
| **Safety & E-Stop Propagation** | _Report hardware/thermal/sensor faults_ | _Transition to safe state & display alarm_ | _Fault detection-to-safe-state ≤ Y ms_ |
| **Disconnect / Reconnect** | _Safe local shutdown / standby_ | _Halt dependent action; allow safe recovery_ | _No uncontrolled motion or stale-image display_ |

> **Data contract reference:** Exact message schemas, coordinate-system conventions (e.g., endoscope optical axis vs. robotic end-effector frame), units, and wire encodings are governed by the companion *Data Interface Control Document* (`system/icd-data`).

---

## 5. Cybersecurity and Trust Boundary

- **Trust Boundary Classification:** Identify whether Party A and Party B sit in the same or different trust zones (reference *Cybersecurity Architecture Description*).
- **Authentication & Integrity:** Mutual authentication (e.g., hardware token / mTLS / signed accessory EEPROM) to prevent unauthorized or counterfeit mating peripherals, plus message integrity checks.
- **Least Privilege & Input Validation:** Neither party may execute unvalidated commands or trust out-of-range telemetry from the peer without bounds checking.

---

## 6. Bilateral Integration Verification & Change Control

- [ ] Mechanical mating, latching, sterile drape clearance, and cycle-life verified on production-equivalent hardware.
- [ ] Combined Medical Electrical System (IEC 60601-1 §16) earth/enclosure/patient leakage, dielectric strength, and EMC verified.
- [ ] End-to-end latency, frame/time synchronization, compatibility-version mismatch, and fault/disconnect injection verified.
- [ ] Bilateral change control agreed: any modification to physical connectors, electrical ratings, or protocol versions requires joint review and sign-off by both Party A and Party B owners.

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
