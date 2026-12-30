---
id: fmea
title: Failure Mode and Effects Analysis
category: Risk & Safety
disciplines: ["disciplineSafetyRisk"]
document_kind: failureModeEffectsAnalysis
standard: IEC 60812:2018
clauses: ["5", "6", "7", "ISO 14971:2019 §5.4", "ISO 14971:2019 §7"]
required_for: ["CE", "FDA_510k", "FDA_PMA"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This FMEA asks, for each part of **{{project.product}}**: how can it fail, what happens then, and what prevents or detects it? It covers hardware, software and the boundary between them. IEC 60812 gives the method; the results feed the ISO 14971 risk file.

### 1.1 What Belongs in This Document
- The parts and interfaces analyzed, and the level of detail.
- The failure modes, with cause, effect and how they are found.
- The ratings, the actions, and the ratings after the action.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Hazards with no failure, such as normal use of energy** → *Hazard Analysis Report* (`iso-14971/har`).
- **Combinations of failures** → *Fault Tree Analysis* (`iso-14971/fta`).
- **Use errors** → *Use-Related Risk Analysis* (`iec-62366/urra`).
- **Failures of the production process** → the process FMEA in the quality system.

---

## 2. Method

| Item | Decision |
| --- | --- |
| **Lowest level analyzed** | _Component, module or function, with the reason_ |
| **Operating modes covered** | _TBD_ |
| **Scales for severity, occurrence and detection** | _TBD_ |
| **What needs an action** | _TBD_ |
| **Team and dates** | _TBD_ |

> **Authoring guidance:** A risk priority number (RPN) ranks work on the design. It is not the risk of ISO 14971, which has no detection rating. Use the severity of the harm and the criteria of the Risk Management Plan to accept a risk, and act on a high severity even when the RPN is low.

### 2.1 Component Inventory

```memo-query
kind: [PhysicalAssembly, HardwareAssembly, PhysicalComponent, HardwareComponent, SoftwareSystem, SoftwareComponent, SoftwareModule]
except: [ManufacturingFixture, ManufacturingTooling, ConnectorPin]
display: table
columns: name, kind, layer, doc
sort: name
empty: "No components defined. Add hardware or software architecture elements."
```

---

## 3. FMEA Worksheet

A failure mode is listed under hardware, software or interface by **what it is attached to in the model**, not by its name.

### 3.1 Hardware Failure Modes

```memo-query
kind: [PhysicalAssembly, HardwareAssembly, PhysicalSubassembly, PhysicalComponent, HardwareComponent, ElectricalComponent, ElectronicComponent, ThermalComponent, FluidicComponent]
except: [ManufacturingFixture, ManufacturingTooling]
traverse: outgoing hasFailureMode
display: table
columns: name, effect, severityRating, probability, occurrenceRating, detectionRating, rpn, doc
sort: name
empty: "No hardware failure modes defined. Link FailureMode elements to hardware components with HasFailureMode."
```

### 3.2 Software Failure Modes

The probability of a software fault is seldom known. If it cannot be estimated, assume that the fault occurs and judge the severity.

```memo-query
kind: [SoftwareSystem, SoftwareComponent, SoftwareModule]
traverse: outgoing hasFailureMode
display: table
columns: name, softwareFailureCategory, effect, severityRating, probability, detectionRating, doc
sort: name
empty: "No software failure modes defined. Link FailureMode elements to software items with HasFailureMode."
```

### 3.3 Interface Failure Modes

```memo-query
kind: [InterfaceElement, MemoPort]
except: TrustBoundary
traverse: outgoing hasFailureMode
display: table
columns: name, effect, severityRating, probability, detectionRating, doc
sort: name
empty: "No interface failure modes defined. Link FailureMode elements to interfaces or ports with HasFailureMode."
```

### 3.4 Interface Inventory

```memo-query
kind: [InterfaceElement, MemoPort]
except: TrustBoundary
display: grouped
group_by: component
columns: name, kind, layer, doc
sort: name
empty: "No interfaces or ports defined."
```

### 3.5 Which Element Has Which Failure Mode

```memo-query
select: relationships
kind: hasFailureMode
display: table
columns: source, source.kind, target
sort: source
empty: "No HasFailureMode link defined."
```

### 3.6 Causes and Effects

```memo-query
select: relationships
kind: causes
display: table
columns: source, source.kind, target, target.kind
sort: source
empty: "No Causes link defined."
```

### 3.7 Detection

```memo-query
select: relationships
kind: detectedBy
display: table
columns: source, target
sort: source
empty: "No failure mode is linked to a detection method."
```

---

## 4. Controls and Actions

### 4.1 Risk Controls

```memo-query
kind: RiskControlMeasure
display: table
columns: name, kind, controlKind, implementationKind, implementationStatus, verificationStatus, effectivenessStatus, layer, doc
sort: name
empty: "No risk controls defined."
```

### 4.2 What Each Control Mitigates

```memo-query
select: relationships
kind: mitigates
display: table
columns: source, target, target.kind
sort: source
empty: "No risk control is linked to what it mitigates."
```

### 4.3 Actions

```memo-query
kind: FMEAAction
display: table
columns: name, actionKind, responsible, targetCompletionDate, revisedRpn, doc
sort: name
empty: "No FMEAAction defined."
```

---

## 5. Unmitigated Failures

List each failure mode of Section 3 that is not a target in Section 4.2.

| Failure mode | Why it has no control | Risk after evaluation |
| --- | --- | --- |
| _TBD_ | _TBD_ | _Ref: Hazard Analysis Report_ |

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
