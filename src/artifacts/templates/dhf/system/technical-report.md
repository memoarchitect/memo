---
id: technical-report
title: Engineering Technical Report
category: Reports & Studies
standard: ISO 13485:2016
clauses: ["7.3.4", "7.3.5", "7.3.6", "21 CFR 820.30(d)", "21 CFR 820.30(f)"]
required_for: ["CE", "FDA_510k", "FDA_PMA", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Executive Summary

Provide a concise summary of the engineering investigation, trade study, analysis, or characterization performed for **{{project.product}}**, including the objective, key quantitative findings, and resulting engineering conclusion or recommendation.

### 1.1 What Belongs in This Document
- Engineering analyses, feasibility studies, trade-off evaluations, tolerance stack-ups, thermal/structural/EMC/reliability analyses, or exploratory characterization tests.
- Complete methodology, assumptions, test/simulation configuration, calibrated equipment or validated software tools used, results, and engineering conclusions.
- Traceability to affected model elements and resulting `DesignDecision` records.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Formal FDA premarket bench performance test submissions** → *Non-Clinical Bench Performance Test Report* (`system/bench-test-report`).
- **Formal design verification requirement sign-off** → *Design Verification Records* (`21cfr820/design-verification`) and *V&V Report* (`21cfr820/vv-report`).
- **Clinical investigations involving human subjects** → *Clinical Study Report* (`system/clinical-study-report`).

---

## 2. Objective, Scope, and System Under Investigation

State the engineering question, hypothesis, or design constraint being evaluated and identify the exact system, subsystem, or component configuration under study.

### 2.1 Scoped Model Elements

```memo-query
kind: [System, Subsystem, HardwareSubsystem, SoftwareSubsystem]
display: table
columns: name, kind, doc
sort: kind
empty: "No system or subsystem elements defined in the model."
```

| Configuration Attribute | Value |
| --- | --- |
| **Report Type** | _Trade Study / Feasibility / Thermal / Mechanical / EMC / Reliability / Characterization_ |
| **Test Article / Model Revision** | _Hardware Rev / Firmware Build / CAD Rev_ |
| **Applicable Requirements / Risks** | _Ref: SyRS / HRS / SRS / Hazard IDs_ |

---

## 3. Methodology, Assumptions, and Equipment / Tools

### 3.1 Analytical or Experimental Method
Describe the governing equations, simulation setup, boundary conditions, or experimental test procedure in enough detail for an independent engineer to reproduce the work.

### 3.2 Assumptions and Limitations
List all modeling approximations, environmental assumptions, worst-case corner conditions, and scope limitations.

### 3.3 Calibrated Equipment and Analysis Tools

| Equipment / Tool | Model / Version | Asset / Calibration ID | Calibration Due Date / Tool Validation Ref |
| --- | --- | --- | --- |
| _e.g., Oscilloscope / FEA Solver_ | _TBD_ | _TBD_ | _TBD_ |

---

## 4. Results and Analysis

Present raw or summarized data, margins against engineering limits, sensitivity analysis, and statistical summaries.

| Parameter / Metric | Target / Limit | Measured / Simulated Value | Margin | Status (Meets / Does Not Meet / Info) |
| --- | --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ |

### 4.1 Anomalies and Deviations
Document any unexpected behaviors, measurement outliers, or protocol deviations and explain their root cause and impact on validity.

---

## 5. Conclusions and Design Impact

### 5.1 Engineering Conclusions
State clearly whether the objective was met, what design margins were demonstrated, and any remaining technical risks or follow-up actions.

### 5.2 Linked Design Decisions

```memo-query
kind: DesignDecision
display: table
columns: name, decisionKind, decisionStatus, doc
sort: name
empty: "No DesignDecision elements recorded."
```

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
