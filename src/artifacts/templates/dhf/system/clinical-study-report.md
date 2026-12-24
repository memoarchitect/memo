---
id: clinical-study-report
title: Clinical Study Report
category: Reports & Studies
standard: ISO 14155:2026
clauses: ["6", "7", "9", "21 CFR Part 812", "EU MDR Annex XV"]
required_for: ["FDA_PMA", "CE", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Study Synopsis

This Clinical Study Report (CSR) documents the design, execution, statistical analysis, clinical performance outcomes, and safety findings of the clinical investigation conducted on **{{project.product}}** in accordance with ISO 14155:2026, 21 CFR Part 812 (IDE, where applicable), and EU MDR Annex XV.

| Synopsis Field | Value |
| --- | --- |
| **Clinical Investigation Title** | _TBD_ |
| **Protocol / CIP ID & Version** | _TBD_ |
| **Registry / Regulatory IDs** | _e.g., ClinicalTrials.gov NCT#, FDA IDE#, EUDAMED CIV-ID_ |
| **Sponsor** | _{{project.company}}_ |
| **Study Design** | _e.g., Prospective, multi-center, single-arm / randomized controlled_ |
| **Study Dates (First Subject In – Last Subject Out)** | _YYYY-MM-DD to YYYY-MM-DD_ |
| **Enrolled / Analyzed Subjects** | _N enrolled / N safety set / N per-protocol set_ |
| **Primary Performance & Safety Conclusion** | _Met / Did not meet pre-specified endpoints_ |

### 1.1 Explicitly Out of Scope (Where It Lives)
- **Bench / laboratory performance testing** → *Non-Clinical Bench Performance Test Report* (`system/bench-test-report`).
- **Human-factors simulated-use validation** → *Summative Usability Evaluation Report* (`iec-62366/summative-eval`).
- **Pre-market hazard analysis and FMEA** → *Hazard Analysis Report* (`iso-14971/har`) and *FMEA* (`iso-14971/fmea`).

---

## 2. Investigational Device Description and Clinical Context

### 2.1 Device Under Investigation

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
empty: "No ClinicalEvaluation elements defined in the model."
```

- **Device Configuration Used in Study:** Model numbers, software/firmware version(s), accessories, and any device modifications made during the investigation (with regulatory/ethics approval dates).
- **Intended Purpose & Target Patient Population:** Summarize inclusion/exclusion criteria and intended clinical users.

---

## 3. Study Objectives, Endpoints, and Methodology

### 3.1 Primary and Secondary Endpoints

| Endpoint Type | Endpoint Definition | Pre-Specified Success Criterion | Assessment Timepoint(s) |
| --- | --- | --- | --- |
| **Primary Effectiveness / Performance** | _TBD_ | _TBD_ | _TBD_ |
| **Primary Safety** | _TBD_ | _TBD_ | _TBD_ |
| **Secondary** | _TBD_ | _TBD_ | _TBD_ |

### 3.2 Study Design, Blinding, Ethics, and Statistical Plan
- Summarize randomization/blinding (if any), Institutional Review Board / Ethics Committee approvals, informed consent compliance, monitoring/GCP adherence, sample-size power calculation, and handling of missing data.

---

## 4. Subject Disposition and Baseline Characteristics

| Disposition Category | Number of Subjects (n) | Percentage (%) | Notes |
| --- | --- | --- | --- |
| Screened | _TBD_ | _100%_ | _—_ |
| Enrolled / Randomized | _TBD_ | _TBD_ | _—_ |
| Completed Study | _TBD_ | _TBD_ | _—_ |
| Discontinued / Lost to Follow-Up | _TBD_ | _TBD_ | _List primary reasons_ |
| Safety Analysis Set / Per-Protocol Set | _TBD_ | _TBD_ | _—_ |

- Summarize baseline demographics, relevant medical history, and protocol deviations (major vs. minor).

---

## 5. Clinical Performance / Effectiveness Results

Present primary and secondary endpoint outcomes with point estimates, confidence intervals, p-values, and subgroup/site-poolability analyses where applicable.

| Endpoint | Analysis Population | Observed Result (95% CI) | Success Threshold | Outcome |
| --- | --- | --- | --- | --- |
| _Primary Performance_ | _ITT / PP_ | _TBD_ | _TBD_ | _Met / Not Met_ |

---

## 6. Clinical Safety Results, Adverse Events, and Device Deficiencies

### 6.1 Summary of Adverse Events and Device Deficiencies

| Event Category | Events (n) | Subjects (n, %) | Relationship to Device / Procedure |
| --- | --- | --- | --- |
| Adverse Events (AE) | _0_ | _0 (0%)_ | _—_ |
| Serious Adverse Events (SAE) | _0_ | _0 (0%)_ | _—_ |
| Adverse Device Effects (ADE) | _0_ | _0 (0%)_ | _—_ |
| Serious Adverse Device Effects (SADE / USADE) | _0_ | _0 (0%)_ | _—_ |
| Device Deficiencies (DD) — with / without SADE potential | _0_ | _0 (0%)_ | _—_ |

### 6.2 Safety Feedback to Risk Management
Document any newly identified hazards, updated probability estimates, or risk control updates fed back into the *Hazard Analysis Report* (`iso-14971/har`) and *Risk Management Report* (`iso-14971/rmr`).

---

## 7. Clinical Benefit-Risk Discussion and Conclusions

### 7.1 Modeled Clinical Benefits

```memo-query
kind: Benefit
display: table
columns: name, doc
sort: name
empty: "No Benefit elements defined in the model."
```

- **Overall Clinical Conclusion:** Synthesize clinical performance and safety outcomes against the state of the art, discuss study limitations and generalizability, and state whether clinical evidence supports the intended use and favorable benefit-risk profile.

---

## 8. Standards Conformance

```memo-query
select: relationships
kind: conformsTo
where: target.package == "memo_artifacts_standards_iso_14155"
display: table
columns: source, source.kind, target.clauseNumber, target.title
sort: target.clauseNumber
empty: "No ISO 14155 compliance traces defined."
```

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
