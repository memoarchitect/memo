---
id: design-validation
title: Design Validation Records
category: Verification & Validation
standard: 21 CFR Part 820
clauses: ["820.10(c)", "ISO 13485:2016 §7.3.7"]
required_for: ["FDA_510k", "FDA_PMA"]
---

{{include:shared/snippets/document-control-header.md}}

---

## 1. Purpose

Documents design validation confirming the device meets user needs and intended use for **{{project.product}}** per 21 CFR 820.10(c) and ISO 13485:2016 §7.3.7.

---

## 2. Validation Plan Reference

Reference the validation plan governing these activities and note any deviations from it.

_[TODO: Reference V&V Plan]_

---

## 3. Clinical/Bench Validation

Describe clinical or bench validation activities demonstrating conformity with user needs under actual or simulated use conditions.

```memo-query
kind: ValidationCase
display: table
columns: name, layer, doc
sort: name
empty: "No validation activities defined."
```

---

## 4. User Need Coverage

Coverage of user needs by validation activities, computed live from the model:

```memo-query
kind: [Requirement, Need]
display: table
columns: name, layer, doc
empty: "No user needs defined."
```

---

## 5. Conclusion

Summarize the outcome and state the overall conclusion, including any conditions or follow-up actions.

_[TODO: State validation conclusion — device meets intended use for intended users]_

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}
