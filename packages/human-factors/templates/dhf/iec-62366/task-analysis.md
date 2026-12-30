---
id: task-analysis
title: Task Analysis
category: Verification & Validation
standard: IEC 62366-1:2015+AMD1:2020
clauses: ["5.2", "5.3", "5.4"]
required_for: ["CE", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This document lists the tasks that users do with **{{project.product}}**, on screens and on the equipment, and finds the tasks where an error matters most.

### 1.1 What Belongs in This Document
- Tasks and steps, with what the user sees, decides and does.
- The part of the device each task acts through.
- Critical tasks.
- Known use problems of similar devices.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Severity, risk controls and their verification** → *Use-Related Risk Analysis* (`iec-62366/urra`).
- **Users and environments** → *Intended Use and Indications for Use Specification* (`iec-62366/use-spec`).
- **Layout and behaviour of the user interface** → *User Interface Specification* (`iec-62366/ui-spec`).
- **Test results** → *Summative Usability Evaluation Report* (`iec-62366/summative-eval`).

> **Regulatory basis:** IEC 62366-1 §5.2 to §5.4. FDA's guidance *Content of Human Factors Information in Medical Device Marketing Submissions* (May 2026), section V, asks for known use problems (section 4 of its report) and for the critical tasks (section 7).

---

## 2. User Tasks

```memo-query
kind: [ClinicalStep, OperativeAction]
display: table
columns: name, taskGoal, trigger, frequencyOfUse, automated, layer, doc
sort: name
empty: "No steps defined."
```

### 2.1 What the User Perceives, Decides and Does

```memo-query
kind: [ClinicalStep, OperativeAction]
display: table
columns: name, perceptualCue, feedbackExpected, preCondition, postCondition, expectedDuration, expectedDifficulty
sort: name
empty: "No steps defined."
```

> **Authoring guidance:** For each step ask: what can the user miss, misread, forget or do wrongly? Include steps outside treatment: unpacking, setup, cleaning, alarms, and repair.

### 2.2 What Each Task Acts Through

A task acts through a physical or software interface when it is allocated to one:

```memo-query
kind: [ClinicalStep, OperativeAction]
traverse: outgoing allocatedTo
display: table
columns: name, kind, layer, doc
sort: name
empty: "No tasks are allocated to an interface element. Add AllocatedTo links from the step to the UI, operator interface, or port the task acts through."
```

### 2.3 Operator-Facing Boundary Elements

```memo-query
kind: [UserInterface, OperatorInterfaceElement, LogicalInterface, PhysicalInterface, PhysicalPort]
display: grouped
group_by: component
columns: name, kind, layer, doc
sort: name
empty: "No user interface or operator interface elements defined."
```

```memo-query
kind: MemoPort
except: [LogicalPort, PhysicalPort, SoftwarePort]
display: count
label: Ports not listed, because their type does not say whether they are physical, logical or software
```

> **Authoring guidance:** The count must be 0 before release. Give each of these ports a type under `PhysicalPort` if a person can touch or see it, and one under `LogicalPort` or `SoftwarePort` if not.

---

## 3. Critical Tasks

### 3.1 Harm if a Task Fails

```memo-query
kind: [ClinicalStep, OperativeAction, CriticalTask]
display: table
columns: name, potentialHarm, severityIfFailed, criticality, doc
sort: severityIfFailed
empty: "No steps defined."
```

### 3.2 Hazardous Situations That Tasks Can Cause

```memo-query
kind: [ClinicalStep, OperativeAction]
traverse: outgoing causes
display: table
columns: name, kind, layer, doc
sort: name
empty: "No hazardous situations linked to user tasks. Add Causes links (causeKind = useErrorLeadsToHazard) from the step to HazardousSituation."
```

### 3.3 Critical Task List

| Task | Harm if done wrong or not done | Severity | Critical? |
| --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ |

> **Authoring guidance:** FDA calls a user task critical when doing it wrong, or not doing it, would or could cause serious harm to the patient or user. Harm includes compromised medical care. Decide by severity, not by probability, because the probability of a use error is hard to estimate.

---

## 4. Task Flow

Show the order of the tasks, the decisions, and what the user does in parallel. Use the workflow and scenario diagrams of the model.

```memo-query
kind: [ClinicalScenario, OperativeScenario]
except: AttackPath
display: table
columns: name, kind, layer, doc
sort: name
empty: "No scenario defined."
```

---

## 5. Known Use Problems

| Device: earlier model, or similar | Problem | Source | What this design does about it |
| --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ |

> **Authoring guidance:** Search complaints, FDA's MAUDE database, recalls, field safety notices and literature. If you find none, say so and name the sources.

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
