---
id: hrs
title: Hardware Requirements Specification
category: Needs & Requirements
standard: IEC 60601-1:2005+AMD1:2012+AMD2:2020
clauses: ["8", "9", "11", "15", "IEC 60601-1-2:2014+AMD1:2020 §7", "IEC 60601-1-2:2014+AMD1:2020 §8"]
required_for: ["CE", "FDA_510k", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This Hardware Requirements Specification (HRS) says what the electrical and mechanical parts of **{{project.product}}** must do and withstand.

### 1.1 What Belongs in This Document
- Requirements on mechanical, electrical and electronic parts.
- Protection against electric shock, heat and mechanical hazards.
- Limits for electromagnetic emissions and immunity.
- The parts that satisfy each requirement.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Requirements on the whole device** → *System Requirements Specification* (`system/syrs`).
- **Structure of the hardware** → *Hardware Architecture Description* (`iec-60601/had`).
- **Schematics, drawings and parts** → *Hardware Component and Sub-system Design Specification* (`iec-60601/hw-detailed-design`).
- **Software requirements, firmware included** → *Software Requirements Specification* (`iec-62304/srs`).
- **Bench test results** → *Non-Clinical Bench Performance Test Report* (`system/bench-test-report`).

> **Regulatory basis:** IEC 60601-1 (basic safety and essential performance), and IEC 60601-1-2 (electromagnetic disturbances). The design inputs follow ISO 13485 §7.3.3.

---

## 2. Hardware Requirements Summary

```memo-query
kind: Requirement
where: requirementType == "RequirementTypeKind::hardware"
display: count
label: Total hardware requirements
```

### 2.1 All Hardware Requirements

```memo-query
kind: Requirement
where: requirementType == "RequirementTypeKind::hardware"
display: table
columns: name, electricalSafetyRelevant, obligation, doc
sort: name
empty: "No hardware requirements defined. Add Requirement elements with requirementType = hardware."
```

> **Authoring guidance:** Sections 3 to 6 list what claims the clause for that subject. A clause is found by its element id, because the same clause number exists in several standards. Add a ConformsTo link from a requirement to the clause to make it appear.

---

## 3. Physical and Construction Requirements (IEC 60601-1 §15)

### 3.1 Parts in Scope

```memo-query
kind: [PhysicalAssembly, HardwareAssembly, PhysicalSubassembly, PhysicalComponent, HardwareComponent, PhysicalConnectorPart]
except: [ManufacturingFixture, ManufacturingTooling, ConnectorPin]
display: table
columns: name, kind, layer, doc
sort: name
empty: "No physical assemblies or components defined."
```

### 3.2 Elements That Claim the Clause

```memo-query
select: relationships
kind: conformsTo
where: target.id == "iec60601_1Clause15"
display: table
columns: source, source.kind, target.clauseNumber, target.title
sort: source
empty: "No elements claim IEC 60601-1 §15."
```

| Property | Limit | Requirement |
| --- | --- | --- |
| Size and mass | _TBD_ | _TBD_ |
| Impact, drop and pressure on the enclosure | _TBD_ | _TBD_ |
| Materials that touch the patient | _TBD_ | _TBD_ |
| Cleaning and disinfection agents | _TBD_ | _TBD_ |

---

## 4. Electrical Safety Requirements (IEC 60601-1 §8)

### 4.1 Electrical Parts in Scope

```memo-query
kind: [ElectricalComponent, ElectronicComponent, PhysicalConnectorPart]
display: table
columns: name, kind, layer, doc
sort: name
empty: "No electrical or electronic components defined."
```

### 4.2 Elements That Claim the Clause

```memo-query
select: relationships
kind: conformsTo
where: target.id == "iec60601_1Clause8"
display: table
columns: source, source.kind, target.clauseNumber, target.title
sort: source
empty: "No elements claim IEC 60601-1 §8."
```

| Topic | Answer |
| --- | --- |
| **Protection against electric shock: Class I, Class II or internal power** | _TBD_ |
| **Applied parts, and the type of each: B, BF or CF, defibrillation-proof or not** | _TBD_ |
| **Means of protection between mains, patient and operator** | _TBD_ |
| **Limits for leakage current** | _TBD_ |
| **Rated supply voltage, frequency and power** | _TBD_ |

---

## 5. Electromagnetic Compatibility (IEC 60601-1-2)

### 5.1 Emissions (§7)

```memo-query
select: relationships
kind: conformsTo
where: target.id == "iec60601_1_2Clause7"
display: table
columns: source, source.kind, target.clauseNumber, target.title
sort: source
empty: "No elements claim IEC 60601-1-2 §7."
```

### 5.2 Immunity (§8)

```memo-query
select: relationships
kind: conformsTo
where: target.id == "iec60601_1_2Clause8"
display: table
columns: source, source.kind, target.clauseNumber, target.title
sort: source
empty: "No elements claim IEC 60601-1-2 §8."
```

| Topic | Answer |
| --- | --- |
| **Intended environment: professional healthcare, home, or special** | _TBD_ |
| **Emission group and class** | _TBD_ |
| **Immunity levels, and reasons for any that differ from the standard** | _TBD_ |
| **What the device must still do during a disturbance** | _TBD_ |

---

## 6. Mechanical, Thermal and Environmental Requirements (IEC 60601-1 §9, §11)

### 6.1 Parts in Scope

```memo-query
kind: [ThermalComponent, AcousticComponent, FluidicComponent, PneumaticComponent, OpticalComponent]
display: table
columns: name, kind, layer, doc
sort: name
empty: "No mechanical, thermal, fluidic or optical components defined."
```

### 6.2 Mechanical Hazards (§9)

```memo-query
select: relationships
kind: conformsTo
where: target.id == "iec60601_1Clause9"
display: table
columns: source, source.kind, target.clauseNumber, target.title
sort: source
empty: "No elements claim IEC 60601-1 §9."
```

### 6.3 Excessive Temperature and Other Hazards (§11)

```memo-query
select: relationships
kind: conformsTo
where: target.id == "iec60601_1Clause11"
display: table
columns: source, source.kind, target.clauseNumber, target.title
sort: source
empty: "No elements claim IEC 60601-1 §11."
```

| Property | Limit | Requirement |
| --- | --- | --- |
| Moving parts: gaps, force and stop | _TBD_ | _TBD_ |
| Stability and transport | _TBD_ | _TBD_ |
| Surface temperature of parts that people touch | _TBD_ | _TBD_ |
| Ingress of water and particles (IP code) | _TBD_ | _TBD_ |
| Noise and vibration | _TBD_ | _TBD_ |

---

## 7. Hardware Traceability

### 7.1 Elements That Satisfy Each Requirement

```memo-query
select: relationships
kind: satisfiedBy
where: source.requirementType == "RequirementTypeKind::hardware"
display: table
columns: source, target, target.kind, target.layer
sort: source
empty: "No hardware requirements are linked to a satisfying element. Add SatisfiedBy links."
```

### 7.2 Verification of Each Requirement

```memo-query
select: relationships
kind: verifiedBy
where: source.requirementType == "RequirementTypeKind::hardware"
display: table
columns: source, target, target.kind
sort: source
empty: "No hardware requirement is linked to a verification case. Add VerifiedBy links."
```

### 7.3 Allocations

```memo-query
select: relationships
kind: allocatedTo
display: table
columns: source, target, target.kind, target.layer
sort: target
empty: "No allocations defined."
```

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
