---
id: syrs
title: System Requirements Specification
category: Needs & Requirements
standard: IEC 60601-1:2005+AMD1:2012+AMD2:2020
clauses: ["4.2", "ISO 13485:2016 §7.3.3", "IEC 62304:2006+AMD1:2015 §5.2", "ISO 14971:2019 §5"]
required_for: ["CE", "FDA_510k", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This System Requirements Specification (SyRS) says what **{{project.product}}** must do as a whole. It turns user needs into requirements that can be tested, and it is the source of the hardware and software requirements.

### 1.1 What Belongs in This Document
- Requirements that the whole device must meet.
- Where each requirement comes from, and how it is verified.
- The elements that satisfy each requirement.
- Performance, environment and safety requirements at system level.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **User needs** → *User Needs Document* (`21cfr820/user-needs`).
- **Hardware requirements** → *Hardware Requirements Specification* (`iec-60601/hrs`).
- **Software requirements** → *Software Requirements Specification* (`iec-62304/srs`).
- **The structure of the system** → *System Architecture Description* (`system/sad`).
- **Risks and their controls** → *Hazard Analysis Report* (`iso-14971/har`).
- **Links from need to test** → *Software Traceability Matrix* (`iec-62304/sw-traceability`).

> **Regulatory basis:** ISO 13485 §7.3.3 asks for design inputs that are complete, unambiguous, able to be verified, and not in conflict with each other. 21 CFR 820.10(c) applies that clause in the USA.

---

## 2. System Requirements Summary

```memo-query
kind: Requirement
where: requirementType == "RequirementTypeKind::system"
display: count
label: Total system requirements
```

---

## 3. System Requirements

```memo-query
kind: Requirement
where: requirementType == "RequirementTypeKind::system"
display: table
columns: name, obligation, safetyClass, doc
sort: name
empty: "No system requirements defined. Add Requirement elements with requirementType = system."
```

> **Authoring guidance:** Write one requirement per entry. Say what the system does and under which conditions, with a limit that a test can check. Do not describe the solution.

### 3.1 Where Each Requirement Comes From

```memo-query
select: relationships
kind: derivesFrom
where: target.requirementType == "RequirementTypeKind::system"
display: table
columns: target, source, source.kind
sort: target
empty: "No system requirement is linked to its source. Add DerivesFrom links."
```

### 3.2 Binding Requirements of All Types

```memo-query
kind: Requirement
where: obligation == "ObligationKind::shall"
display: table
columns: name, requirementType, doc
sort: name
empty: "No requirements carry a `shall` obligation. Set `obligation` on Requirement elements."
```

---

## 4. Requirements Allocation

### 4.1 Elements That Satisfy Each System Requirement

```memo-query
select: relationships
kind: satisfiedBy
where: source.requirementType == "RequirementTypeKind::system"
display: table
columns: source, target, target.kind, target.layer
sort: source
empty: "No system requirements are linked to a satisfying element. Add SatisfiedBy links."
```

### 4.2 Function Allocation

```memo-query
select: relationships
kind: allocatedTo
display: grouped
group_by: target.kind
columns: source, source.kind, target, target.layer
sort: source
empty: "No allocations defined. Add AllocatedTo links."
```

---

## 5. Performance, Environment and Safety

### 5.1 System Performance Requirements

| Property | Limit and tolerance | Condition | Requirement |
| --- | --- | --- | --- |
| Accuracy | _TBD_ | _TBD_ | _TBD_ |
| Response time | _TBD_ | _TBD_ | _TBD_ |
| Capacity or throughput | _TBD_ | _TBD_ | _TBD_ |
| Availability | _TBD_ | _TBD_ | _TBD_ |
| Service life | _TBD_ | _TBD_ | _TBD_ |

### 5.2 Essential Performance

| Performance | Limit between normal and lost | What the device does when it is lost | Requirement |
| --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ |

> **Authoring guidance:** Essential performance is clinical performance, other than basic safety, whose loss gives an unacceptable risk. IEC 60601-1 §4.3 asks you to find it through risk management. If there is none, say why.

### 5.3 Environment

```memo-query
kind: UseEnvironment
display: table
columns: name, doc
sort: name
empty: "No UseEnvironment defined."
```

| Condition | Operation | Transport and storage |
| --- | --- | --- |
| Temperature | _TBD_ | _TBD_ |
| Humidity | _TBD_ | _TBD_ |
| Pressure | _TBD_ | _TBD_ |
| Power supply | _TBD_ | _TBD_ |

### 5.4 System Safety Requirements

Hazards to control:

```memo-query
kind: [Hazard, HazardousSituation]
except: CyberHazard
display: table
columns: name, layer, doc
sort: name
empty: "No hazards defined in the risk model."
```

Risk controls:

```memo-query
kind: RiskControlMeasure
except: CyberMitigation
display: table
columns: name, layer, doc
sort: name
empty: "No risk controls defined."
```

---

## 6. Verification

```memo-query
select: relationships
kind: verifiedBy
where: source.requirementType == "RequirementTypeKind::system"
display: table
columns: source, target, target.kind
sort: source
empty: "No system requirement is linked to a verification case. Add VerifiedBy links."
```

---

## 7. Review of the Requirements

| Topic | Answer |
| --- | --- |
| **Complete, and each traced to a need, a risk or a rule** | _TBD_ |
| **No two requirements in conflict** | _TBD_ |
| **Each one can be verified** | _TBD_ |
| **Open points** | _TBD_ |

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
