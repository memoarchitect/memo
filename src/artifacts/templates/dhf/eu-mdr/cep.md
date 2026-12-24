---
id: cep
title: Clinical Evaluation Plan
category: Reports & Studies
standard: Regulation (EU) 2017/745
clauses: ["Article 61", "Annex XIV Part A", "ISO 14155:2026 §6", "ISO 14971:2019 §8"]
required_for: ["CE", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This Clinical Evaluation Plan (CEP) sets out how the clinical evidence for **{{project.product}}** will be found, judged and used. It covers the planning step of EU MDR Article 61 and Annex XIV Part A, Section 1(a).

### 1.1 What Belongs in This Document
- The safety and performance requirements that need clinical data, and why.
- The intended purpose, target groups, indications and contra-indications.
- The clinical benefits claimed, each with an outcome that can be measured.
- The methods for finding, appraising and analyzing data, fixed before the search starts.
- What counts as an acceptable benefit-risk ratio, based on the state of the art.
- The clinical development plan, from first studies to follow-up after market release.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **The data found, its appraisal and the conclusions** → *Clinical Evaluation Report* (`eu-mdr/cer`).
- **The design of one clinical investigation** → *Clinical Study Protocol* (`system/clinical-study-protocol`).
- **Follow-up methods after CE marking** → *PMCF Plan* (`eu-mdr/pmcf-plan`).
- **Risk estimates and controls** → *Risk Management Plan* (`iso-14971/rmp`).

---

## 2. Device and Intended Purpose

### 2.1 Intended Purpose, Indications and Target Groups

```memo-query
kind: IntendedUse
display: table
columns: name, indication, contraindication, patientPopulation, clinicalBenefit, regulatoryClassification
sort: name
empty: "No IntendedUse defined."
```

### 2.2 Intended Users

```memo-query
kind: User
display: table
columns: name, userPopulation, intendedQualification, intendedTraining, doc
sort: name
empty: "No User defined."
```

### 2.3 Device Description

| Item | Description |
| --- | --- |
| **Risk class and rule (MDR Annex VIII)** | _Class and the rule that gives it_ |
| **Variants and accessories covered** | _List each, and any that this plan leaves out_ |
| **Principle of operation** | _How the device achieves its effect_ |
| **Substances or tissues in the device** | _Medicinal, human or animal origin, or none. If any, say how their benefit and risk are evaluated_ |
| **Novel features** | _What has no clinical history, in the device or in its use_ |

---

## 3. Requirements That Need Clinical Data

> **Authoring guidance:** Start from the *GSPR Checklist*. MDR Annex I Sections 1 and 8 normally need clinical data. For a requirement met by bench tests alone, give the reason here; Article 61(10) requires a justification.

| Annex I section | Clinical question to answer | Evidence expected | If no clinical data: justification |
| --- | --- | --- | --- |
| _1 and 8_ | _Do the benefits outweigh the remaining risks and side-effects?_ | _TBD_ | _—_ |

---

## 4. Clinical Benefits and Outcome Measures

### 4.1 Benefits in the Model

```memo-query
kind: Benefit
display: table
columns: name, beneficialOutcome, beneficiary, clinicalSignificance, supportingEvidence
sort: name
empty: "No Benefit defined."
```

### 4.2 Outcome Parameters

| Benefit | Outcome parameter | How and when it is measured | Smallest difference that matters to a patient |
| --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ |

---

## 5. State of the Art and Benefit-Risk Acceptance

Describe current practice for the same condition, including the option of no treatment. Take the acceptance values from published results, and state them before the device's own data is analyzed.

| Parameter | Current practice (value and source) | Acceptance value for this device | Reason |
| --- | --- | --- | --- |
| _e.g., rate of a serious complication_ | _TBD_ | _TBD_ | _TBD_ |

### 5.1 Clinical Safety: Harms to Look For

Search for each harm below, and for side-effects that the risk file does not yet list.

```memo-query
kind: Harm
display: table
columns: name, doc
sort: name
empty: "No Harm defined."
```

---

## 6. Data Identification and Appraisal Methods

### 6.1 Sources

| Source | Covers | Search terms or selection | Period |
| --- | --- | --- | --- |
| _Literature databases_ | _State of the art and the device_ | _Search string, one per question_ | _From / to_ |
| _Clinical investigations of this device_ | _Performance and safety_ | _Protocol IDs_ | _—_ |
| _Post-market data and public incident databases_ | _Safety in use_ | _Device and product codes_ | _From / to_ |

### 6.2 Selection and Appraisal

- Write the inclusion and exclusion criteria before the search. Keep every excluded paper with its reason.
- Appraise each source for relevance to this device and for quality of method, on a fixed scale, by two people where possible.
- Keep favorable and unfavorable results alike. Annex XIV Section 2 asks for both.

### 6.3 Equivalence

State whether data from another device is used. If it is, show technical, biological and clinical equivalence, the scientific reason for each difference being unimportant, and how the other device's data is accessed (Annex XIV Section 3). For an implantable or class III device from another manufacturer, Article 61(5) also asks for a contract.

---

## 7. Clinical Development Plan

| Stage | Question it answers | Study or activity | Milestone | Acceptance criterion |
| --- | --- | --- | --- | --- |
| _Exploratory (first-in-human, feasibility)_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ |
| _Confirmatory (pivotal)_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ |
| _Follow-up after CE marking (PMCF)_ | _TBD_ | _Ref: PMCF Plan_ | _TBD_ | _TBD_ |

### 7.1 Clinical Evaluations in the Model

```memo-query
kind: ClinicalEvaluation
display: table
columns: name, evaluationStage, clinicalDataSource, conclusion
sort: name
empty: "No ClinicalEvaluation defined."
```

---

## 8. Evaluators and Update Schedule

| Role | Name | Qualification and experience | Declaration of interests |
| --- | --- | --- | --- |
| _Clinical evaluator_ | _TBD_ | _TBD_ | _Ref_ |

State when the evaluation is updated: on a fixed schedule, and on any event that could change the benefit-risk conclusion.

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
