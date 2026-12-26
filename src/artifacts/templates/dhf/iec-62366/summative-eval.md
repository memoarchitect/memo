---
id: summative-eval
title: Summative Usability Evaluation Report
category: Verification & Validation
standard: IEC 62366-1:2015+AMD1:2020
clauses: ["5.5", "5.7", "5.9"]
required_for: ["CE", "FDA_510k", "FDA_PMA", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This report records the summative evaluation of the final user interface of **{{project.product}}**. FDA calls it human factors validation testing.

### 1.1 What Belongs in This Document
- The participants, the environment and the training.
- The scenarios, with their critical tasks.
- Each use error, close call and difficulty, with its root cause.
- Residual use-related risk, and the conclusion.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Selection of the scenarios** → *Use-Related Risk Analysis* (`iec-62366/urra`).
- **Evaluations during development** → *Formative Usability Evaluation Report* (`iec-62366/formative-eval`).
- **Validation of the whole device** → *Design Validation Records* (`21cfr820/design-validation`).
- **Acceptance of the overall residual risk** → *Risk Management Report* (`iso-14971/rmr`).

> **Regulatory basis:** IEC 62366-1 §5.9. FDA's guidance *Content of Human Factors Information in Medical Device Marketing Submissions* (May 2026), section V, lists the details of the validation test in section 8 of its report.

---

## 2. Test Design

| Topic | Answer |
| --- | --- |
| **Device and labeling versions, and how they differ from the final product** | _TBD_ |
| **Test type (simulated use, actual use or clinical study), and the reason** | _TBD_ |
| **Test environment and conditions of use** | _TBD_ |
| **Training given, and how it compares with real training** | _TBD_ |
| **Time between training and test** | _TBD_ |
| **Protocol, scripts and forms (attached)** | _TBD_ |

### 2.1 Test Participants

| User group | Number | How they were selected | How they represent the intended users |
| --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ |

> **Authoring guidance:** Do not use employees or people who helped with the design. FDA's 2016 human factors guidance suggests at least 15 participants from each distinct user group, and participants who live in the United States for a US submission.

---

## 3. Test Scenarios

```memo-query
kind: [ClinicalUseCase, OperationalUseCase, ValidationCase]
display: table
columns: name, kind, layer, doc
sort: name
empty: "No validation scenarios defined."
```

### 3.1 Summative Test Cases

```memo-query
kind: ValidationCase
where: validationMethod == "ValidationMethodKind::summativeUsabilityTest"
display: table
columns: name, userParticipation, clinicalContext, acceptanceCriteria, doc
sort: name
empty: "No validation case uses a summative usability test."
```

### 3.2 Tasks and Elements Tested

```memo-query
select: relationships
kind: testedByUsability
display: table
columns: source, source.kind, target
sort: source
empty: "No task or interface element is linked to a usability test. Add TestedByUsability links."
```

### 3.3 Success Criteria

| Scenario | Task | Critical? | Success means | Knowledge question, if the task cannot be observed |
| --- | --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ |

---

## 4. Results

### 4.1 Task Results

| Task | Participants | Success | Success with difficulty | Close calls | Use errors |
| --- | --- | --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ |

> **Authoring guidance:** Report the numbers, but do not set a pass rate for critical tasks: one use error that can cause serious harm needs an analysis, even when all other participants succeeded. Task time matters only when it affects safety.

### 4.2 Use Errors, Close Calls and Difficulties

| Participant | Task | What happened | What the participant said | Root cause | Harm that could follow |
| --- | --- | --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ |

Use errors in the model:

```memo-query
kind: UseError
display: table
columns: name, errorCategory, severity, rootCauseType, doc
sort: name
empty: "No UseError defined."
```

### 4.3 Assessment of Each Scenario

| Scenario | Assessment | Reason |
| --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ |

---

## 5. Analysis of Residual Risk

| Use error | Can the design reduce the risk further? | Why, or why not | Benefit against this residual risk |
| --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ |

### 5.1 Changes Made After the Test

| Change to the user interface | Reason | Tested again? |
| --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ |

---

## 6. Conclusions

| Topic | Answer |
| --- | --- |
| **Can the intended users use the device for its intended uses, in the expected environments, without serious use errors?** | _TBD_ |
| **New use errors or hazards found, and where they are analysed** | _TBD_ |
| **Results that go to post-market surveillance** | _TBD_ |

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
