---
id: rmp
title: Risk Management Plan
category: Project Management & Planning
disciplines: ["disciplineSafetyRisk"]
standard: ISO 14971:2019
clauses: ["4.4", "4.1", "4.2", "4.3", "7.4", "8", "10"]
required_for: ["CE", "FDA_510k", "FDA_PMA", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Scope

This Risk Management Plan (RMP) sets out the risk management activities for **{{project.product}}**, developed by **{{project.company}}**. It is kept up to date from the first concept until the last device is taken out of use.

### 1.1 What Belongs in This Document
- The device and the life cycle phases the plan covers.
- Who does what, and who has the authority to accept a risk.
- The criteria for accepting a risk, also when its probability cannot be estimated.
- The method and criteria for judging the overall residual risk.
- How risk controls are verified, both in place and effective.
- How information from production and use is collected and reviewed.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **The hazards, estimates and controls** → *Hazard Analysis Report* (`iso-14971/har`).
- **The company's policy for acceptable risk** → a top management document, named in Section 4.
- **The final conclusion** → *Risk Management Report* (`iso-14971/rmr`).
- **Threats, attack paths and how easily they can be exploited** → *Threat Model* (`fda-cybersecurity/threat-model`). The hazards, risks and controls that come from it are part of this risk file.

### 1.3 Intended Use

```memo-query
kind: IntendedUse
display: table
columns: name, indication, contraindication, patientPopulation, clinicalBenefit, regulatoryClassification
sort: name
empty: "No IntendedUse defined."
```

```memo-query
kind: User
display: table
columns: name, userPopulation, intendedQualification, intendedTraining, doc
sort: name
empty: "No User defined."
```

### 1.4 Scope of Risk Management

This plan covers design, development, manufacture, use, post-market surveillance and disposal.

| Item | Covered | Left out, and why |
| --- | --- | --- |
| _Variants and accessories_ | _TBD_ | _TBD_ |
| _Life cycle phases_ | _TBD_ | _TBD_ |

---

## 2. Regulatory Context

| Requirement | Reference | Where it is met |
| --- | --- | --- |
| Risk management process | ISO 14971:2019 §4.1 | _This plan_ |
| Management responsibilities | ISO 14971:2019 §4.2 | _TBD_ |
| Competence | ISO 14971:2019 §4.3 | _Section 3_ |
| Risk management plan | ISO 14971:2019 §4.4 | _This plan_ |
| Risk management file | ISO 14971:2019 §4.5 | _Section 6_ |
| Risk analysis | ISO 14971:2019 §5 | HAR |
| Risk evaluation | ISO 14971:2019 §6 | HAR |
| Risk control | ISO 14971:2019 §7 | HAR |
| Overall residual risk | ISO 14971:2019 §8 | RMR |
| Risk management review | ISO 14971:2019 §9 | RMR |
| Production and post-production | ISO 14971:2019 §10 | _Section 7_ |

> **Authoring guidance for the EU:** The MDR asks for risks to be reduced as far as possible without making the benefit-risk ratio worse (Annex I, Section 2). A criterion that stops at "as low as reasonably practicable" on economic grounds does not meet it.

---

## 3. Risk Management Team

| Role | Name | Responsibilities | Competence and evidence |
| --- | --- | --- | --- |
| Risk Management Lead | | Overall coordination; keeps the file | _TBD_ |
| Clinical Representative | | Severity and clinical effect of each harm | _TBD_ |
| Software Engineer | | Software failure modes and SOUP | _TBD_ |
| Hardware Engineer | | Hardware failure modes | _TBD_ |
| Usability Engineer | | Use errors and foreseeable misuse | _TBD_ |
| Regulatory Affairs | | Regulatory requirements | _TBD_ |
| Quality Engineer | | Process conformity and review | _TBD_ |
| _Person who may accept a risk_ | | _Authority given by management_ | _TBD_ |

---

## 4. Risk Acceptability Criteria

### 4.1 Scales and Matrix

```memo-query
kind: RiskMatrix
display: table
columns: name, severityScaleDefinition, probabilityScaleDefinition, riskLevelMapping, acceptabilityThresholds, zoneActions
sort: name
empty: "No RiskMatrix defined."
```

| Severity | Meaning for this device |
| --- | --- |
| Catastrophic | _TBD_ |
| Critical | _TBD_ |
| Serious | _TBD_ |
| Minor | _TBD_ |
| Negligible | _TBD_ |

| Probability | Range (for each use, hour or device-year) |
| --- | --- |
| Frequent | _TBD_ |
| Probable | _TBD_ |
| Occasional | _TBD_ |
| Remote | _TBD_ |
| Improbable | _TBD_ |
| Incredible | _TBD_ |

### 4.2 Risk Policy and Criteria

| Topic | Criterion |
| --- | --- |
| **Policy it follows** | _Document, revision_ |
| **Individual risk is acceptable when** | _TBD_ |
| **Probability cannot be estimated** | _Judge on severity alone; state the rule. This often applies to software and security_ |
| **Benefit-risk analysis is needed when** | _TBD_ |
| **Overall residual risk: method** | _e.g., all residual risks seen together, compared with similar devices, clinical review_ |
| **Overall residual risk: criterion** | _TBD_ |

Hazards now in the model:

```memo-query
kind: Hazard
display: count
label: Total hazards in model
```

---

## 5. Risk Management Activities

### 5.1 Hazard Identification

Methods: _preliminary hazard analysis, FMEA, fault tree analysis, use-related risk analysis, security threat model_. The result is recorded in the Hazard Analysis Report (HAR).

```memo-query
kind: Hazard
display: table
columns: name, kind, hazardType, severity, layer, doc
sort: name
empty: "No hazards defined. Add Hazard elements to the model."
```

### 5.2 Risk Estimation and Evaluation

```memo-query
kind: HazardousSituation
display: table
columns: name, exposedPersons, operatingCondition, probabilityOfOccurrence, layer, doc
sort: name
empty: "No hazardous situations defined."
```

State where the estimates come from: _field data, tests, literature, standards, expert judgement_.

### 5.3 Risk Control Measures

Choose controls in this order: safe design, then protective measures, then information for safety and training.

```memo-query
kind: RiskControlMeasure
display: table
columns: name, kind, controlKind, implementationKind, implementationStatus, verificationStatus, effectivenessStatus, layer, doc
sort: name
empty: "No risk controls defined."
```

### 5.4 Verification of Risk Controls

| Question | Method | Record |
| --- | --- | --- |
| **Is the control in place?** | _Inspection, test, review_ | _TBD_ |
| **Is it effective?** | _Test under the fault or use condition; usability test_ | _TBD_ |
| **Does it bring a new risk?** | _Review of each control_ | _TBD_ |

### 5.5 Hazards and Their Controls

A hazard in Section 5.1 that is not a target in this table, directly or through its hazardous situations, has no control yet.

```memo-query
select: relationships
kind: mitigates
display: table
columns: source, target, target.kind
sort: source
empty: "No risk control is linked to what it mitigates."
```

---

## 6. Risk Management Documentation

| Document | Purpose | Reference |
| --- | --- | --- |
| Hazard Analysis Report (HAR) | Hazards, estimates and controls | `iso-14971/har` |
| FMEA | Failure modes of parts and software | `iso-14971/fmea` |
| Fault Tree Analysis | Combinations that lead to a top event | `iso-14971/fta` |
| Use-Related Risk Analysis | Use errors | `iec-62366/urra` |
| Risk-Benefit Analysis | Benefits against remaining risks | `iso-14971/risk-benefit` |
| Risk Management Report | Review and overall conclusion | `iso-14971/rmr` |

---

## 7. Production and Post-Production Information

| Source | Who reviews it | How often | What starts a risk review |
| --- | --- | --- | --- |
| _Production nonconformances_ | _TBD_ | _TBD_ | _TBD_ |
| _Complaints and incidents_ | _TBD_ | _TBD_ | _TBD_ |
| _Published reports on similar devices_ | _TBD_ | _TBD_ | _TBD_ |
| _Changes in standards and state of the art_ | _TBD_ | _TBD_ | _TBD_ |

---

## 8. Plan Maintenance

Review this plan:

- at each major design change;
- before each design review gate;
- after a finding from post-market surveillance;
- at least once a year during development.

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
