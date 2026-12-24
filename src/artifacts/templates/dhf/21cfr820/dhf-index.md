---
id: dhf-index
title: Design History File Index
category: Regulatory & Compliance
standard: 21 CFR Part 820
clauses: ["820.10(c)", "ISO 13485:2016 §7.3.10", "ISO 13485:2016 §4.2.4"]
required_for: ["FDA_510k", "FDA_PMA", "CE", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose

This Design History File (DHF) Index serves as the master index for all design and development records for **{{project.product}}** per 21 CFR 820.10(c) and ISO 13485:2016 §7.3.10.

---

## 2. Device Summary

Key characteristics of **{{project.product}}**, drawn from the model:

| Field | Value |
| --- | --- |
| Device Name | {{project.product}} |
| Company | {{project.company}} |
| Device Type | {{project.device_type}} |
| Development Phase | {{project.phase}} |
| Version | {{project.version}} |

---

## 3. DHF Documents

### Risk Management

| Document | Standard | Status |
| --- | --- | --- |
| Risk Management Plan | ISO 14971:2019 §4.4 | |
| Hazard Analysis Report | ISO 14971:2019 §5-7 | |
| FMEA | IEC 60812:2018 | |
| Risk Management Report | ISO 14971:2019 §9 | |

### Design Controls

| Document | Standard | Status |
| --- | --- | --- |
| User Needs | ISO 13485:2016 §7.3.3 | |
| Design Input Plan | ISO 13485:2016 §7.3.3 | |
| Design Output Plan | ISO 13485:2016 §7.3.4 | |
| V&V Plan | ISO 13485:2016 §7.3.6-7.3.7 | |
| V&V Report | ISO 13485:2016 §7.3.6-7.3.7 | |
| Design Transfer Plan | ISO 13485:2016 §7.3.8 | |

### Software Documentation

| Document | Standard | Status |
| --- | --- | --- |
| Software Development Plan | IEC 62304 §5.1 | |
| Software Requirements Specification | IEC 62304 §5.2 | |
| Software Architecture Description | IEC 62304 §5.3 | |
| SOUP List | IEC 62304 §8.1.2 | |
| Software Traceability Matrix | IEC 62304 §5.7.5 | |

### Usability Engineering

| Document | Standard | Status |
| --- | --- | --- |
| Usability Engineering Plan | IEC 62366-1 §4 | |
| Use-Related Risk Analysis | IEC 62366-1 §5 | |
| Summative Evaluation Report | IEC 62366-1 §5.9 | |

---

## 4. Model Summary

Summary statistics of the system model at the time this document was generated:

```memo-query
kind: Requirement
display: count
label: Total requirements
```

```memo-query
kind: Hazard
display: count
label: Total hazards
```

```memo-query
kind: VerificationCase
display: count
label: Total test cases
```

---

## 5. All Model Elements

{{glossary}}

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}
