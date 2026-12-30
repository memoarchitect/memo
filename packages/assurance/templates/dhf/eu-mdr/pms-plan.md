---
id: pms-plan
title: Post-Market Surveillance Plan
category: Cybersecurity & Post-Market
standard: Regulation (EU) 2017/745
clauses: ["Article 83", "Article 84", "Regulation (EU) 2017/745 §Annex III §1.1", "Article 88", "ISO 13485:2016 §8.2.1", "ISO 14971:2019 §10", "ISO/TR 20416:2020 §5", "ISO/TR 20416:2020 §6", "ISO/TR 20416:2020 §7"]
required_for: ["CE", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This plan sets out how information about **{{project.product}}** in use is collected, assessed and acted on. It covers the content that Annex III Section 1.1 of the EU MDR asks for.

### 1.1 What Belongs in This Document
- The sources of information, and how actively each is searched.
- The methods, indicators and limits used to judge the data.
- How complaints are investigated and trends found.
- How corrective action is started and affected devices are traced.
- Communication with authorities, the notified body, distributors and users.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Security monitoring and vulnerabilities** → *Cybersecurity Postmarket Surveillance* (`fda-cybersecurity/postmarket-surveillance`).
- **Clinical follow-up methods** → *PMCF Plan* (`eu-mdr/pmcf-plan`).
- **Results** → *Periodic Safety Update Report* (`eu-mdr/psur`), or the post-market surveillance report for class I (Article 85).
- **One corrective action** → *Nonconformance and CAPA Record* (`iso-13485/capa-record`).

---

## 2. Devices Covered

```memo-query
kind: RegulatedDevice
display: table
columns: name, jurisdiction, submissionId, doc
sort: name
empty: "No RegulatedDevice defined."
```

| Item | Content |
| --- | --- |
| **Risk class** | _TBD_ |
| **Expected lifetime** | _TBD_ |
| **Similar devices used for comparison** | _TBD_ |
| **Period covered** | _TBD_ |

---

## 3. Surveillance Activities

```memo-query
kind: PostmarketProcess
display: table
columns: name, processKind, owner, cadence, serviceLevelTarget, doc
sort: name
empty: "No PostmarketProcess defined."
```

### 3.1 Sources

```memo-query
kind: PostMarketSurveillance
display: table
columns: name, surveillanceKind, dataSource, reportingObligation, doc
sort: name
empty: "No PostMarketSurveillance defined."
```

Annex III names the sources below. Give a reason for any that is left out.

| Source | How it is collected | How often | Owner |
| --- | --- | --- | --- |
| Serious incidents and field safety corrective actions | _TBD_ | _TBD_ | _TBD_ |
| Non-serious incidents and side-effects | _TBD_ | _TBD_ | _TBD_ |
| Trend reports | _TBD_ | _TBD_ | _TBD_ |
| Literature, databases and registers | _TBD_ | _TBD_ | _TBD_ |
| Complaints and feedback from users, distributors and importers | _TBD_ | _TBD_ | _TBD_ |
| Public information about similar devices | _TBD_ | _TBD_ | _TBD_ |

---

## 4. Assessment

### 4.1 Indicators and Limits

Take each limit from the probability used in the risk file, so that field data can show the estimate to be wrong.

| Indicator | Linked risk | Expected value and source | Limit that needs action | Method |
| --- | --- | --- | --- | --- |
| _e.g., failures for each 1,000 uses_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ |

### 4.2 Risks to Watch

```memo-query
kind: Risk
except: CyberRisk
display: table
columns: name, residualSeverityEstimate, residualProbabilityEstimate, residualRiskZone, benefitOutweighsRisk, disclosureLocation
sort: name
empty: "No Risk defined."
```

### 4.3 Trend Reporting (Article 88)

| Item | Method |
| --- | --- |
| **Events counted** | _Non-serious incidents and expected side-effects that could affect the benefit-risk ratio_ |
| **Baseline and period** | _TBD_ |
| **Test for a significant increase** | _Statistical method and level_ |
| **Who decides and reports** | _TBD_ |

### 4.4 Complaint Investigation

State the steps, the time limits, and the point at which a complaint becomes a possible reportable event.

---

## 5. Action and Reporting

| Event | Time limit | Report to | Source |
| --- | --- | --- | --- |
| Serious public health threat | 2 days | Competent authority | MDR Article 87(4) |
| Death, or unexpected serious deterioration in health | 10 days | Competent authority | MDR Article 87(5) |
| Other serious incident | 15 days | Competent authority | MDR Article 87(3) |
| Field safety corrective action | Before it is carried out, unless urgent | Competent authority | MDR Article 87(8) |
| US reportable event | 30 calendar days; 5 work days in the cases that need it | FDA | 21 CFR 803.50, 803.53 |

The limits run from the day the manufacturer becomes aware, and are the longest allowed. Add the rules of each other market.

### 5.1 Tracing Affected Devices

State how a device is traced by UDI, lot or serial number to the user who has it.

### 5.2 Communication

| Who | What | How | Owner |
| --- | --- | --- | --- |
| _Users_ | _Field safety notice_ | _TBD_ | _TBD_ |
| _Distributors and importers_ | _TBD_ | _TBD_ | _TBD_ |
| _Notified body_ | _TBD_ | _TBD_ | _TBD_ |

---

## 6. Where the Results Go

| Result | Updates |
| --- | --- |
| _New hazard, or a wrong estimate_ | _Risk management file_ |
| _New clinical data_ | _Clinical evaluation; summary of safety and clinical performance_ |
| _Use problem_ | _Usability file, instructions for use_ |
| _Failure of a part or process_ | _CAPA, design or manufacturing information_ |

---

## 7. Clinical Follow-Up

_Reference to the PMCF plan, or the reason why clinical follow-up does not apply (Annex III Section 1.1)._

---

## 8. Reports and Plan Review

| Report | Class | At least |
| --- | --- | --- |
| Post-market surveillance report | I | When needed |
| Periodic safety update report | IIa | Every 2 years |
| Periodic safety update report | IIb and III | Every year |

State when this plan is reviewed and by whom.

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
