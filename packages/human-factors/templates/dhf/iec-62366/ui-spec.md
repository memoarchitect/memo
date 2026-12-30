---
id: ui-spec
title: User Interface Specification
category: Needs & Requirements
standard: IEC 62366-1:2015+AMD1:2020
clauses: ["5.6"]
required_for: ["CE", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This document specifies the user interface of **{{project.product}}**: everything the user sees, hears, touches or reads. It includes hardware controls, screens, alarms, labels, instructions and training.

### 1.1 What Belongs in This Document
- User interface requirements that can be tested.
- Screens, controls, displays and connectors.
- Alarms and messages.
- Labels and markings on the device.
- Whether accompanying documents and training are needed.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Text of the labels and symbols** → *Labeling Specification and Symbols Checklist* (`labeling/labeling-spec`).
- **Instructions** → *Instructions for Use* (`labeling/ifu`).
- **Why a control is needed** → *Use-Related Risk Analysis* (`iec-62366/urra`).
- **Software behaviour behind the screens** → *Software Requirements Specification* (`iec-62304/srs`).

> **Regulatory basis:** IEC 62366-1 §5.6. FDA's guidance *Content of Human Factors Information in Medical Device Marketing Submissions* (May 2026), section V, describes the user interface in section 3 of its report. IEC 60601-1-8 covers alarm systems of medical electrical equipment.

---

## 2. User Interface Elements

```memo-query
kind: UserInterface
display: table
columns: name, modality, uiTechnology, layer, doc
sort: name
empty: "No UserInterface elements defined."
```

### 2.1 Controls and Indicators on the Equipment

```memo-query
kind: OperatorInterfaceElement
display: table
columns: name, formKind, legendText, actuationForce, tactileFeedback, guardedAgainstInadvertentActuation, doc
sort: name
empty: "No OperatorInterfaceElement defined."
```

---

## 3. Requirements for the User Interface

```memo-query
kind: Requirement
where: requirementType == "RequirementTypeKind::usability"
display: table
columns: name, acceptanceCriteria, doc
sort: name
empty: "No usability requirements defined. Add Requirement elements with requirementType = usability."
```

> **Authoring guidance:** Write requirements that can be tested: character height, contrast, sound level, the time a message stays. Trace each one to a use error or a user need.

---

## 4. Screen and Mode Specifications

```memo-query
kind: UIElement
display: table
columns: name, formKind, labelText, informationContent, unitsDisplayed, inputConstraints, defaultValue, visibilityCondition, doc
sort: name
empty: "No UIElement defined."
```

| Screen or mode | Picture | How the user reaches it and leaves it | What the user can do | What the device answers |
| --- | --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ |

---

## 5. Alerts and Alarms

```memo-query
kind: NotificationSpec
display: table
columns: name, priority, visualNotification, audioNotification, doc
sort: name
empty: "No NotificationSpec defined."
```

| Condition | Priority | What the user sees | What the user hears | Can it be silenced, and for how long? | What the user must do |
| --- | --- | --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ |

---

## 6. Labels on the Device

| Label, marking or symbol | Place on the device | Meaning | Readable from |
| --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ |

---

## 7. Accompanying Documents and Training

| Topic | Answer |
| --- | --- |
| **Are instructions needed for safe use?** | _TBD_ |
| **Is training needed for safe use?** | _TBD_ |
| **Risk controls that depend on the instructions or on training** | _TBD_ |

---

## 8. Changes Against an Earlier Device

| Part of the user interface | Earlier device | This device | Description of the change |
| --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ |

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
