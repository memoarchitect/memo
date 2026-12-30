---
id: sw-traceability
title: Software Traceability Matrix
category: Verification & Validation
standard: IEC 62304:2006+AMD1:2015
clauses: ["5.1.1", "5.2.6", "5.7.4", "7.3.3", "8.2.4"]
required_for: ["CE", "FDA_510k", "FDA_PMA", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This matrix shows how the requirements of **{{project.product}}** lead to software requirements, design and tests, and which risk controls the software carries out.

### 1.1 What Belongs in This Document
- Links from system requirements to software requirements.
- Links from software requirements to design and to tests.
- Links from risk controls to what they mitigate.
- Gaps, with the reason or the action for each.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **The text of the requirements** → *Software Requirements Specification* (`iec-62304/srs`).
- **Test steps and results** → *Software System Test Plan* (`iec-62304/system-test`).
- **Traceability of the whole device** → *Verification and Validation Report* (`21cfr820/vv-report`).
- **Traceability to standards** → *Standards Traceability Matrix* (`system/standards-traceability`).

> **Regulatory basis:** IEC 62304 §5.1.1 plans traceability between system requirements, software requirements, tests and risk controls in software. Clause 7.3.3 traces hazards to causes, controls and their verification.

---

## 2. Traceability Summary

```memo-query
kind: Requirement
where: requirementType == "RequirementTypeKind::system"
display: count
label: System requirements
```

```memo-query
kind: Requirement
where: requirementType == "RequirementTypeKind::software"
display: count
label: Software requirements
```

```memo-query
kind: VerificationCase
display: count
label: Verification cases
```

---

## 3. System Requirements to Software Requirements

```memo-query
select: relationships
kind: derivesFrom
where: target.requirementType == "RequirementTypeKind::software"
display: table
columns: target, source, source.kind
sort: target
empty: "No software requirement is linked to its source. Add DerivesFrom links."
```

### 3.1 System Requirements

```memo-query
kind: Requirement
where: requirementType == "RequirementTypeKind::system"
display: table
columns: name, layer, doc
sort: name
empty: "No system requirements defined."
```

---

## 4. Software Requirements

```memo-query
kind: Requirement
where: requirementType == "RequirementTypeKind::software"
display: table
columns: name, safetyClass, layer, doc
sort: name
empty: "No software requirements defined."
```

---

## 5. Software Requirements to Design

```memo-query
select: relationships
kind: satisfiedBy
where: source.requirementType == "RequirementTypeKind::software"
display: table
columns: source, target, target.kind
sort: source
empty: "No software requirement is linked to an element that satisfies it."
```

### 5.1 Software Items

```memo-query
kind: [SoftwareSystem, SoftwareComponent, SoftwareModule]
display: table
columns: name, kind, safetyClass, layer, doc
sort: name
empty: "No software items defined."
```

---

## 6. Software Requirements to Tests

```memo-query
select: relationships
kind: verifiedBy
where: source.requirementType == "RequirementTypeKind::software"
display: table
columns: source, target, target.kind
sort: source
empty: "No software requirement is linked to a verification case."
```

### 6.1 Verification Cases

```memo-query
kind: VerificationCase
display: table
columns: name, testLevel, layer, doc
sort: name
empty: "No verification cases defined."
```

### 6.2 Results

```memo-query
kind: TestRun
display: table
columns: name, verdict, softwareVersion, executedAt
sort: name
empty: "No TestRun defined."
```

---

## 7. Hazards to Software Risk Controls

```memo-query
select: relationships
kind: mitigates
display: table
columns: source, target, target.kind
sort: source
empty: "No risk control is linked to what it mitigates."
```

Risk controls that software carries out:

```memo-query
kind: RiskControlMeasure
except: CyberMitigation
where: implementationKind == "RiskControlImplementationKind::softwareDesign"
display: table
columns: name, controlKind, verificationStatus, effectivenessStatus, doc
sort: name
empty: "No risk control is implemented in software."
```

Failure modes of software items:

```memo-query
select: relationships
kind: hasFailureMode
where: source.kind is SoftwareElement
display: table
columns: source, source.kind, target, target.doc
sort: source
empty: "No failure mode is linked to a software item."
```

---

## 8. Gaps

Compare sections 4, 5 and 6. List each requirement that has no source, no design element or no test, and each software item that no requirement asks for.

| Item | What is missing | Reason or action | Responsible |
| --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ |

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
