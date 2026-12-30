---
id: srs
title: Software Requirements Specification
category: Needs & Requirements
standard: IEC 62304:2006+AMD1:2015
clauses: ["5.2", "5.2.1", "5.2.2", "5.2.3", "5.2.4", "5.2.5", "5.2.6"]
required_for: ["CE", "FDA_510k", "FDA_PMA", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This Software Requirements Specification (SRS) states what the software of **{{project.product}}** must do.

A requirement is a software requirement when its `requirementType` says so. Its name, folder or layer does not decide it.

### 1.1 What Belongs in This Document
- Software functions, inputs, outputs, limits and timing.
- Requirements for alarms, messages, data, installation, networks and user maintenance.
- Risk controls that software carries out.
- Requirements on SOUP.
- What each requirement comes from, and the test that verifies it.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **System requirements** → *System Requirements Specification* (`system/syrs`).
- **Software structure and interfaces between items** → *Software Architecture Description* (`iec-62304/sad`).
- **Algorithms and unit design** → *Software Component and Sub-system Design Specification* (`iec-62304/detailed-design`).
- **Test methods and results** → *Software System Test Plan* (`iec-62304/system-test`).
- **Threats and their scores** → *Cybersecurity Threat Model* (`fda-cybersecurity/threat-model`).

> **Regulatory basis:** IEC 62304 §5.2. FDA's guidance on device software functions (2023), section VI.D, recommends an SRS at both documentation levels, with enough information to trace it to the risk management file, the design and the tests.

---

## 2. Requirements Summary

```memo-query
kind: Requirement
where: requirementType == "RequirementTypeKind::software"
display: count
label: Total software requirements
```

```memo-query
kind: Requirement
where: requirementType == "RequirementTypeKind::system"
display: count
label: System requirements
```

---

## 3. Software Requirements

### 3.1 All Software Requirements

```memo-query
kind: Requirement
where: requirementType == "RequirementTypeKind::software"
display: table
columns: name, requirementType, safetyClass, obligation, acceptanceCriteria, doc
sort: name
empty: "No software requirements defined. Add Requirement elements with requirementType = software."
```

> **Authoring guidance:** A requirement is ready when it can be tested, does not contradict another one, and can be traced to its source. State one behaviour per requirement, with values and tolerances. Write what the software does when an input is missing, late or out of range.

### 3.2 Binding Requirements

Requirements of every type that carry a `shall` obligation:

```memo-query
kind: Requirement
where: obligation == "ObligationKind::shall"
display: table
columns: name, requirementType, safetyClass, doc
sort: name
empty: "No requirements carry a `shall` obligation. Set `obligation` on Requirement elements."
```

### 3.3 Interfaces of the Software

```memo-query
kind: [SoftwarePort, SoftwareDataPort, SoftwareEventPort, SoftwareEventDataPort, ComponentExchange]
display: grouped
group_by: component
columns: name, kind, layer, doc
sort: kind
empty: "No software ports or component exchanges defined."
```

Requirements linked to a port:

```memo-query
select: relationships
kind: satisfiedBy
where: target.kind is MemoPort
display: table
columns: source, source.doc, target, target.kind
sort: source
empty: "No requirement is linked to a software port. Add SatisfiedBy links."
```

---

## 4. System Requirements

```memo-query
kind: Requirement
where: requirementType == "RequirementTypeKind::system"
display: table
columns: name, requirementType, safetyClass, doc
sort: name
empty: "No system requirements defined."
```

### 4.1 What Each Software Requirement Comes From

```memo-query
select: relationships
kind: derivesFrom
where: target.requirementType == "RequirementTypeKind::software"
display: table
columns: target, source, source.kind
sort: target
empty: "No software requirement is linked to its source. Add DerivesFrom links."
```

---

## 5. Requirements by Subject

Say for each subject which requirements cover it. Where none is needed, say why.

| Subject | Requirements, or why none |
| --- | --- |
| Functions and capability, including timing and memory | _TBD_ |
| Inputs and outputs, with ranges and units | _TBD_ |
| Interfaces to other systems | _TBD_ |
| Alarms, warnings and messages | _TBD_ |
| Data definition, storage and loss | _TBD_ |
| User interface | _TBD_ |
| Installation and acceptance at the site | _TBD_ |
| Operation and maintenance | _TBD_ |
| Networks: loss of connection, time-outs, access | _TBD_ |
| Security | _TBD_ |
| Laws and regulations | _TBD_ |

### 5.1 Safety Requirements

Hazards of the device:

```memo-query
kind: Hazard
except: CyberHazard
display: table
columns: name, layer, severity, doc
sort: name
empty: "No hazards defined in the risk model."
```

Risk controls that software carries out:

```memo-query
kind: RiskControlMeasure
except: CyberMitigation
where: implementationKind == "RiskControlImplementationKind::softwareDesign"
display: table
columns: name, controlKind, verificationStatus, doc
sort: name
empty: "No risk control is implemented in software."
```

> **Authoring guidance:** Each risk control in software needs a software requirement. When requirements change, check the risk analysis again.

### 5.2 Security Requirements

```memo-query
kind: SecurityRequirement
display: table
columns: name, securityObjective, layer, doc
sort: name
empty: "No security requirements defined."
```

---

## 6. SOUP

SOUP that the software items depend on:

```memo-query
kind: [SoftwareSystem, SoftwareComponent, SoftwareModule]
traverse: outgoing dependsOnSoup
display: table
columns: name, kind, layer, doc
sort: name
empty: "No SOUP identified. Add DependsOnSoup links from software items to the SOUP they depend on."
```

What each SOUP item must do is in the *SOUP Specification* (`iec-62304/soup-specification`).

---

## 7. Requirements Traceability

### 7.1 Tests of Each Requirement

```memo-query
select: relationships
kind: verifiedBy
where: source.requirementType == "RequirementTypeKind::software"
display: table
columns: source, target, target.kind
sort: source
empty: "No software requirement is linked to a verification case."
```

Verification cases reached from the software requirements:

```memo-query
kind: Requirement
where: requirementType == "RequirementTypeKind::software"
traverse: outgoing verifiedBy
display: table
columns: name, kind, layer, doc
sort: name
empty: "No software requirements are linked to a verification case. Add VerifiedBy links."
```

---

## 8. Review of the Requirements

| Check | Result | Reviewer and date |
| --- | --- | --- |
| System requirements and risk controls are covered | _TBD_ | _TBD_ |
| No requirement contradicts another | _TBD_ | _TBD_ |
| Each requirement is clear and can be tested | _TBD_ | _TBD_ |
| Each requirement has its own identifier | _TBD_ | _TBD_ |
| Each requirement is traced to its source | _TBD_ | _TBD_ |

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
