---
id: vv-report
title: Verification and Validation Report
category: Verification & Validation
standard: 21 CFR Part 820
clauses: ["820.10(c)", "ISO 13485:2016 §7.3.6", "ISO 13485:2016 §7.3.7"]
required_for: ["FDA_510k", "FDA_PMA", "CE"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose

This V&V Report documents the results of all verification and validation activities for **{{project.product}}**.

---

## 2. Summary

Summary metrics computed live from the model:

```memo-query
kind: VerificationCase
display: count
label: Total test cases
```

```memo-query
kind: [VerificationCase, ValidationCase]
display: count
label: V&V activities
```

---

## 3. Verification Results

### 3.1 Test Results by Requirement

```memo-query
kind: VerificationCase
display: table
columns: name, kind, layer, doc
sort: name
empty: "No verification activities defined."
```

---

## 4. Validation Results

Results of the validation activities are summarized below:

```memo-query
kind: ValidationCase
display: table
columns: name, layer, doc
sort: name
empty: "No validation activities defined."
```

---

## 5. Known Anomalies and Deviations

Record any anomalies, deviations from plan, and their disposition, including rationale for acceptance of unresolved anomalies.

_[TODO: List any unresolved anomalies and provide justification for acceptance]_

---

## 6. V&V Conclusion

State the overall verification and validation conclusion for **{{project.product}}**, including any conditions, limitations, or required follow-up actions.

_[TODO: State whether the device meets all design inputs and is fit for intended use]_

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}
