---
id: bench-test-report
title: Non-Clinical Bench Performance Test Report
category: Reports & Studies
standard: 21 CFR Part 820
clauses: ["820.10(c)", "ISO 13485:2016 §7.3.6", "EU MDR Annex II §6.1"]
required_for: ["FDA_510k", "FDA_PMA", "CE", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Regulatory Alignment

This Non-Clinical Bench Performance Test Report documents pre-clinical bench testing performed on **{{project.product}}** to demonstrate conformance with design inputs, consensus standards, and essential performance criteria. Its structure aligns with ISO 13485:2016 §7.3.6 (required by 21 CFR 820.10(c)), EU MDR Annex II §6.1, and the public-domain FDA Guidance *Recommended Content and Format of Non-Clinical Bench Performance Testing Information in Premarket Submissions* (2019).

### 1.1 What Belongs in This Document
- Bench test summary table (test performed, purpose, sample size, acceptance criteria, results, and pass/fail conclusion).
- Exact test article description (final finished vs. representative prototype justification, sterilization/aging/preconditioning).
- Test protocol, calibrated equipment, worst-case configuration justification, and statistical sample-size rationale.
- Complete quantitative results, deviations/retests, and regulatory conclusion.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Exploratory trade studies or internal engineering investigations** → *Engineering Technical Report* (`system/technical-report`).
- **Clinical investigations in human subjects** → *Clinical Study Report* (`system/clinical-study-report`).
- **Software unit/integration/system test execution** → *Software Integration Test Plan* (`iec-62304/integration-test`) and *Software System Test Plan* (`iec-62304/system-test`).

---

## 2. Executive Summary Table (FDA Premarket Summary Format)

| Test Performed | Test Purpose / Standard | Sample Size & Conditioning | Acceptance Criteria | Quantitative Results Summary | Pass / Fail |
| --- | --- | --- | --- | --- | --- |
| _e.g., Mechanical Fatigue_ | _Verify enclosure/latch durability over service life_ | _n = 30; accelerated aged + 100 sterilization cycles_ | _No fracture; latch force ≥ X N_ | _Min = Y N, Mean = Z N, SD = S N; 0 fractures_ | _Pass_ |

---

## 3. Test Article Description and Preconditioning

### 3.1 System / Hardware Elements Tested

```memo-query
kind: [System, HardwareSystem, HardwareSubsystem, PhysicalAssembly]
display: table
columns: name, kind, doc
sort: kind
empty: "No System or Hardware elements defined in the model."
```

| Test Article Attribute | Specification |
| --- | --- |
| **Device Model / Part Numbers / Lots** | _TBD_ |
| **Production-Equivalent Status** | _Final finished device (or justify any differences from final finished device)_ |
| **Worst-Case Configuration Rationale** | _Explain why tested sizes/models bound the entire product family_ |
| **Preconditioning Applied** | _Sterilization cycles, accelerated/real-time aging, simulated shipping (ASTM D4169 / ISTA), simulated use_ |

---

## 4. Test Protocol, Sample Size, and Equipment

### 4.1 Referenced Protocol and Consensus Standards
- **Approved Protocol ID & Revision:** _TBD_
- **Test Facility / Lab Accreditation:** _e.g., Internal lab / ISO/IEC 17025 accredited lab_
- **Applicable Consensus Standards:** _Cite exact edition and clauses tested_

### 4.2 Sample Size and Statistical Rationale
State the sample size ($n$), confidence level and reliability (e.g., 95% confidence / 95% reliability for safety-critical attributes), or standard-mandated sample size, and justify the statistical method used.

### 4.3 Calibrated Test Equipment

| Instrument | Manufacturer & Model | Serial / Asset ID | Calibration Certificate / Due Date |
| --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ |

---

## 5. Detailed Test Results and Traceability

### 5.1 Linked Verification Runs

```memo-query
kind: TestRun
display: table
columns: name, doc
sort: name
empty: "No TestRun records defined in the model."
```

### 5.2 Quantitative Data Summary

| Sample ID | Preconditioning | Measured Value(s) | Acceptance Limit | Pass / Fail | Notes |
| --- | --- | --- | --- | --- | --- |
| _S-01_ | _TBD_ | _TBD_ | _TBD_ | _Pass / Fail_ | _—_ |

> **Data reporting guidance:** Report summary statistics (mean, standard deviation, min, max, confidence/tolerance intervals) and attach or reference raw data tables, plots, and laboratory certificates.

---

## 6. Protocol Deviations, Failures, and Retests

| Deviation / Failure ID | Description | Root Cause Investigation | Impact on Test Validity | Disposition / Retest Ref |
| --- | --- | --- | --- | --- |
| _None (or DEV-001)_ | _—_ | _—_ | _—_ | _—_ |

---

## 7. Discussion and Conclusions

Summarize whether all pre-specified acceptance criteria were met, how the results support safety and effectiveness (and substantial equivalence, if applicable for 510(k)), and any labeling or risk management updates triggered by the results.

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
