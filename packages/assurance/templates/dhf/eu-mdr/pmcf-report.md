---
id: pmcf-report
title: Post-Market Clinical Follow-up Evaluation Report
category: Reports & Studies
standard: Regulation (EU) 2017/745
clauses: ["Annex XIV Part B", "Article 61", "ISO 14971:2019 §10"]
required_for: ["CE", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Summary and Document Scope

This report gives the results of the *PMCF Plan* for **{{project.product}}** and what they change. EU MDR Annex XIV Section 7 makes it part of the clinical evaluation report and the technical documentation. The European Commission publishes a template with the same purpose, MDCG 2020-8.

| Item | Value |
| --- | --- |
| **Plan and version** | _TBD_ |
| **Period covered** | _From / to_ |
| **Conclusion** | _No change / changes needed (see Section 6)_ |

### 1.1 What Belongs in This Document
- What was done against the plan, and what was not.
- The results of each activity, with their limits.
- The effect on the clinical evaluation, the risk file and the labeling.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Methods and reasons for them** → *PMCF Plan* (`eu-mdr/pmcf-plan`).
- **Sales, complaints and incident trends** → *Periodic Safety Update Report* (`eu-mdr/psur`).
- **The full clinical evidence** → *Clinical Evaluation Report* (`eu-mdr/cer`).

---

## 2. Releases Covered

```memo-query
kind: ReleaseRecord
except: [DocumentRevision, SOUPVersion]
display: table
columns: name, partNumber, revision, softwareVersion, releaseDate
sort: name
empty: "No ReleaseRecord defined."
```

---

## 3. Activities: Planned and Done

| ID | Planned | Done | Difference and reason |
| --- | --- | --- | --- |
| _PMCF-01_ | _TBD_ | _TBD_ | _TBD_ |

---

## 4. Results

| ID | Data collected (n, follow-up time) | Result | Acceptance value | Met | Limits of the data |
| --- | --- | --- | --- | --- | --- |
| _PMCF-01_ | _TBD_ | _TBD_ | _TBD_ | _Yes / No / Unclear_ | _TBD_ |

### 4.1 Surveillance Findings in the Model

```memo-query
kind: PostMarketSurveillance
display: table
columns: name, dateDetected, trendSummary, riskFileImpact, followUpAction
sort: name
empty: "No PostMarketSurveillance findings defined."
```

### 4.2 Similar Devices

Summarize new data on equivalent or similar devices, and whether the state of the art has moved.

---

## 5. Answers to the Objectives

Answer each question in Section 3 of the plan. "Not yet known" is a valid answer if it has a date and an activity.

| Question | Answer | Evidence |
| --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ |

---

## 6. Effect on Other Documents

| Document | Change needed | Owner and date |
| --- | --- | --- |
| **Clinical Evaluation Report** | _TBD_ | _TBD_ |
| **Risk management file** | _New hazards, changed rates, or none_ | _TBD_ |
| **Instructions for Use and label** | _TBD_ | _TBD_ |
| **PMCF Plan** | _TBD_ | _TBD_ |
| **Corrective or preventive action** | _Record ID, or none_ | _TBD_ |

### 6.1 Remaining Risks to Compare With

```memo-query
kind: Risk
except: CyberRisk
display: table
columns: name, residualSeverityEstimate, residualProbabilityEstimate, residualRiskZone, benefitOutweighsRisk, disclosureLocation
sort: name
empty: "No Risk defined."
```

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
