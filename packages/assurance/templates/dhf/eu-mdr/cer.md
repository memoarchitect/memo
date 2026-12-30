---
id: cer
title: Clinical Evaluation Report
category: Reports & Studies
standard: Regulation (EU) 2017/745
clauses: ["Article 61", "Annex XIV Part A", "Regulation (EU) 2017/745 §Annex II §6.1", "ISO 14971:2019 §8"]
required_for: ["CE", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Summary and Document Scope

This Clinical Evaluation Report (CER) records the clinical data for **{{project.product}}**, how it was appraised, and what it shows. EU MDR Article 61(12) and Annex XIV Section 4 require it as part of the technical documentation.

State in one paragraph: the device, the evidence it rests on, the benefit-risk conclusion, and the open questions passed to follow-up.

### 1.1 What Belongs in This Document
- The searches as they were run, with the results and the excluded sources.
- The appraisal and analysis of every source, favorable or not.
- The evidence for equivalence, where it is claimed.
- The conclusion for each requirement and each claimed benefit, and what is still unknown.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Methods and acceptance values, fixed in advance** → *Clinical Evaluation Plan* (`eu-mdr/cep`).
- **Full results of one clinical investigation** → *Clinical Study Report* (`system/clinical-study-report`).
- **Bench and laboratory results** → *Non-Clinical Bench Performance Test Report* (`system/bench-test-report`).
- **Follow-up results in detail** → *PMCF Evaluation Report* (`eu-mdr/pmcf-report`), which becomes part of this report.

---

## 2. Device Under Evaluation

### 2.1 Intended Purpose and Claims

```memo-query
kind: IntendedUse
display: table
columns: name, indication, contraindication, patientPopulation, clinicalBenefit, regulatoryClassification
sort: name
empty: "No IntendedUse defined."
```

### 2.2 Releases Covered

```memo-query
kind: ReleaseRecord
except: [DocumentRevision, SOUPVersion]
display: table
columns: name, partNumber, revision, softwareVersion, releaseDate
sort: name
empty: "No ReleaseRecord defined."
```

Say which releases and variants the data was collected on, and why it holds for the others.

---

## 3. State of the Art

Summarize the condition, its course without treatment, the current options, and their benefits and risks. Give the source of each value. End with the acceptance values that the plan took from it.

---

## 4. Data Identified

### 4.1 Search Results

| Source | Date searched | Found | Excluded (reason) | Kept |
| --- | --- | --- | --- | --- |
| _TBD_ | _TBD_ | _n_ | _n (reasons)_ | _n_ |

### 4.2 Deviations from the Plan

List each change to the search or the criteria, when it was made, and whether the results were known at that time.

### 4.3 Equivalent Device (If Claimed)

| Characteristic | This device | Other device | Difference | Why it does not matter clinically |
| --- | --- | --- | --- | --- |
| _Technical_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ |
| _Biological_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ |
| _Clinical_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ |

---

## 5. Appraisal

| Source | Design and size | Relevance to this device | Quality of method | Weight given | Main limits |
| --- | --- | --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ |

---

## 6. Analysis

### 6.1 Performance and Clinical Benefit

```memo-query
kind: Benefit
display: table
columns: name, beneficialOutcome, beneficiary, clinicalSignificance, supportingEvidence
sort: name
empty: "No Benefit defined."
```

| Benefit | Result (with confidence interval) | Acceptance value (from the plan) | Met | Sources |
| --- | --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _Yes / No / Unclear_ | _TBD_ |

### 6.2 Safety: Remaining Risks

Compare the rates seen in the data with the estimates in the risk file. Where they differ, update the risk file and say so here.

```memo-query
kind: Risk
except: CyberRisk
display: table
columns: name, residualSeverityEstimate, residualProbabilityEstimate, residualRiskZone, benefitOutweighsRisk, disclosureLocation
sort: name
empty: "No Risk defined."
```

### 6.3 Side-Effects and Use Problems

List each side-effect with its rate, and each use error seen in the data. Check that the *Instructions for Use* states them.

### 6.4 Post-Market Data

```memo-query
kind: PostMarketSurveillance
display: table
columns: name, dateDetected, trendSummary, riskFileImpact, followUpAction
sort: name
empty: "No PostMarketSurveillance findings defined."
```

---

## 7. Conclusions

| Requirement (Annex I) | Evidence | Conclusion | What remains unknown |
| --- | --- | --- | --- |
| _1 and 8 (benefit-risk, side-effects)_ | _TBD_ | _TBD_ | _TBD_ |

- **Benefit-risk:** State the conclusion for each indication separately. Evidence for one does not carry over to another.
- **Labeling and claims:** Confirm that every claim in the labeling and in promotional material is supported here.
- **Gaps:** Give each open question an owner and an activity in the *PMCF Plan*.
- **Next update:** Date, and the events that would bring it forward. For class III and implantable devices, Article 61(11) asks for the follow-up report to be updated at least once a year.

### 7.1 Clinical Evaluations in the Model

```memo-query
kind: ClinicalEvaluation
display: table
columns: name, evaluationStage, clinicalDataSource, conclusion
sort: name
empty: "No ClinicalEvaluation defined."
```

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
