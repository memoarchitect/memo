---
id: risk-matrix
title: Risk Matrix
category: Risk & Safety
disciplines: ["disciplineSafetyRisk"]
standard: ISO 14971:2019
clauses: ["4.4", "5.5", "6"]
required_for: ["CE", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This document gives the risk scales used for **{{project.product}}** and shows how its risks are spread over them.

### 1.1 What Belongs in This Document
- The matrix, with the meaning of each level and zone.
- The risks before and after control.
- How far risk controls cover the risks.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **The reasons behind the criteria** → *Risk Management Plan* (`iso-14971/rmp`).
- **Each estimate and its basis** → *Hazard Analysis Report* (`iso-14971/har`).

---

## 2. Matrix in Use

```memo-query
kind: RiskMatrix
display: table
columns: name, severityScaleDefinition, probabilityScaleDefinition, riskLevelMapping, acceptabilityThresholds, zoneActions
sort: name
empty: "No RiskMatrix defined."
```

---

## 3. Risks on the Matrix

### 3.1 Before Control

```memo-query
kind: Risk
except: [CyberRisk, ResidualRisk]
display: matrix
row_kind: probabilityEstimate
col_kind: severityEstimate
empty: "No Risk defined."
```

### 3.2 After Control

```memo-query
kind: Risk
except: CyberRisk
display: matrix
row_kind: residualProbabilityEstimate
col_kind: residualSeverityEstimate
empty: "No Risk defined."
```

### 3.3 Decision for Each Risk

```memo-query
kind: Risk
except: CyberRisk
display: table
columns: name, probabilityEstimate, severityEstimate, riskLevel, acceptability, estimationBasis
sort: name
empty: "No Risk defined."
```

```memo-query
kind: Risk
except: CyberRisk
display: table
columns: name, residualProbabilityEstimate, residualSeverityEstimate, residualRiskZone, reducedAsFarAsPossible, benefitOutweighsRisk
sort: name
empty: "No Risk defined."
```

---

## 4. Risk Elements

### 4.1 Hazards by Layer

```memo-query
kind: Hazard
except: CyberHazard
display: matrix
row_kind: kind
col_kind: layer
empty: "No hazards defined."
```

### 4.2 Hazards, Situations and Harms by Layer

```memo-query
kind: [Hazard, HazardousSituation, Harm]
except: CyberHazard
display: grouped
group_by: layer
columns: name, kind, doc
empty: "No risk elements defined."
```

---

## 5. Risk Control Coverage

```memo-query
kind: RiskControlMeasure
except: CyberMitigation
display: table
columns: name, controlKind, implementationKind, implementationStatus, verificationStatus, effectivenessStatus, layer, doc
sort: name
empty: "No risk controls defined."
```

```memo-query
select: relationships
kind: reducedBy
display: table
columns: source, target
sort: source
empty: "No risk is linked to a control that reduces it."
```

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
