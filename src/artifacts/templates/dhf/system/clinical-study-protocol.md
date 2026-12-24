---
id: clinical-study-protocol
title: Clinical Study Protocol (Clinical Investigation Plan)
category: Reports & Studies
standard: ISO 14155:2026
clauses: ["6", "7", "21 CFR Part 812", "EU MDR Annex XV"]
required_for: ["FDA_PMA", "CE", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Protocol Synopsis and Regulatory Basis

This Clinical Study Protocol / Clinical Investigation Plan (CIP) defines the rationale, objectives, study design, clinical endpoints, subject eligibility, safety monitoring, and statistical analysis plan for the clinical investigation of **{{project.product}}** in accordance with ISO 14155:2026, 21 CFR Part 812 (IDE, where applicable), and EU MDR Annex XV.

| Synopsis Field | Specification |
| --- | --- |
| **Protocol ID & Version** | _TBD_ |
| **Sponsor** | _{{project.company}}_ |
| **Study Type & Design** | _e.g., Prospective, multi-center, single-arm / randomized controlled_ |
| **Planned Enrollment & Sites** | _N subjects across M investigational sites_ |
| **Primary Effectiveness Endpoint** | _TBD_ |
| **Primary Safety Endpoint** | _TBD_ |
| **Follow-Up Duration** | _TBD_ |

### 1.1 Explicitly Out of Scope (Where It Lives)
- **Completed study results, subject disposition, and final AE/endpoint outcomes** → *Clinical Study Report* (`system/clinical-study-report`).
- **Pre-clinical laboratory performance testing** → *Verification and Bench Test Protocol* (`system/test-protocol`) and *Non-Clinical Bench Performance Test Report* (`system/bench-test-report`).
- **Simulated-use human factors validation** → *Summative Usability Evaluation Report* (`iec-62366/summative-eval`).

---

## 2. Investigational Device and Clinical Context

### 2.1 Device and Clinical Workflow Scope

```memo-query
kind: [System, UseContext, UseEnvironment, ClinicalWorkflow]
display: table
columns: name, kind, doc
sort: kind
empty: "No System, UseContext, UseEnvironment, or ClinicalWorkflow elements defined."
```

### 2.2 Linked Clinical Evaluation Elements

```memo-query
kind: ClinicalEvaluation
display: table
columns: name, doc
sort: name
empty: "No ClinicalEvaluation elements defined."
```

- **Device Identification:** Model numbers, software/firmware version, accessories, labeling/IFU version, and investigational device accountability/traceability controls.
- **Pre-Clinical Justification:** Summary of bench, animal (if applicable), usability, and risk analysis evidence justifying human clinical investigation.

---

## 3. Objectives, Endpoints, and Hypotheses

| Endpoint Category | Definition | Measurement Method & Timepoint | Success Criterion / Statistical Hypothesis |
| --- | --- | --- | --- |
| **Primary Performance / Effectiveness** | _TBD_ | _TBD_ | _e.g., H0: p ≤ p0 vs. H1: p > p0 (α = 0.025 one-sided)_ |
| **Primary Safety** | _TBD_ | _TBD_ | _e.g., Composite SADE rate ≤ X%_ |
| **Secondary / Exploratory** | _TBD_ | _TBD_ | _TBD_ |

---

## 4. Subject Selection, Eligibility, and Study Procedures

### 4.1 Inclusion and Exclusion Criteria
- **Inclusion Criteria:** _List objective, verifiable clinical and demographic eligibility criteria._
- **Exclusion Criteria:** _List contraindications, vulnerable populations, and confounding conditions._

### 4.2 Schedule of Assessments

| Assessment / Procedure | Screening / Baseline | Index Procedure | Discharge | Follow-Up 1 | Final Follow-Up |
| --- | --- | --- | --- | --- | --- |
| Informed Consent & Eligibility | X | | | | |
| Device Deployment / Intervention | | X | | | |
| Primary Endpoint Assessment | | X | X | X | X |
| Adverse Event & Device Deficiency Review | | X | X | X | X |

---

## 5. Risk Management, Safety Monitoring, and Reporting

### 5.1 Anticipated Risks and Clinical Benefits

```memo-query
kind: [Hazard, Benefit]
display: table
columns: name, kind, doc
sort: kind
empty: "No Hazard or Benefit elements defined."
```

- **Adverse Event Definitions & Reporting Timelines:** Define AE, SAE, ADE, SADE, USADE, and Device Deficiency classification and mandatory reporting windows to the Sponsor, Ethics Committee / IRB, and regulatory authorities (21 CFR 812.150 / EU MDR Art. 80 / ISO 14155).
- **Data Monitoring Committee (DMC) / Stopping Rules:** Specify interim safety review triggers and early termination criteria.

---

## 6. Statistical Considerations and Data Management

- **Sample Size Calculation:** State power ($1-\beta$), significance level ($\alpha$), assumed effect size/event rate, and anticipated attrition rate.
- **Analysis Populations:** Intent-to-Treat (ITT), Modified ITT, Per-Protocol (PP), and Safety sets.
- **Data Integrity & Monitoring:** Electronic Data Capture (EDC) validation (21 CFR Part 11), source data verification (SDV), site monitoring plan, and handling of protocol deviations.

---

## 7. Ethical and Regulatory Compliance

- Declaration of Helsinki, ISO 14155:2026 Good Clinical Practice (GCP), Ethics Committee / IRB approval prior to enrollment, written informed consent, subject confidentiality/privacy, and clinical trial registration.

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
