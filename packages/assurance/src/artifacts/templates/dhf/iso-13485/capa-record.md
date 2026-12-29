---
id: capa-record
title: Nonconformance and CAPA Record
category: Regulatory & Compliance
standard: ISO 13485:2016
clauses: ["8.2.2", "8.3", "8.4", "8.5.2", "8.5.3", "21 CFR Part 820 §820.10", "21 CFR Part 820 §820.35(a)"]
required_for: ["FDA_510k", "FDA_PMA", "CE", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This record follows one nonconformance of **{{project.product}}**, or one possible cause of a nonconformance, from discovery to proof that the action worked. Make one copy for each case.

### 1.1 What Belongs in This Document
- What was found, where, and which units it affects.
- The decision on the nonconforming product.
- The cause, and the evidence for it.
- The corrective or preventive action, its checks and its proof of effect.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **The procedure and its time limits** → the quality system procedure.
- **The design change itself** → *Design Change Record* (`21cfr820/change-record`) or *Software Change Control* (`iec-62304/change-control`).
- **Trends over many cases** → *Periodic Safety Update Report* (`eu-mdr/psur`).

> **Regulatory basis:** The former 21 CFR 820.90 and 820.100 no longer exist. FDA now applies ISO 13485 clauses 8.3, 8.5.2 and 8.5.3 through 21 CFR 820.10. *Correction* fixes the item found, *corrective action* removes the cause of something that happened, and *preventive action* removes the cause of something that could happen.

---

## 2. Case

| Item | Content |
| --- | --- |
| **Case number** | _TBD_ |
| **Type** | _Nonconforming product, corrective action, or preventive action_ |
| **Source** | _Complaint, inspection, audit, test, service, supplier, trend_ |
| **Date found and by whom** | _TBD_ |
| **Owner** | _TBD_ |

### 2.1 Open Change Requests in the Model

```memo-query
kind: ChangeRequest
where: changeType == "ChangeTypeKind::corrective"
display: table
columns: name, doc, impactAssessment, approvalStatus
sort: name
empty: "No corrective ChangeRequest defined."
```

```memo-query
kind: ChangeRequest
where: changeType == "ChangeTypeKind::preventive"
display: table
columns: name, doc, impactAssessment, approvalStatus
sort: name
empty: "No preventive ChangeRequest defined."
```

---

## 3. Description and Extent

| Question | Answer |
| --- | --- |
| **What is wrong, against which requirement?** | _TBD_ |
| **Which lots, serial numbers or software versions?** | _TBD_ |
| **Where are they now?** | _In production, in stock, delivered_ |
| **Could other products or processes have the same problem?** | _TBD_ |

---

## 4. Immediate Control

| Step | Decision | By and date |
| --- | --- | --- |
| **Identify and separate** | _TBD_ | _TBD_ |
| **Disposition** | _Rework, scrap, return, or accept by concession_ | _TBD_ |
| **Reason for a concession** | _Must be justified, approved, and meet regulatory requirements_ | _TBD_ |
| **Rework: effect on the product, and checks repeated** | _TBD_ | _TBD_ |
| **If delivered: action toward users** | _TBD_ | _TBD_ |

### 4.1 Must It Be Reported?

Decide this first. The time limits run while the cause is still unknown.

| Report | Needed? | Reason |
| --- | --- | --- |
| **US medical device report (21 CFR Part 803)** | _TBD_ | _TBD_ |
| **US correction or removal (21 CFR Part 806)** | _TBD_ | _TBD_ |
| **EU serious incident or field safety corrective action (MDR Article 87)** | _TBD_ | _TBD_ |
| **Other markets** | _TBD_ | _TBD_ |

---

## 5. Risk Assessment

| Question | Answer |
| --- | --- |
| **Which hazardous situation can this lead to?** | _TBD_ |
| **Is it already in the risk file?** | _TBD_ |
| **Is the probability or severity there still right?** | _TBD_ |
| **Is a risk control missing or not working?** | _TBD_ |

### 5.1 Risk Controls to Check

```memo-query
kind: RiskControlMeasure
except: CyberMitigation
display: table
columns: name, controlKind, verificationStatus, effectivenessStatus
sort: name
empty: "No RiskControlMeasure defined."
```

---

## 6. Cause

| Item | Content |
| --- | --- |
| **Method** | _e.g., five whys, fault tree, comparison of good and bad units_ |
| **Cause** | _TBD_ |
| **Evidence that this is the cause** | _e.g., the fault appears and disappears with it_ |
| **Why it was not found earlier** | _TBD_ |

"Human error" is seldom a full answer. Ask what made the error easy to make.

---

## 7. Action

| Action | Kind | Owner | Due | Done |
| --- | --- | --- | --- | --- |
| _TBD_ | _Correction, corrective or preventive_ | _TBD_ | _TBD_ | _TBD_ |

If no action is taken, record the reason and who approved it.

### 7.1 Check Before It Is Put in Place

| Question | Answer and evidence |
| --- | --- |
| **Does the action harm safety, performance or conformity?** | _TBD_ |
| **Which documents, training and suppliers change?** | _TBD_ |
| **Does a change need an authority's or notified body's approval?** | _TBD_ |

---

## 8. Proof That It Worked

Set the criterion before the action starts.

| Criterion | Data and period | Result | Effective? |
| --- | --- | --- | --- |
| _e.g., no repeat in the next 200 units_ | _TBD_ | _TBD_ | _TBD_ |

---

## 9. Closure

| Check | Done |
| --- | --- |
| All actions finished, with evidence | _TBD_ |
| Risk file updated, or no change needed | _TBD_ |
| Information passed to the people responsible for quality | _TBD_ |
| Result put forward for management review | _TBD_ |

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
