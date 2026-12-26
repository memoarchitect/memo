---
id: rmr
title: Risk Management Report
category: Risk & Safety
disciplines: ["disciplineSafetyRisk"]
standard: ISO 14971:2019
clauses: ["9", "7.6", "8"]
required_for: ["CE", "FDA_510k", "FDA_PMA", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This Risk Management Report (RMR) records the review of risk management for **{{project.product}}** before release: whether the plan was carried out, whether the overall residual risk is acceptable, and whether the methods for production and post-production information are in place.

### 1.1 What Belongs in This Document
- The check of the plan against what was done.
- The check that every hazardous situation was considered.
- The evaluation of all residual risks together.
- The conclusion, and who made it.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Each hazard, estimate and control** → *Hazard Analysis Report* (`iso-14971/har`).
- **Weighing of single risks** → *Risk-Benefit Analysis* (`iso-14971/risk-benefit`).
- **Field data after release** → *Periodic Safety Update Report* (`eu-mdr/psur`).

---

## 2. Summary Statistics

```memo-query
kind: Hazard
except: CyberHazard
display: count
label: Total hazards identified
```

```memo-query
kind: HazardousSituation
display: count
label: Hazardous situations analyzed
```

```memo-query
kind: Risk
except: [CyberRisk, ResidualRisk]
display: count
label: Risks estimated
```

```memo-query
kind: RiskControlMeasure
except: CyberMitigation
display: count
label: Risk control measures defined
```

### 2.1 Release Covered

```memo-query
kind: ReleaseRecord
except: [DocumentRevision, SOUPVersion]
display: table
columns: name, partNumber, revision, softwareVersion, releaseDate
sort: name
empty: "No ReleaseRecord defined."
```

---

## 3. Risk Management Plan Compliance

| Activity | Status | Reference |
| --- | --- | --- |
| Hazard identification | | HAR |
| Risk estimation | | HAR |
| Risk evaluation | | HAR |
| Risk controls in place and effective | | HAR, V&V Report |
| New risks from controls considered | | HAR |
| Residual risk evaluation | | HAR |
| Overall residual risk | | This document |
| Production and post-production methods in place | | Post-Market Surveillance Plan |

| Deviation from the plan | Reason | Effect |
| --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ |

### 3.1 Status of the Controls

```memo-query
kind: RiskControlMeasure
except: CyberMitigation
display: table
columns: name, controlKind, implementationKind, implementationStatus, verificationStatus, effectivenessStatus, layer, doc
sort: name
empty: "No risk controls defined."
```

---

## 4. Overall Residual Risk Evaluation

### 4.1 Risks After Control

```memo-query
kind: Risk
except: CyberRisk
display: table
columns: name, residualProbabilityEstimate, residualSeverityEstimate, residualRiskZone, reducedAsFarAsPossible, benefitOutweighsRisk
sort: name
empty: "No Risk defined."
```

### 4.2 Hazards Considered

```memo-query
kind: Hazard
except: CyberHazard
display: table
columns: name, layer, doc
sort: name
empty: "No hazards defined."
```

### 4.3 Evaluation

```memo-query
kind: OverallResidualRiskEvaluation
display: table
columns: name, conclusion, reviewer, doc
sort: name
empty: "No OverallResidualRiskEvaluation defined."
```

Judge all residual risks together, by the method in the plan. Many small risks, or several risks for the same patient, can add up to one that is not acceptable.

| Question | Answer |
| --- | --- |
| **Do risks combine or share a cause?** | _TBD_ |
| **How does the device compare with similar devices?** | _TBD_ |
| **What did the clinical reviewer conclude?** | _TBD_ |

### 4.4 Overall Residual Risk Conclusion

_State whether the overall residual risk is acceptable against the criteria of the plan, and why._

### 4.5 Significant Residual Risks to Disclose

```memo-query
kind: Risk
except: CyberRisk
where: discloseToUser == true
display: table
columns: name, doc, residualRiskZone, disclosureLocation
sort: name
empty: "No risk marked for disclosure to the user."
```

---

## 5. Benefit-Risk Statement

```memo-query
kind: Benefit
display: table
columns: name, beneficialOutcome, beneficiary, clinicalSignificance, supportingEvidence
sort: name
empty: "No Benefit defined."
```

_State whether the benefits outweigh the residual risks for the intended use, and name the evidence._

---

## 6. Production and Post-Production Information

| Question | Answer |
| --- | --- |
| **Are the methods for collecting and reviewing it ready?** | _Ref: Post-Market Surveillance Plan_ |
| **Who reviews it, and how often?** | _TBD_ |

---

## 7. Decision

| Decision | By | Authority | Date |
| --- | --- | --- | --- |
| _Risk management is complete for release, or open points remain_ | _TBD_ | _TBD_ | _TBD_ |

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
