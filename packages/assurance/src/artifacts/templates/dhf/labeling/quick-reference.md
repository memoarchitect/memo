---
id: quick-reference
title: Quick Reference Guide
category: Labeling & User Documentation
standard: IEC 62366-1:2015+AMD1:2020
clauses: ["5.6", "5.8", "Regulation (EU) 2017/745 §Annex I §23.1(a)"]
required_for: ["CE", "MDR", "FDA_510k"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This guide is a one- or two-page aid for trained users of **{{project.product}}** at the point of use. It repeats the parts of the Instructions for Use that a user needs quickly. It does not replace them.

### 1.1 What Belongs in This Document
- The few tasks that are frequent, urgent or easy to get wrong.
- The warnings that belong to those tasks.
- What to do for the most important alarms.
- Where to find the full instructions and get help.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Full instructions, indications and all warnings** → *Instructions for Use* (`labeling/ifu`).
- **Training sessions and competence checks** → *Operator Training Plan* (`labeling/training-plan`).
- **Evidence that the guide works** → *Formative* and *Summative Evaluation* (`iec-62366/formative-eval`, `iec-62366/summative-eval`).

---

## 2. Choosing the Content

> **Authoring guidance:** Pick tasks from the use errors and controls below. If safe use depends on this guide, it is part of the user interface: include it in the user interface specification and in the usability tests.

### 2.1 Use Errors to Prevent

```memo-query
kind: UseError
display: table
columns: name, errorCategory, severity, rootCauseType, doc
sort: name
empty: "No UseError defined."
```

### 2.2 Information for Safety

```memo-query
kind: RiskControlMeasure
except: CyberMitigation
where: controlKind == "RiskControlKind::informationForSafety"
display: table
columns: name, implementationKind, doc, verificationStatus
sort: name
empty: "No information-for-safety control defined."
```

### 2.3 Tasks Selected

```memo-query
kind: [ClinicalStep, OperativeAction]
display: table
columns: name, doc
sort: name
empty: "No ClinicalStep or OperativeAction defined."
```

| Task | Why it is in the guide | IFU section it repeats |
| --- | --- | --- |
| _TBD_ | _Frequent, urgent or critical_ | _TBD_ |

---

## 3. The Guide

### 3.1 Before Use

1. _Check…_
2. _Connect…_

### 3.2 Main Task

1. _One action per step, then the expected response._
2. _TBD_

> **Warning:** _State the hazard and how to avoid it, at the step where it applies._

### 3.3 If an Alarm Sounds

```memo-query
kind: NotificationSpec
display: table
columns: name, priority, visualNotification, audioNotification, doc
sort: name
empty: "No NotificationSpec defined."
```

| Alarm | Do this first |
| --- | --- |
| _TBD_ | _TBD_ |

### 3.4 In an Emergency

1. _Bring the patient to a safe condition._
2. _Stop the device._
3. _Call for help: contact details._

### 3.5 Help

_Where the full Instructions for Use are kept, the support contact, and the revision of this guide._

---

## 4. Checks Before Release

| Check | Result |
| --- | --- |
| Every statement agrees with the current Instructions for Use | _TBD_ |
| Readable at the place of use, in its light and at its distance | _TBD_ |
| Material can be cleaned as the use environment needs | _TBD_ |
| Tried by intended users without help | _Ref: evaluation report_ |
| Old copies are withdrawn when a new revision is released | _TBD_ |

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
