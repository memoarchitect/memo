---
id: urra
title: Use-Related Risk Analysis
category: Risk & Safety
disciplines: ["disciplineSafetyRisk"]
standard: IEC 62366-1:2015+AMD1:2020
clauses: ["5.2", "5.3", "5.4", "5.5"]
required_for: ["CE", "FDA_510k", "FDA_PMA", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This analysis finds the ways in which use of **{{project.product}}** can lead to harm, and links each one to a risk control and to the test that shows the control works.

### 1.1 What Belongs in This Document
- Every user task, with its possible use errors.
- The hazardous situation, harm and severity of each.
- The risk controls, and how their effect is tested.
- The scenarios chosen for the summative evaluation.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Steps in detail** → *Task Analysis* (`iec-62366/task-analysis`).
- **Risks that are not related to use** → *Hazard Analysis Report* (`iso-14971/har`).
- **Acceptance of the residual risk** → *Risk Management Report* (`iso-14971/rmr`).
- **Results** → *Summative Usability Evaluation Report* (`iec-62366/summative-eval`).

> **Regulatory basis:** IEC 62366-1 §5.2 to §5.5, with ISO 14971. FDA's guidance *Content of Human Factors Information in Medical Device Marketing Submissions* (May 2026) describes this analysis in section V (sections 6 and 7 of its report), with an example table.

---

## 2. Use Scenarios

```memo-query
kind: [ClinicalUseCase, OperationalUseCase, ClinicalStep, OperativeAction]
display: table
columns: name, kind, layer, doc
sort: name
empty: "No use scenarios defined. Add UseCase or UserActivity elements."
```

---

## 3. Use Errors

```memo-query
kind: UseError
display: table
columns: name, errorCategory, severity, rootCauseType, doc
sort: name
empty: "No UseError defined."
```

### 3.1 The Task in Which Each Error Happens

```memo-query
select: relationships
kind: commitsUseError
display: table
columns: source, target, target.errorCategory, target.severity
sort: source
empty: "No task is linked to a use error. Add CommitsUseError links."
```

### 3.2 The Part of the Device Where It Happens

```memo-query
select: relationships
kind: errorAtElement
display: table
columns: source, target, target.kind
sort: source
empty: "No use error is linked to the element where it happens. Add ErrorAtElement links."
```

### 3.3 Hazardous Situations That Tasks Can Cause

```memo-query
kind: [ClinicalStep, OperativeAction]
traverse: outgoing causes
display: table
columns: name, kind, layer, doc
sort: name
empty: "No hazardous situations linked to user tasks. Add Causes links (causeKind = useErrorLeadsToHazard) from the step to HazardousSituation."
```

### 3.4 Abnormal Use and Foreseeable Misuse

```memo-query
kind: ReasonablyForeseeableMisuse
display: table
columns: name, misuseContext, foreseeableBasis, doc
sort: name
empty: "No ReasonablyForeseeableMisuse defined."
```

> **Authoring guidance:** A use error is part of normal use: the user meant to do it right. Abnormal use is a deliberate act that no further design of the user interface can reasonably prevent. Do not call an error abnormal use to leave it out of the analysis.

---

## 4. Critical Tasks

```memo-query
kind: [ClinicalStep, OperativeAction, CriticalTask]
display: table
columns: name, potentialHarm, severityIfFailed, criticality, doc
sort: severityIfFailed
empty: "No steps defined."
```

> **Authoring guidance:** FDA calls a user task critical when doing it wrong, or not doing it, would or could cause serious harm to the patient or user. Harm includes compromised medical care. Decide by severity, not by probability.

### 4.1 Severity Levels

```memo-query
kind: RiskMatrix
display: table
columns: name, doc
sort: name
empty: "No RiskMatrix defined."
```

| Level | Meaning |
| --- | --- |
| _TBD_ | _TBD_ |

---

## 5. Risk Controls

```memo-query
kind: [RiskControlMeasure, Requirement]
except: CyberMitigation
display: table
columns: name, kind, layer, doc
sort: name
empty: "No usability-related risk controls defined."
```

What each control mitigates:

```memo-query
select: relationships
kind: mitigates
display: table
columns: source, target, target.kind
sort: source
empty: "No risk control is linked to what it mitigates."
```

> **Authoring guidance:** Choose controls in this order: a design that prevents the error, a protective measure such as an alarm, then information and training.

---

## 6. Analysis Table

One row for each use error of each task. List the tasks that are not critical too.

| Task | Possible use error | Hazardous situation | Potential harm | Severity | Critical? | Risk control | How its effect is tested |
| --- | --- | --- | --- | --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ |

---

## 7. Scenarios for the Summative Evaluation

| Hazard-related use scenario | Tasks in it | Selected? | Reason |
| --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ |

```memo-query
select: relationships
kind: testedByUsability
display: table
columns: source, source.kind, target
sort: source
empty: "No task or interface element is linked to a usability test. Add TestedByUsability links."
```

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
