---
id: psur
title: Periodic Safety Update Report
category: Cybersecurity & Post-Market
standard: Regulation (EU) 2017/745
clauses: ["Article 86", "Regulation (EU) 2017/745 §Annex III §1.2"]
required_for: ["CE", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Summary and Document Scope

This Periodic Safety Update Report (PSUR) sums up what post-market surveillance showed about **{{project.product}}** in the reporting period, and whether the benefits still outweigh the risks. Article 86 of the EU MDR requires it for class IIa, IIb and III devices.

State the conclusion first: _unchanged, or changed with the actions taken_.

### 1.1 What Belongs in This Document
- The benefit-risk conclusion, and what changed since the last report.
- The main findings of post-market clinical follow-up.
- Sales volume, the people treated and, where practicable, how often the device is used.
- The analysis of incidents, complaints, trends and literature.
- Preventive and corrective actions, with the reason for each.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **How the data is collected and the limits used** → *Post-Market Surveillance Plan* (`eu-mdr/pms-plan`).
- **Clinical follow-up in detail** → *PMCF Evaluation Report* (`eu-mdr/pmcf-report`).
- **The investigation of one event** → *Nonconformance and CAPA Record* (`iso-13485/capa-record`).

> **Regulatory basis:** Regulation (EU) 2017/745, Article 86. The guidance MDCG 2022-21 describes the content and the format of the report.

---

## 2. Devices and Period

```memo-query
kind: RegulatedDevice
display: table
columns: name, jurisdiction, submissionId, doc
sort: name
empty: "No RegulatedDevice defined."
```

```memo-query
kind: ReleaseRecord
except: [DocumentRevision, SOUPVersion]
display: table
columns: name, partNumber, revision, softwareVersion, releaseDate
sort: name
empty: "No ReleaseRecord defined."
```

| Item | Content |
| --- | --- |
| **Basic UDI-DI, class and certificate** | _TBD_ |
| **Reporting period** | _From / to_ |
| **Previous report** | _Number and date_ |
| **Reason for grouping devices** | _If the report covers more than one_ |
| **Notified body** | _TBD_ |

---

## 3. Sales, Use and Population

| Measure | This period | Previous period | Total | How it was worked out |
| --- | --- | --- | --- | --- |
| **Devices sold or in use** | _TBD_ | _TBD_ | _TBD_ | _TBD_ |
| **Patients treated (estimate)** | _TBD_ | _TBD_ | _TBD_ | _TBD_ |
| **Uses for each device** | _TBD_ | _TBD_ | _TBD_ | _TBD_ |

Compare the people treated with the intended patient population.

```memo-query
kind: IntendedUse
display: table
columns: name, indication, contraindication, patientPopulation, clinicalBenefit, regulatoryClassification
sort: name
empty: "No IntendedUse defined."
```

---

## 4. Safety Data

Give rates as well as counts, with the denominator from Section 3.

| Data | Count | Rate | Previous rate | Assessment |
| --- | --- | --- | --- | --- |
| **Serious incidents** | _TBD_ | _TBD_ | _TBD_ | _TBD_ |
| **Non-serious incidents and complaints** | _TBD_ | _TBD_ | _TBD_ | _TBD_ |
| **Trend reports** | _TBD_ | _TBD_ | _TBD_ | _TBD_ |
| **Field safety corrective actions** | _TBD_ | _—_ | _—_ | _TBD_ |

### 4.1 Findings in the Model

```memo-query
kind: PostMarketSurveillance
display: table
columns: name, dateDetected, trendSummary, riskFileImpact, followUpAction
sort: name
empty: "No PostMarketSurveillance findings defined."
```

### 4.2 Literature, Registers and Similar Devices

| Source | Finding | Meaning for this device |
| --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ |

---

## 5. Clinical Follow-Up

State the main findings of PMCF in this period, or why PMCF does not apply.

```memo-query
kind: ClinicalEvaluation
display: table
columns: name, evaluationStage, clinicalDataSource, conclusion
sort: name
empty: "No ClinicalEvaluation defined."
```

---

## 6. Corrective and Preventive Actions

### 6.1 Corrective

```memo-query
kind: ChangeRequest
where: changeType == "ChangeTypeKind::corrective"
display: table
columns: name, doc, impactAssessment, approvalStatus
sort: name
empty: "No corrective ChangeRequest defined."
```

### 6.2 Preventive

```memo-query
kind: ChangeRequest
where: changeType == "ChangeTypeKind::preventive"
display: table
columns: name, doc, impactAssessment, approvalStatus
sort: name
empty: "No preventive ChangeRequest defined."
```

For each action give the reason, the devices affected, the status, and how it was shown to work.

---

## 7. Benefit-Risk Conclusion

### 7.1 Benefits

```memo-query
kind: Benefit
display: table
columns: name, beneficialOutcome, beneficiary, clinicalSignificance, supportingEvidence
sort: name
empty: "No Benefit defined."
```

### 7.2 Risks

Compare the rates seen with the estimates in the risk file.

```memo-query
kind: Risk
except: CyberRisk
display: table
columns: name, residualSeverityEstimate, residualProbabilityEstimate, residualRiskZone, benefitOutweighsRisk, disclosureLocation
sort: name
empty: "No Risk defined."
```

```memo-query
kind: OverallResidualRiskEvaluation
display: table
columns: name, conclusion, reviewer, doc
sort: name
empty: "No OverallResidualRiskEvaluation defined."
```

### 7.3 Conclusion

| Question | Answer |
| --- | --- |
| **Is any new hazard or side-effect known?** | _TBD_ |
| **Is any estimate in the risk file too low?** | _TBD_ |
| **Do the benefits still outweigh the risks?** | _TBD, with the reason_ |
| **Which documents must change?** | _Risk file, clinical evaluation, labeling, plan_ |

---

## 8. Submission

| Class | What to do |
| --- | --- |
| **III and implantable** | _Submit through EUDAMED to the notified body, which adds its evaluation (Article 86(2))_ |
| **Other IIa and IIb** | _Make available to the notified body, and to authorities on request (Article 86(3))_ |

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
