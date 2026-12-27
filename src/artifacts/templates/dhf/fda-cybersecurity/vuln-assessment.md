---
id: vuln-assessment
title: Vulnerability Assessment and Penetration Testing Report
category: Cybersecurity & Post-Market
disciplines: ["disciplineCybersecurity"]
document_kind: cybersecurityAssessment
standard: FDA Cybersecurity Guidance
clauses: ["V.A", "V.C"]
required_for: ["FDA_510k", "FDA_PMA"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This report gives the results of security testing of **{{project.product}}**, and assesses each vulnerability found.

### 1.1 What Belongs in This Document
- What was tested, by whom, and how independent they were.
- Known vulnerabilities of the components.
- Findings and their assessment.
- Vulnerabilities that remain, and the plan for them.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Threats the tests are based on** → *Cybersecurity Threat Model* (`fda-cybersecurity/threat-model`).
- **The list of components** → *Software Bill of Materials (SBOM)* (`iec-62304/sbom`).
- **Anomalies without a security effect** → *Software System Test Plan* (`iec-62304/system-test`).
- **Monitoring after release** → *Post-Market Cybersecurity Surveillance Plan* (`fda-cybersecurity/postmarket-surveillance`).

> **Regulatory basis:** FDA's guidance *Cybersecurity in Medical Devices* (February 2026), section V.C (testing), V.A.4 (known vulnerabilities of components) and V.A.5 (anomalies).

---

## 2. Scope of Assessment

```memo-query
kind: SecurityAssessmentScope
display: table
columns: name, doc
sort: name
empty: "No SecurityAssessmentScope defined."
```

```memo-query
kind: [PhysicalAssembly, PhysicalComponent, SoftwareSystem, SoftwareComponent, SoftwareModule]
except: [ManufacturingFixture, ManufacturingTooling, ConnectorPin]
display: table
columns: name, kind, layer
sort: name
empty: "No components in scope defined."
```

The interfaces and ports, by the component that has them:

```memo-query
kind: [InterfaceElement, MemoPort]
except: TrustBoundary
display: grouped
group_by: component
columns: name, kind, layer
sort: name
empty: "No interfaces or ports in scope defined."
```

| Topic | Answer |
| --- | --- |
| **Version and configuration tested** | _TBD_ |
| **What is out of scope, and why** | _TBD_ |

---

## 3. Vulnerabilities of Third-Party Components

```memo-query
kind: [SOUPSoftwareModule, OTSSoftwareModule]
display: table
columns: name, supplier, supportPlan, doc
sort: name
empty: "No SOUP components defined."
```

| Component and version | Source searched, date | Known vulnerabilities | In the Known Exploited Vulnerabilities Catalog? |
| --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ |

---

## 4. Tests

| Test | Tool or method, version, settings | Tester and independence | Dates | Result |
| --- | --- | --- | --- | --- |
| Security requirements | _TBD_ | _TBD_ | _TBD_ | _TBD_ |
| Threat mitigation: each control works | _TBD_ | _TBD_ | _TBD_ | _TBD_ |
| Misuse, malformed and unexpected input | _TBD_ | _TBD_ | _TBD_ | _TBD_ |
| Robustness and fuzz testing | _TBD_ | _TBD_ | _TBD_ | _TBD_ |
| Attack surface analysis | _TBD_ | _TBD_ | _TBD_ | _TBD_ |
| Chains of vulnerabilities | _TBD_ | _TBD_ | _TBD_ | _TBD_ |
| Scan for known vulnerabilities | _TBD_ | _TBD_ | _TBD_ | _TBD_ |
| Composition analysis of binary files | _TBD_ | _TBD_ | _TBD_ | _TBD_ |
| Static and dynamic code analysis, with a search for fixed or default passwords | _TBD_ | _TBD_ | _TBD_ | _TBD_ |

---

## 5. Penetration Test

```memo-query
kind: SecurityAssessmentReport
display: table
columns: name, reportDate, assessor, doc
sort: name
empty: "No SecurityAssessmentReport defined."
```

| Topic | Answer |
| --- | --- |
| **Testers: expertise, and independence from the developers** | _TBD_ |
| **Scope** | _TBD_ |
| **Duration** | _TBD_ |
| **Methods** | _TBD_ |
| **Original report of a third party (attached)** | _TBD_ |

---

## 6. Findings

```memo-query
kind: SecurityFinding
display: table
columns: name, findingIdentifier, severity, cvssBaseScore, weaknessReference, findingStatus, retestDate, doc
sort: name
empty: "No SecurityFinding defined."
```

### 6.1 Vulnerabilities

```memo-query
kind: Vulnerability
display: table
columns: name, cveReference, cweReference, discoveryMethod, exploitability, cvssBaseScore, remediable, doc
sort: name
empty: "No Vulnerability defined."
```

### 6.2 Findings and the Vulnerabilities They Show

```memo-query
select: relationships
kind: identifiesVulnerability
display: table
columns: source, target
sort: source
empty: "No finding is linked to a vulnerability. Add IdentifiesVulnerability links."
```

### 6.3 Assessments

```memo-query
kind: VulnerabilityAssessment
display: table
columns: name, exploitabilityStatus, notAffectedReason, decisionStatement, fixedInVersion, assessor, assessmentDate
sort: name
empty: "No VulnerabilityAssessment defined."
```

> **Authoring guidance:** For each known vulnerability give how it was found, its safety and security risk for the device and the system, and the controls. A defect that is harmless by chance can be harmful when someone triggers it on purpose.

---

## 7. Residual Vulnerabilities

| Vulnerability | Why it is not fixed now | Compensating control | Fixed in which release, and when | Do devices in use get the update? |
| --- | --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ |

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
