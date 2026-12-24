---
id: training-plan
title: Operator Training Plan
category: Labeling & User Documentation
standard: IEC 62366-1:2015+AMD1:2020
clauses: ["4.1.3", "5.1", "5.6", "5.9", "Regulation (EU) 2017/745 §Annex I §23.4(j)", "FDA Human Factors Guidance (2016)"]
required_for: ["CE", "MDR", "FDA_510k"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This plan defines the training that users of **{{project.product}}** get before they use the device alone, how their competence is checked, and how the training itself is shown to work.

### 1.1 What Belongs in This Document
- The user groups, what they already know, and what they must learn.
- The learning goals, linked to use errors and risk controls.
- The sessions, materials, trainers and competence checks.
- Refresher training, and training after a change.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Training of the manufacturer's own staff** → the quality system's competence records.
- **Service staff qualification** → *Service and Maintenance Manual* (`labeling/service-manual`).
- **Operating instructions** → *Instructions for Use* (`labeling/ifu`).
- **Usability test design and results** → *Summative Evaluation* (`iec-62366/summative-eval`).

---

## 2. Is Training Needed?

Training is the weakest kind of protection: people forget, and staff change. Use it only where design cannot remove the risk, and say why.

### 2.1 Risk Controls Carried Out by Training

```memo-query
kind: RiskControlMeasure
where: implementationKind == "RiskControlImplementationKind::training"
display: table
columns: name, doc, verificationStatus, effectivenessStatus
sort: name
empty: "No risk control carried out by training defined."
```

### 2.2 Use Errors the Training Addresses

```memo-query
kind: UseError
display: table
columns: name, errorCategory, severity, rootCauseType, doc
sort: name
empty: "No UseError defined."
```

---

## 3. User Groups

```memo-query
kind: User
display: table
columns: name, userPopulation, intendedQualification, intendedTraining, doc
sort: name
empty: "No User defined."
```

| User group | Entry knowledge | Gap to close |
| --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ |

---

## 4. Learning Goals

Write each goal as something the trainer can see the user do.

| Goal | User group | Task or use error it covers | How competence is checked |
| --- | --- | --- | --- |
| _e.g., Starts and stops the device without help_ | _TBD_ | _TBD_ | _Observed on the device_ |

### 4.1 Tasks in the Model

```memo-query
kind: [ClinicalStep, OperativeAction]
display: table
columns: name, doc
sort: name
empty: "No ClinicalStep or OperativeAction defined."
```

---

## 5. Delivery

| Session | Content | Method and duration | Materials | Trainer |
| --- | --- | --- | --- | --- |
| _TBD_ | _TBD_ | _Hands-on, simulator, e-learning_ | _TBD_ | _TBD_ |

State how a trainer qualifies.

### 5.1 Practice Conditions

Practice under conditions like those of real use.

```memo-query
kind: UseEnvironment
display: table
columns: name, lighting, noise, temperatureRange, infectionControlConstraints, doc
sort: name
empty: "No UseEnvironment defined."
```

---

## 6. Competence Check and Records

| Item | Rule |
| --- | --- |
| **Pass criterion** | _TBD_ |
| **If the user does not pass** | _Repeat training; no use alone until passed_ |
| **Record** | _User, date, trainer, device version, result_ |
| **Refresher interval** | _With the reason for it_ |
| **Training after a change** | _Which software or design changes need it_ |

---

## 7. Training in the Usability Evaluation

> **Authoring guidance:** Test participants should get the training that real users will get, not more. Leave a realistic time between training and test, because learning fades. If some users will be untrained in practice, test untrained users too.

| Item | Plan |
| --- | --- |
| **Training given to test participants** | _Same as Section 5, or the difference and its reason_ |
| **Time between training and test** | _TBD_ |
| **Findings that would change this plan** | _TBD_ |

---

## 8. Checking the Training After Release

```memo-query
kind: PostMarketSurveillance
display: table
columns: name, surveillanceKind, dataSource, reportingObligation, doc
sort: name
empty: "No PostMarketSurveillance defined."
```

State who looks for use errors that point to a training gap, how often, and who updates this plan.

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
