---
id: risk-matrix
title: Risk Matrix
category: Risk & Safety
standard: ISO 14971:2019
clauses: ["5", "6"]
required_for: ["CE", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

---

## Risk Matrix

This matrix shows the distribution of identified hazards across severity and probability levels.

```memo-query
kind: Hazard
display: matrix
row_kind: kind
col_kind: layer
empty: "No hazards defined."
```

### Hazard Coverage by Layer

```memo-query
kind: [Hazard, HazardousSituation, Harm]
display: grouped
group_by: layer
columns: name, kind, doc
empty: "No risk elements defined."
```

---

## Risk Control Coverage

This section is generated from the system model. The table below lists the **Risk Control Coverage** elements currently defined:

```memo-query
kind: RiskControlMeasure
display: table
columns: name, layer, doc
sort: name
empty: "No risk controls defined."
```

---

{{include:shared/snippets/revision-history-table.md}}
