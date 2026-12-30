---
id: har
title: Hazard Analysis Report
category: Risk & Safety
disciplines: ["disciplineSafetyRisk"]
document_kind: riskRecord
standard: ISO 14971:2019
clauses: ["5", "6", "7"]
required_for: ["CE", "FDA_510k", "FDA_PMA", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This Hazard Analysis Report (HAR) records the hazards of **{{project.product}}**, the situations and harms they can lead to, the risk of each, and the measures that control it.

### 1.1 What Belongs in This Document
- Characteristics that affect safety, and foreseeable misuse.
- Hazards in normal use and in fault conditions.
- The chain from hazard to hazardous situation to harm.
- The estimate and evaluation of each risk, before and after control.
- The controls, and how each was verified.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Scales and acceptance criteria** → *Risk Management Plan* (`iso-14971/rmp`).
- **Failure modes of single parts** → *FMEA* (`iso-14971/fmea`).
- **Threats and attack paths** → *Threat Model* (`fda-cybersecurity/threat-model`). The hazards, risks and controls that come from it are listed here with the others.
- **Use errors in detail** → *Use-Related Risk Analysis* (`iec-62366/urra`).
- **The overall conclusion** → *Risk Management Report* (`iso-14971/rmr`).

---

## 2. Hazard Summary

```memo-query
kind: Hazard
display: count
label: Total hazards identified
```

```memo-query
kind: HazardousSituation
display: count
label: Hazardous situations
```

```memo-query
kind: Risk
except: ResidualRisk
display: count
label: Risks estimated
```

```memo-query
kind: RiskControlMeasure
display: count
label: Risk control measures
```

---

## 3. Hazard Identification

### 3.1 Safety-Related Characteristics

```memo-query
kind: SafetyRelatedCharacteristic
display: table
columns: name, characteristic, safetyImpact, normalUseRelevant, faultConditionRelevant, limits
sort: name
empty: "No SafetyRelatedCharacteristic defined."
```

### 3.2 Foreseeable Misuse

```memo-query
kind: ReasonablyForeseeableMisuse
display: table
columns: name, misuseContext, foreseeableBasis, doc
sort: name
empty: "No ReasonablyForeseeableMisuse defined."
```

### 3.3 Energy Hazards

```memo-query
kind: Hazard
where: hazardType == "HazardTypeKind::energyExposure"
display: table
columns: name, energyOrAgent, severity, doc, layer
sort: name
empty: "No energy hazards identified."
```

### 3.4 Biological Hazards

```memo-query
kind: Hazard
where: hazardType == "HazardTypeKind::biologicalContamination"
display: table
columns: name, energyOrAgent, severity, doc, layer
sort: name
empty: "No biological hazards identified."
```

### 3.5 All Hazards

```memo-query
kind: Hazard
display: table
columns: name, kind, hazardType, severity, layer, doc
sort: name
empty: "No hazards defined. Add Hazard elements to the model."
```

The same hazards, by layer of the model:

```memo-query
kind: Hazard
display: grouped
group_by: layer
columns: name, doc
sort: name
empty: "No hazards defined. Add Hazard elements to the model."
```

### 3.6 Completeness of the Search

| Hazard group | Considered? | Result or reason it does not apply |
| --- | --- | --- |
| _Electrical, mechanical, thermal, radiation, acoustic_ | _TBD_ | _TBD_ |
| _Biological and chemical_ | _TBD_ | _TBD_ |
| _Wrong, late or missing information or function_ | _TBD_ | _TBD_ |
| _Use error and misuse_ | _TBD_ | _TBD_ |
| _Security breach_ | _TBD_ | _TBD_ |
| _Surroundings and other equipment_ | _TBD_ | _TBD_ |

---

## 4. Hazardous Situations

```memo-query
kind: HazardousSituation
display: table
columns: name, exposedPersons, operatingCondition, probabilityOfOccurrence, layer, doc
sort: name
empty: "No hazardous situations defined. Add HazardousSituation elements."
```

### 4.1 From Hazard to Hazardous Situation

```memo-query
select: relationships
kind: tracesRisk
display: table
columns: source, source.kind, target, target.kind
sort: source
empty: "No TracesRisk link defined."
```

---

## 5. Risk Estimation

### 5.1 Harms

```memo-query
kind: Harm
display: table
columns: name, severity, clinicalImpact, reversibility, layer, doc
sort: name
empty: "No harm elements defined. Add Harm elements linked to HazardousSituation."
```

### 5.2 From Hazardous Situation to Harm

```memo-query
select: relationships
kind: leadsToHarm
display: table
columns: source, target
sort: source
empty: "No hazardous situation is linked to a harm."
```

### 5.3 Initial Risk

The risk before the controls of Section 6.

```memo-query
kind: Risk
except: ResidualRisk
display: table
columns: name, kind, probabilityEstimate, severityEstimate, riskLevel, acceptability, estimationBasis
sort: name
empty: "No Risk defined."
```

> **Authoring guidance:** The probability of an attack can seldom be estimated. For a cybersecurity risk without one, apply the rule of the Risk Management Plan for a probability that cannot be estimated, and refer to the exploitability in the Threat Model.

### 5.4 What Each Risk Was Estimated For

```memo-query
select: relationships
kind: estimatedFor
display: table
columns: source, target, target.kind
sort: source
empty: "No risk is linked to a hazardous situation or harm."
```

---

## 6. Risk Control Measures

### 6.1 Inherent Safety by Design

```memo-query
kind: RiskControlMeasure
where: controlKind == "RiskControlKind::inherentSafeDesign"
display: table
columns: name, implementationKind, verificationStatus, layer, doc
sort: name
empty: "No inherent safety controls."
```

### 6.2 Protective Measures

```memo-query
kind: RiskControlMeasure
where: controlKind == "RiskControlKind::protectiveMeasure"
display: table
columns: name, implementationKind, verificationStatus, layer, doc
sort: name
empty: "No protective measures."
```

### 6.3 Information for Safety

```memo-query
kind: RiskControlMeasure
where: controlKind == "RiskControlKind::informationForSafety"
display: table
columns: name, implementationKind, verificationStatus, layer, doc
sort: name
empty: "No information-for-safety controls."
```

> **Authoring guidance:** For a risk controlled only by information, say why design and protective measures were not practicable.

### 6.4 All Controls and Their Verification

This table also holds alarms, interlocks, monitoring and plausibility checks.

```memo-query
kind: RiskControlMeasure
display: table
columns: name, kind, controlKind, implementationKind, implementationStatus, verificationStatus, effectivenessStatus, layer, doc
sort: name
empty: "No risk controls defined. Add RiskControlMeasure elements."
```

### 6.5 What Each Control Mitigates

```memo-query
select: relationships
kind: mitigates
display: table
columns: source, target, target.kind
sort: source
empty: "No risk control is linked to what it mitigates."
```

### 6.6 New Risks Brought by Controls

```memo-query
kind: RiskControlMeasure
where: introducesNewRisk == true
display: table
columns: name, doc
sort: name
empty: "No control is marked as bringing a new risk."
```

---

## 7. Residual Risk Evaluation

### 7.1 Risk After Control

```memo-query
kind: Risk
display: table
columns: name, kind, residualProbabilityEstimate, residualSeverityEstimate, residualRiskZone, reducedAsFarAsPossible, benefitOutweighsRisk
sort: name
empty: "No Risk defined."
```

### 7.2 Which Control Reduced Which Risk

```memo-query
select: relationships
kind: reducedBy
display: table
columns: source, target
sort: source
empty: "No risk is linked to a control that reduces it."
```

### 7.3 Hazards to Check Against the Tables Above

Each hazard must have a risk, a decision and, where needed, a control.

```memo-query
kind: Hazard
display: table
columns: name, kind, layer, doc
sort: name
empty: "No hazards defined."
```

---

## 8. Benefit-Risk Analysis

| Risk not acceptable by the plan's criteria | Can it be reduced further? | Benefit-risk result |
| --- | --- | --- |
| _TBD_ | _TBD_ | _Ref: Risk-Benefit Analysis_ |

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
