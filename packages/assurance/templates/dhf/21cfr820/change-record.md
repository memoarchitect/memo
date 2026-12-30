---
id: change-record
title: Design Change Record
category: Project Management & Planning
standard: 21 CFR Part 820
clauses: ["820.10(c)", "ISO 13485:2016 §7.3.9", "ISO 14971:2019 §10"]
required_for: ["FDA_510k", "FDA_PMA"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This record holds the design changes of **{{project.product}}**. Each change is identified, reviewed, verified, validated where needed, and approved before it is put in place.

### 1.1 What Belongs in This Document
- What changes, and why.
- The effect on function, performance, safety, usability and intended use.
- The effect on parts already made or delivered.
- The effect on risks, on regulatory clearances and on the documents.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Software change requests and problem reports** → *Software Change Control* (`iec-62304/change-control`).
- **The cause of a nonconformance** → *Nonconformance and CAPA Record* (`iso-13485/capa-record`).
- **Test results** → *V&V Report* (`21cfr820/vv-report`).

> **Regulatory basis:** 21 CFR 820.10(c) applies ISO 13485 clause 7.3; this document covers clause 7.3.9, control of design and development changes. The former 21 CFR 820.30 was removed on February 2, 2026.

---

## 2. Change Log

### 2.1 Changes in the Model

```memo-query
kind: ChangeRequest
display: table
columns: name, changeType, impactAssessment, approvalStatus, doc
sort: name
empty: "No ChangeRequest defined."
```

### 2.2 Change Details

| Change # | Date | Description | Reason | Impact Assessment | Verified or validated by | Approved By |
| --- | --- | --- | --- | --- | --- | --- |
| CHG-001 | | | | | | |

---

## 3. Impact of Each Change

| Area | Affected? | What must be done |
| --- | --- | --- |
| **Intended use or indications** | _TBD_ | _TBD_ |
| **Function, performance or usability** | _TBD_ | _TBD_ |
| **Requirements, architecture and interfaces** | _TBD_ | _TBD_ |
| **Verification and validation to repeat** | _TBD_ | _TBD_ |
| **Parts in production, in stock or delivered** | _TBD_ | _TBD_ |
| **Labeling, training and service documents** | _TBD_ | _TBD_ |
| **Suppliers and production processes** | _TBD_ | _TBD_ |
| **Cybersecurity** | _TBD_ | _TBD_ |

---

## 4. Regulatory Assessment

| Question | Answer and reason |
| --- | --- |
| **US: could the change significantly affect safety or effectiveness, or is it a major change in intended use? If so, a new 510(k) is needed (21 CFR 807.81(a)(3))** | _TBD_ |
| **US: is the device still substantially equivalent to its predicate?** | _TBD_ |
| **US: for a PMA device, which supplement applies (21 CFR 814.39)?** | _TBD_ |
| **EU: must the notified body approve the change first?** | _TBD_ |
| **Other markets** | _TBD_ |

Record the reason also when the answer is that no submission is needed.

---

## 5. Risk Assessment for Changes

| Change # | New or changed hazardous situation | Effect on existing risk controls | Risk file updated |
| --- | --- | --- | --- |
| _CHG-001_ | _TBD_ | _TBD_ | _TBD_ |

### 5.1 Risk Controls to Check

```memo-query
kind: RiskControlMeasure
except: CyberMitigation
display: table
columns: name, controlKind, verificationStatus, implementationStatus
sort: name
empty: "No RiskControlMeasure defined."
```

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
