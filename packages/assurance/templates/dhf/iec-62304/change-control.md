---
id: change-control
title: Software Change Control Log
category: Project Management & Planning
standard: IEC 62304:2006+AMD1:2015
clauses: ["6", "6.1", "6.2", "6.2.3", "6.2.4", "6.2.5", "6.3", "7.4", "8.2", "8.2.1", "8.2.4", "8.3", "9.5"]
required_for: ["CE", "FDA_510k", "FDA_PMA", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This log records the changes to the software of **{{project.product}}**, the assessment and approval of each one, and the versions that result.

### 1.1 What Belongs in This Document
- Change requests, with their effect on safety, requirements, design and tests.
- Approval of each change.
- The history of software versions.
- How feedback and problems lead to changes.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Changes to the whole device** → *Design Change Record* (`21cfr820/change-record`).
- **The configuration management plan** → *Software Development Plan* (`iec-62304/sdp`).
- **Regression tests** → *Software System Test Plan* (`iec-62304/system-test`).
- **Failures that need corrective action** → *Nonconformance and CAPA Record* (`iso-13485/capa-record`).

> **Regulatory basis:** IEC 62304 clause 6 (maintenance), clause 8 (configuration management) and §7.4 (risk of changes). FDA's guidance on device software functions (2023), section VI.I, recommends a software version history at both documentation levels.

---

## 2. Change Requests

```memo-query
kind: ChangeRequest
display: table
columns: name, changeType, impactAssessment, approvalStatus, doc
sort: name
empty: "No ChangeRequest defined."
```

### 2.1 Releases Affected

```memo-query
select: relationships
kind: affectsRelease
display: table
columns: source, target
sort: source
empty: "No change request or defect is linked to the release it affects."
```

### 2.2 Assessment and Approval

| Change | Reason, or problem report | Effect on safety and on existing risk controls | Requirements, design and tests affected | Verification | Approved by, date |
| --- | --- | --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ |

> **Authoring guidance:** Ask three questions of each change. Can it cause a new hazardous situation? Can it weaken an existing risk control? Does it need a new risk control? Approve the change before the work starts.

---

## 3. Software Version History

```memo-query
kind: ReleaseRecord
except: [DocumentRevision, SOUPVersion]
display: table
columns: name, softwareVersion, revision, codeTag, releaseDate, status
sort: name
empty: "No ReleaseRecord defined."
```

| Version tested | Date | Changes since the version tested before it | Released? | Submission number, if cleared or approved |
| --- | --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ |

> **Authoring guidance:** Start with the first version under design control. The last entry is the version in the released device. State any difference between the version tested and the version released, and its effect on safety and effectiveness.

---

## 4. Change Procedure

1. Record the change request.
2. Assess its effect on safety, requirements, design, tests, and released devices.
3. Approve or reject it, with the reason.
4. Make the change under configuration control, and repeat the activities it affects.
5. Verify the change, and test again what it may have affected.
6. Release the new version, and record what it contains.

---

## 5. Maintenance

| Topic | Answer |
| --- | --- |
| **How feedback on released software is collected and assessed** | _TBD_ |
| **Who decides that a problem affects safety** | _TBD_ |
| **When users and regulators are told** | _TBD_ |
| **How SOUP updates and patches are assessed** | _TBD_ |

---

## 6. Regulatory Assessment of the Change

| Change | New premarket submission needed? | Notified body informed? | Reason |
| --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ |

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
