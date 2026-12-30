---
id: postmarket-surveillance
title: Post-Market Cybersecurity Surveillance Plan
category: Cybersecurity & Post-Market
disciplines: ["disciplineCybersecurity"]
standard: FDA Cybersecurity Guidance
clauses: ["V.A", "VI", "VII"]
required_for: ["FDA_510k", "FDA_PMA"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This plan says how vulnerabilities of **{{project.product}}** are found, assessed and fixed after release. FDA calls it a cybersecurity management plan.

### 1.1 What Belongs in This Document
- Who is responsible.
- The sources watched, and how often.
- How a vulnerability is assessed.
- How patches are made, tested and delivered, and how fast.
- How users are told.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Steps when an attack or incident happens** → *Cybersecurity Incident Response Plan* (`fda-cybersecurity/incident-response`).
- **Surveillance that is not about security** → *Post-Market Surveillance Plan* (`eu-mdr/pms-plan`).
- **The list of components** → *Software Bill of Materials (SBOM)* (`iec-62304/sbom`).
- **The record of each change** → *Software Change Control Log* (`iec-62304/change-control`).

> **Regulatory basis:** FDA's guidance *Cybersecurity in Medical Devices* (February 2026), sections VI.B and VII. Section 524B(b)(1) of the FD&C Act requires a plan for cyber devices, with coordinated vulnerability disclosure. FDA's guidance *Postmarket Management of Cybersecurity in Medical Devices* (2016) describes controlled and uncontrolled risk.

---

## 2. Responsibilities and Processes

```memo-query
kind: PostmarketProcess
display: table
columns: name, processKind, owner, cadence, serviceLevelTarget, doc
sort: processKind
empty: "No PostmarketProcess defined."
```

---

## 3. Surveillance Sources

```memo-query
kind: PostmarketProcess
where: processKind == "PostmarketProcessKind::monitoring"
display: table
columns: name, owner, cadence, serviceLevelTarget, doc
sort: name
empty: "No monitoring process defined."
```

| Source | How often | Responsible |
| --- | --- | --- |
| National Vulnerability Database (NVD) | _TBD_ | _TBD_ |
| CISA Known Exploited Vulnerabilities Catalog | _TBD_ | _TBD_ |
| CISA advisories for medical devices | _TBD_ | _TBD_ |
| Notices from component suppliers | _TBD_ | _TBD_ |
| Reports from customers and researchers | _TBD_ | _TBD_ |
| Information sharing organization (ISAO) | _TBD_ | _TBD_ |
| Periodic security tests of the released device | _TBD_ | _TBD_ |

### 3.1 Components Watched

```memo-query
kind: [SOUPSoftwareModule, OTSSoftwareModule]
display: table
columns: name, supplier, supportPlan, doc
sort: name
empty: "No SOUP components defined."
```

---

## 4. Assessment

```memo-query
kind: VulnerabilityAssessment
display: table
columns: name, exploitabilityStatus, notAffectedReason, decisionStatement, fixedInVersion, assessor, assessmentDate
sort: name
empty: "No VulnerabilityAssessment defined."
```

> **Authoring guidance:** Decide for each vulnerability whether the risk of patient harm is controlled or uncontrolled. Use how easily it can be exploited, and how severe the harm would be. A CVSS score alone does not answer this. Assess every version still in use.

---

## 5. Response Timelines

| Risk | Action | Target |
| --- | --- | --- |
| Uncontrolled | Tell users, give interim controls, and make a plan | _As soon as possible, no later than 30 days after learning of it_ |
| Uncontrolled | Fix, validate and distribute | _As soon as possible, no later than 60 days after learning of it_ |
| Controlled | Fix in the regular update cycle | _State the cycle and its justification_ |

> **Authoring guidance:** The 30 and 60 days come from FDA's 2016 post-market guidance. They are among the conditions under which FDA does not intend to enforce reporting under 21 CFR part 806. The other conditions are that there are no known serious adverse events or deaths, and that the manufacturer takes part in an ISAO. For cyber devices, section 524B requires patches outside the regular cycle, as soon as possible, for critical vulnerabilities that could cause uncontrolled risks.

---

## 6. Patch and Update Process

```memo-query
kind: PostmarketProcess
where: processKind == "PostmarketProcessKind::patching"
display: table
columns: name, owner, cadence, serviceLevelTarget, doc
sort: name
empty: "No patching process defined."
```

| Topic | Answer |
| --- | --- |
| **Regular update cycle, and its justification** | _TBD_ |
| **How a patch is verified and validated** | _TBD_ |
| **How a patch reaches the devices, and how fast** | _TBD_ |
| **What is done for devices that are not updated** | _TBD_ |
| **When security support ends, and how users are told** | _TBD_ |

---

## 7. Communication

| Topic | Answer |
| --- | --- |
| **Coordinated vulnerability disclosure: contact and steps** | _TBD_ |
| **How users learn of vulnerabilities, controls and patches** | _TBD_ |
| **How the SBOM is kept available to users** | _TBD_ |

---

## 8. Measures

| Measure | Value | Period |
| --- | --- | --- |
| Share of known vulnerabilities that are patched | _TBD_ | _TBD_ |
| Time from finding a vulnerability to the patch | _TBD_ | _TBD_ |
| Time from the patch to its installation in the field | _TBD_ | _TBD_ |

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
