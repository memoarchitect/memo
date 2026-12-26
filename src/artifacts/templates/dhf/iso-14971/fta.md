---
id: fta
title: Fault Tree Analysis
category: Risk & Safety
disciplines: ["disciplineSafetyRisk"]
standard: ISO 14971:2019
clauses: ["5.4", "5.5", "IEC 61025:2006 §5", "IEC 61025:2006 §6", "IEC 61025:2006 §7"]
required_for: ["CE"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This Fault Tree Analysis (FTA) starts from an unwanted event of **{{project.product}}** and works down to the combinations of faults that can cause it. It completes the FMEA, which looks at one failure at a time.

### 1.1 What Belongs in This Document
- The top events chosen, and why.
- The trees, with their gates and basic events.
- The minimal cut sets, and single faults that alone cause a top event.
- Causes that could defeat two safeguards at once.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Single failure modes and their effects** → *FMEA* (`iso-14971/fmea`).
- **Severity and acceptance** → *Hazard Analysis Report* (`iso-14971/har`).

---

## 2. Top Events

```memo-query
kind: FaultTree
display: table
columns: name, topEventDescription, analysisScope, doc
sort: name
empty: "No FaultTree defined."
```

### 2.1 Harms They Can Lead To

```memo-query
kind: Harm
display: table
columns: name, severity, clinicalImpact, reversibility, layer, doc
sort: name
empty: "No harm elements defined. Add Harm elements to the model."
```

---

## 3. Hazards and Hazardous Situations

```memo-query
kind: [Hazard, HazardousSituation]
except: CyberHazard
display: grouped
group_by: layer
columns: name, kind, doc
sort: name
empty: "No hazards or hazardous situations defined."
```

---

## 4. Fault Trees

### 4.1 Diagram

Name the project's own fault tree view here.

{{diagram:fta-diagram}}

### 4.2 Events and Gates

```memo-query
kind: FaultTreeNode
display: table
columns: name, eventKind, gateKind, probability, failureRate, exposureTime, doc
sort: name
empty: "No FaultTreeNode defined."
```

### 4.3 Inputs to Each Gate

```memo-query
select: relationships
kind: inputToGate
display: table
columns: source, target
sort: source
empty: "No InputToGate link defined."
```

| Assumption or data source | Used for |
| --- | --- |
| _TBD_ | _TBD_ |

---

## 5. Cut Sets and Recommendations

### 5.1 Minimal Cut Sets

```memo-query
kind: MinimalCutSet
display: table
columns: name, cutSetOrder, probability, involvedEvents, significance
sort: name
empty: "No MinimalCutSet defined."
```

A cut set of order 1 is a single fault that causes the top event alone. Each one needs a control or a reason.

### 5.2 Common Causes

| Events assumed to be independent | Shared cause that could defeat both | Result |
| --- | --- | --- |
| _TBD_ | _Power, clock, software, temperature, maintenance_ | _TBD_ |

### 5.3 Recommendations

| Cut set | Recommendation | Risk control | Status |
| --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ |

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
