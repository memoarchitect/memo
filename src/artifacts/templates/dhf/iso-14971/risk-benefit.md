---
id: risk-benefit
title: Risk-Benefit Analysis
category: Risk & Safety
disciplines: ["disciplineSafetyRisk"]
standard: ISO 14971:2019
clauses: ["7.4", "8"]
required_for: ["CE", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This analysis weighs the medical benefits of **{{project.product}}** against the risks that remain after control. ISO 14971 §7.4 asks for it when a residual risk is not acceptable by the plan's criteria and cannot be reduced further. The EU MDR asks for a benefit-risk determination for every device.

### 1.1 What Belongs in This Document
- The benefits, with their size, likelihood and duration.
- The residual risks that need weighing, one by one.
- The other treatments available, with their benefits and risks.
- The conclusion, and who made it.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Risk estimates and controls** → *Hazard Analysis Report* (`iso-14971/har`).
- **Appraisal of clinical data** → *Clinical Evaluation Report* (`eu-mdr/cer`).
- **The conclusion on all risks together** → *Risk Management Report* (`iso-14971/rmr`).

---

## 2. Medical Benefits

```memo-query
kind: Benefit
display: table
columns: name, beneficialOutcome, beneficiary, clinicalSignificance, supportingEvidence
sort: name
empty: "No Benefit defined."
```

| Benefit | How large? | How likely? | How long does it last? | How sure are we? |
| --- | --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ |

---

## 3. Residual Risks

### 3.1 Risk After Control

```memo-query
kind: Risk
except: CyberRisk
display: table
columns: name, residualProbabilityEstimate, residualSeverityEstimate, residualRiskZone, reducedAsFarAsPossible, benefitOutweighsRisk
sort: name
empty: "No Risk defined."
```

### 3.2 Hazards Behind the Risks

```memo-query
kind: Hazard
except: CyberHazard
display: table
columns: name, hazardType, doc, layer
sort: name
empty: "No hazards defined."
```

### 3.3 Risks Where More Control Was Not Practicable

| Risk | Controls considered and rejected | Reason |
| --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ |

---

## 4. Comparison With Other Options

| Option | Benefits | Risks | Source |
| --- | --- | --- | --- |
| _Current practice_ | _TBD_ | _TBD_ | _TBD_ |
| _No treatment_ | _TBD_ | _TBD_ | _TBD_ |

---

## 5. Weighing

```memo-query
select: relationships
kind: weighedAgainst
display: table
columns: source, target
sort: source
empty: "No benefit is weighed against a risk in the model."
```

| Risk | Benefit it is weighed against | Does the benefit outweigh it? | Reason and evidence |
| --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ |

Cost and business reasons are not benefits here.

---

## 6. Conclusion

_State the conclusion and its limits. If the benefits do not outweigh a risk, change the design or narrow the intended use._

| Decided by | Clinical competence | Date |
| --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ |

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
