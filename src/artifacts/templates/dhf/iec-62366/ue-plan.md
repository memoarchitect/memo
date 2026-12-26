---
id: ue-plan
title: Usability Engineering Plan
category: Project Management & Planning
standard: IEC 62366-1:2015+AMD1:2020
clauses: ["4", "5.7"]
required_for: ["CE", "FDA_510k", "FDA_PMA", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This plan says how usability engineering is done for **{{project.product}}**, by whom, and how the user interface is evaluated.

### 1.1 What Belongs in This Document
- The usability activities, their order and who does them.
- The plan for formative evaluations.
- The plan for the summative evaluation.
- How the results feed the design and the risk management file.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Users, environments and intended use** → *Intended Use and Indications for Use Specification* (`iec-62366/use-spec`).
- **Tasks and use errors** → *Task Analysis* (`iec-62366/task-analysis`).
- **Use-related risks** → *Use-Related Risk Analysis* (`iec-62366/urra`).
- **The user interface** → *User Interface Specification* (`iec-62366/ui-spec`).
- **Results** → *Formative Usability Evaluation Report* (`iec-62366/formative-eval`).

> **Regulatory basis:** IEC 62366-1 clause 4 and §5.7. FDA's guidance *Content of Human Factors Information in Medical Device Marketing Submissions* (May 2026) sets three submission categories that decide what is submitted.

---

## 2. Intended Users

```memo-query
kind: User
display: table
columns: name, userPopulation, clinicalRole, intendedQualification, intendedTraining, impairmentConsiderations, layCaregiver
sort: name
empty: "No User defined."
```

---

## 3. Intended Use Environment

```memo-query
kind: UseEnvironment
display: table
columns: name, lighting, noise, vibration, temperatureRange, mobility, infectionControlConstraints
sort: name
empty: "No UseEnvironment defined."
```

---

## 4. Use Cases and Tasks in Scope

```memo-query
kind: [ClinicalUseCase, OperationalUseCase, ClinicalStep, OperativeAction]
display: table
columns: name, kind, layer, doc
sort: name
empty: "No use cases or user activities defined."
```

---

## 5. Activities

| Activity | Document | Responsible | When |
| --- | --- | --- | --- |
| Describe users, environments and intended use | `iec-62366/use-spec` | _TBD_ | _TBD_ |
| Analyse the tasks | `iec-62366/task-analysis` | _TBD_ | _TBD_ |
| Analyse the use-related risks | `iec-62366/urra` | _TBD_ | _TBD_ |
| Specify the user interface | `iec-62366/ui-spec` | _TBD_ | _TBD_ |
| Evaluate during development | `iec-62366/formative-eval` | _TBD_ | _TBD_ |
| Evaluate the final design | `iec-62366/summative-eval` | _TBD_ | _TBD_ |

> **Authoring guidance:** Match the effort to the severity of the harm that use errors can cause. Give the reason when you leave out an activity. Name the qualification of the people who do the evaluations.

### 5.1 User Interface of Unknown Provenance

| Topic | Answer |
| --- | --- |
| **Is any part of the user interface older than this process, and unchanged?** | _TBD_ |
| **How its use-related risks are evaluated** | _TBD_ |

---

## 6. Usability Testing Plan

### 6.1 Formative Evaluation

| Evaluation | Method | Part of the user interface | Question to answer | When |
| --- | --- | --- | --- | --- |
| _1_ | _Walkthrough, expert review or simulated use_ | _TBD_ | _TBD_ | _TBD_ |

### 6.2 Summative Evaluation

```memo-query
kind: ValidationCase
where: validationMethod == "ValidationMethodKind::summativeUsabilityTest"
display: table
columns: name, userParticipation, clinicalContext, acceptanceCriteria, doc
sort: name
empty: "No validation case uses a summative usability test."
```

| Topic | Answer |
| --- | --- |
| **Scenarios, and why these were chosen** | _TBD_ |
| **User groups, and the number of participants from each** | _TBD_ |
| **Test environment** | _TBD_ |
| **Training and time between training and test** | _TBD_ |
| **Success criterion of each task** | _TBD_ |
| **Data collected: observation, questions, interviews** | _TBD_ |

> **Authoring guidance:** FDA's 2016 human factors guidance suggests at least 15 participants from each distinct user group. The number must be justified for your users. Test the final design, with the final labeling and packaging, with people who represent the intended users.

---

## 7. User Interface Elements

```memo-query
kind: UserInterface
display: table
columns: name, modality, uiTechnology, layer, doc
sort: name
empty: "No UserInterface elements defined."
```

---

## 8. FDA Submission Category

| Question | Answer and reason |
| --- | --- |
| Does the submission modify an existing device? | _TBD_ |
| Does the change affect the user interface, users, uses, environments, training or labeling? | _TBD_ |
| Are there critical tasks, or new or affected ones? | _TBD_ |
| Should human factors validation data be submitted? | _TBD_ |
| Category: 1, 2 or 3 | _TBD_ |

> **Authoring guidance:** Category 1: a conclusion and a summary. Category 2: also the users, the user interface, known use problems, and a rationale. Category 3: the full report with the use-related risk analysis and the validation test.

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
