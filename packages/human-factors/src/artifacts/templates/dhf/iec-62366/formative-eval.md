---
id: formative-eval
title: Formative Usability Evaluation Report
category: Verification & Validation
standard: IEC 62366-1:2015+AMD1:2020
clauses: ["5.7", "5.8"]
required_for: ["CE", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This report records a formative evaluation of the user interface of **{{project.product}}**. It looks for strengths, weaknesses and unexpected use errors while the design can still change.

### 1.1 What Belongs in This Document
- What was evaluated, with whom, and how.
- Findings and use errors.
- Design changes that follow.
- What the summative evaluation should cover.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **The evaluation plan** → *Usability Engineering Plan* (`iec-62366/ue-plan`).
- **Evidence that the final design is safe to use** → *Summative Usability Evaluation Report* (`iec-62366/summative-eval`).
- **Risk ratings** → *Use-Related Risk Analysis* (`iec-62366/urra`).

> **Regulatory basis:** IEC 62366-1 §5.7 and §5.8. FDA's guidance *Content of Human Factors Information in Medical Device Marketing Submissions* (May 2026), section V, summarizes these evaluations in section 5 of its report.

---

## 2. What Was Evaluated

| Topic | Answer |
| --- | --- |
| **Prototype or software version** | _TBD_ |
| **Parts of the user interface** | _TBD_ |
| **Questions the evaluation had to answer** | _TBD_ |

```memo-query
kind: UserInterface
display: table
columns: name, modality, uiTechnology, layer, doc
sort: name
empty: "No UserInterface elements defined."
```

---

## 3. Method

```memo-query
kind: ValidationCase
where: validationMethod == "ValidationMethodKind::simulatedUse"
display: table
columns: name, userParticipation, clinicalContext, acceptanceCriteria, doc
sort: name
empty: "No validation case uses simulated use."
```

| Method | Evaluators or participants | User group | Environment | Date |
| --- | --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ |

---

## 4. Tasks and Scenarios

```memo-query
kind: [ClinicalUseCase, OperationalUseCase, ClinicalStep, OperativeAction]
display: table
columns: name, kind, layer, doc
sort: name
empty: "No use cases or tasks defined."
```

---

## 5. Findings

| Finding | Task | Use error, close call or difficulty | Probable cause | Possible harm |
| --- | --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ |

### 5.1 Use Errors in the Model

```memo-query
kind: UseError
display: table
columns: name, errorCategory, severity, rootCauseType, doc
sort: name
empty: "No UseError defined."
```

> **Authoring guidance:** Record use errors that nobody expected, and add them to the use-related risk analysis. Ask participants why something was difficult; do not only count errors.

---

## 6. Design Changes

| Finding | Change to the user interface | Reason if there is no change | Evaluated again? |
| --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ |

---

## 7. Conclusions

| Topic | Answer |
| --- | --- |
| **Is another formative evaluation needed?** | _TBD_ |
| **Is the user interface ready for the summative evaluation?** | _TBD_ |
| **Scenarios and tasks the summative evaluation must include** | _TBD_ |

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
