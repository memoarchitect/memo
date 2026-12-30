---
id: incident-response
title: Cybersecurity Incident Response Plan
category: Cybersecurity & Post-Market
disciplines: ["disciplineCybersecurity"]
standard: FDA Cybersecurity Guidance
clauses: ["VI"]
required_for: ["FDA_510k", "FDA_PMA"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This plan says what to do when a cybersecurity incident affects, or may affect, **{{project.product}}**.

### 1.1 What Belongs in This Document
- How incidents are classified.
- The team and its contacts.
- The steps from detection to review.
- Reports to regulators, and messages to users.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Search for vulnerabilities, and the patch cycle** → *Post-Market Cybersecurity Surveillance Plan* (`fda-cybersecurity/postmarket-surveillance`).
- **Corrective action** → *Nonconformance and CAPA Record* (`iso-13485/capa-record`).
- **Effect on the safety risks** → *Risk Management Report* (`iso-14971/rmr`).

> **Regulatory basis:** FDA's guidance *Cybersecurity in Medical Devices* (February 2026), section VI. Reports follow 21 CFR part 803 (adverse events), 21 CFR part 806 (corrections and removals) and, in the EU, Article 87 of Regulation (EU) 2017/745.

---

## 2. Incident Classification

| Class | Description | First response |
| --- | --- | --- |
| 1 | Patients are harmed or could be harmed now | _TBD_ |
| 2 | An attack on devices in use, with no known effect on patients | _TBD_ |
| 3 | A suspected event, or an attack on company systems that serve the device | _TBD_ |

> **Authoring guidance:** Set the first response in hours. The class decides how fast you act; it does not decide whether a report is due. Section 5 decides that.

---

## 3. Response Team

```memo-query
kind: PostmarketProcess
where: processKind == "PostmarketProcessKind::incidentResponse"
display: table
columns: name, owner, cadence, serviceLevelTarget, doc
sort: name
empty: "No incident response process defined."
```

| Role | Person | Contact, also outside working hours |
| --- | --- | --- |
| Incident lead | _TBD_ | _TBD_ |
| Security | _TBD_ | _TBD_ |
| Clinical safety | _TBD_ | _TBD_ |
| Regulatory affairs | _TBD_ | _TBD_ |
| Legal and privacy | _TBD_ | _TBD_ |
| Communication with users | _TBD_ | _TBD_ |

---

## 4. Response Procedure

1. Record the event, and keep the evidence: logs, images and times.
2. Assess the effect on patients first, then on data.
3. Contain it. Before you disconnect a device, check what the patient loses.
4. Tell users what to do now.
5. Decide on reports to regulators (section 5).
6. Find the cause. Assess all versions in use and similar products.
7. Fix, verify and distribute.
8. Confirm that devices in use are updated.
9. Review the response. Update the threat model, the risk file and this plan.

---

## 5. Reports

| Rule | When a report is due | Limit | Decision and reason |
| --- | --- | --- | --- |
| 21 CFR 803.50 | The device may have caused or contributed to a death or serious injury, or a malfunction would be likely to do so if it recurred | 30 calendar days | _TBD_ |
| 21 CFR 803.53 | Action is needed to prevent an unreasonable risk of substantial harm to the public health, or FDA asks for it | 5 work days | _TBD_ |
| 21 CFR 806.10 | A correction or removal to reduce a risk to health, or to remedy a violation that may present one | 10 working days after it starts | _TBD_ |
| Regulation (EU) 2017/745, Article 87 | A serious incident, or a field safety corrective action | _15 days; 10 for a death or an unexpected serious deterioration; 2 for a serious public health threat_ | _TBD_ |
| Privacy and other cybersecurity laws | _Depends on the country_ | _TBD_ | _TBD_ |

> **Authoring guidance:** If a correction or removal is not reported under 21 CFR 806.10, keep the record and the justification that 21 CFR 806.20 asks for. Check the limits with regulatory affairs before you use this table.

---

## 6. Coordinated Vulnerability Disclosure

```memo-query
kind: PostmarketProcess
where: processKind == "PostmarketProcessKind::vulnerabilityDisclosure"
display: table
columns: name, owner, cadence, serviceLevelTarget, doc
sort: name
empty: "No vulnerability disclosure process defined."
```

| Topic | Answer |
| --- | --- |
| **Where researchers report, and a key for encrypted messages** | _TBD_ |
| **Time to the first answer** | _TBD_ |
| **How the date of publication is agreed** | _TBD_ |
| **How the reporter is credited** | _TBD_ |

---

## 7. Exercises

| Date | Scenario | What did not work | Action |
| --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ |

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
