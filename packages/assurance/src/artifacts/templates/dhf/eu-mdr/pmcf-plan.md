---
id: pmcf-plan
title: Post-Market Clinical Follow-up Plan
category: Reports & Studies
standard: Regulation (EU) 2017/745
clauses: ["Annex XIV Part B", "Article 61", "Regulation (EU) 2017/745 §Annex III §1.1", "ISO 14971:2019 §10"]
required_for: ["CE", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This Post-Market Clinical Follow-up (PMCF) Plan says how clinical data on **{{project.product}}** is actively collected and judged after CE marking. It covers EU MDR Annex XIV Part B and is part of the post-market surveillance plan. The European Commission publishes a template with the same purpose, MDCG 2020-7.

If no follow-up is planned, replace Sections 3 to 6 with the justification that Annex III Section 1.1(b) asks for.

### 1.1 What Belongs in This Document
- The open clinical questions, and the activity that answers each one.
- General methods (user feedback, literature) and specific ones (registers, studies), with the reason for each choice.
- A schedule with dates for analysis and reporting.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Complaints, trends and incident reporting** → *Post-Market Surveillance Plan* (`eu-mdr/pms-plan`).
- **Results** → *PMCF Evaluation Report* (`eu-mdr/pmcf-report`).
- **The full protocol of a follow-up study** → *Clinical Study Protocol* (`system/clinical-study-protocol`).

---

## 2. Device and Existing Evidence

```memo-query
kind: IntendedUse
display: table
columns: name, indication, contraindication, patientPopulation, clinicalBenefit, regulatoryClassification
sort: name
empty: "No IntendedUse defined."
```

| Reference | Document and version | Relevant sections |
| --- | --- | --- |
| **Clinical Evaluation Report** | _TBD_ | _Open questions, Section 7_ |
| **Risk Management Report** | _TBD_ | _Remaining risks to confirm_ |
| **Standards, common specifications and guidance used** | _TBD_ | _TBD_ |

---

## 3. Objectives

Every plan covers the five aims of Annex XIV Section 6.1. Write each as a question that data can answer.

| Aim | Question for this device | Data that would answer it |
| --- | --- | --- |
| **Safety and performance over the expected lifetime** | _TBD_ | _TBD_ |
| **Known side-effects and contra-indications, and unknown ones** | _TBD_ | _TBD_ |
| **New risks** | _TBD_ | _TBD_ |
| **Benefit-risk ratio still acceptable** | _TBD_ | _TBD_ |
| **Misuse and use outside the intended purpose** | _TBD_ | _TBD_ |

### 3.1 Benefits to Confirm

```memo-query
kind: Benefit
display: table
columns: name, beneficialOutcome, beneficiary, clinicalSignificance, supportingEvidence
sort: name
empty: "No Benefit defined."
```

### 3.2 Remaining Risks to Confirm

```memo-query
kind: Risk
except: CyberRisk
display: table
columns: name, residualSeverityEstimate, residualProbabilityEstimate, residualRiskZone, benefitOutweighsRisk, disclosureLocation
sort: name
empty: "No Risk defined."
```

### 3.3 Foreseeable Misuse to Watch For

```memo-query
kind: ReasonablyForeseeableMisuse
display: table
columns: name, misuseContext, foreseeableBasis, doc
sort: name
empty: "No ReasonablyForeseeableMisuse defined."
```

---

## 4. Activities

| ID | Activity (register, study, survey, literature) | Question answered | Population and sample size, with reason | Analysis | Acceptance value |
| --- | --- | --- | --- | --- | --- |
| _PMCF-01_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ |

> **Authoring guidance:** Waiting for complaints is not follow-up: it finds only what people report. At least one activity must go and look. For each, say why the method can detect the event at the rate you expect.

---

## 5. Equivalent and Similar Devices

| Device | Why its data is relevant | Source | How often it is reviewed |
| --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ |

---

## 6. Schedule

| Activity | Start | Interim analysis | Final report | Owner |
| --- | --- | --- | --- | --- |
| _PMCF-01_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ |

State the reason for each date. It should follow from how long the event takes to appear, not from the certificate's renewal date.

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
