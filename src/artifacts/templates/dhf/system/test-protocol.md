---
id: test-protocol
title: Verification and Bench Test Protocol
category: Verification & Validation
standard: 21 CFR Part 820
clauses: ["820.10(c)", "ISO 13485:2016 §7.3.6", "EU MDR Annex II §6.1"]
required_for: ["FDA_510k", "FDA_PMA", "CE", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Scope

This Verification and Bench Test Protocol defines the pre-approved test setup, sample conditioning, step-by-step execution procedure, and objective pass/fail acceptance criteria for testing **{{project.product}}** (or a scoped subsystem/component) in accordance with ISO 13485:2016 §7.3.6 (required by 21 CFR 820.10(c)).

### 1.1 What Belongs in This Document
- Pre-execution test objectives, traced requirements/risk controls, and worst-case configuration justification.
- Test article configuration, sample size & statistical rationale, and preconditioning (sterilization, aging, transport).
- Calibrated equipment list, environmental conditions, and reproducible step-by-step test procedures.
- Objective pass/fail acceptance criteria, data recording forms, and protocol deviation handling rules.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Executed test results, statistical summaries, and conclusions** → *Non-Clinical Bench Performance Test Report* (`system/bench-test-report`) or *Design Verification Records* (`21cfr820/design-verification`).
- **Device-wide V&V strategy and master schedule** → *Verification and Validation Plan* (`21cfr820/vv-plan`).
- **Human-subject clinical investigation protocol** → *Clinical Study Protocol* (`system/clinical-study-protocol`).

---

## 2. Requirements and Elements Under Test

### 2.1 Scoped System / Subsystem Elements

```memo-query
kind: [System, Subsystem, HardwareSubsystem, SoftwareSubsystem]
display: table
columns: name, kind, doc
sort: kind
empty: "No system or subsystem elements defined."
```

### 2.2 Requirements Verified by This Protocol

```memo-query
kind: Requirement
display: table
columns: name, doc
sort: name
empty: "No Requirement elements defined."
```

### 2.3 Risk Controls Verified by This Protocol

```memo-query
kind: RiskControlMeasure
display: table
columns: name, doc
sort: name
empty: "No RiskControlMeasure elements defined."
```

---

## 3. Test Article Configuration, Sample Size, and Preconditioning

| Parameter | Specification |
| --- | --- |
| **Test Article Identification** | _Model, Part Number(s), Hardware/Firmware Revision, Production-Equivalent Status_ |
| **Sample Size ($n$) & Statistical Basis** | _e.g., n = 59 for 95% confidence / 95% reliability with 0 failures allowed (n = 29 gives 95% / 90%), or standard-specified_ |
| **Worst-Case Configuration Rationale** | _Justify why selected sizes/variants represent worst-case stress_ |
| **Preconditioning** | _Sterilization cycles, accelerated/real-time aging, transit conditioning (ASTM D4169), simulated use_ |
| **Test Environment** | _Temperature, relative humidity, barometric pressure, mains voltage/frequency tolerances_ |

---

## 4. Test Equipment and Setup

### 4.1 Required Calibrated Equipment and Fixtures

| Equipment / Fixture | Required Accuracy / Range | Calibration Required (Y/N) | Asset ID (Recorded at Execution) |
| --- | --- | --- | --- |
| _TBD_ | _TBD_ | _Yes_ | _Record in Test Report_ |

### 4.2 Setup Diagram and Pre-Test Checks

- Confirm all instruments carry valid calibration certificates covering the execution window.
- Verify test article serial numbers, software checksums, and preconditioning records before starting Step 1.

---

## 5. Test Procedures and Acceptance Criteria

### 5.1 Modeled Test Steps

```memo-query
kind: TestStep
display: table
columns: name, doc
sort: name
empty: "No TestStep elements defined in the model."
```

### 5.2 Step-by-Step Execution Matrix

| Step # | Traced Req / Risk ID | Action / Stimulus | Expected Measurement / Behavior | Objective Pass / Fail Criterion |
| --- | --- | --- | --- | --- |
| _1_ | _REQ-001_ | _Apply nominal input condition_ | _Observe steady-state output_ | _Within ±X% of nominal; 0 faults_ |
| _2_ | _REQ-002_ | _Inject single-fault / boundary condition_ | _Device enters safe state_ | _Transition ≤ Y ms; alarm latched_ |

---

## 6. Deviation Handling and Protocol Approval

- **Protocol Deviations:** Any departure from this approved protocol during execution must be documented immediately with a Deviation ID, root cause, and QA/engineering impact assessment in the resulting test report (*Non-Clinical Bench Performance Test Report* or *Design Verification Records*).
- **Pre-Execution Approval:** This protocol must be reviewed and approved prior to formal verification execution.

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
