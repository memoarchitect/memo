---
id: vuln-assessment
title: Vulnerability Assessment and Penetration Testing Report
category: Cybersecurity & Post-Market
standard: FDA Cybersecurity Guidance 2023
clauses: ["V.C"]
required_for: ["FDA_510k", "FDA_PMA"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose

Documents cybersecurity vulnerability assessment and testing for **{{project.product}}** per FDA's 2023 cybersecurity guidance.

---

## 2. Scope of Assessment

Define the boundaries of this assessment: components, interfaces, and threat classes in and out of scope.

```memo-query
kind: [HardwareComponent, HardwareAssembly, SoftwareSystem, SoftwareComponent, SoftwareModule, InterfaceElement, MemoPort]
display: table
columns: name, kind, layer
sort: name
empty: "No software assets defined."
```

---

## 3. SOUP/Third-Party Component Vulnerabilities

Known vulnerabilities in SOUP and third-party components (e.g. from CVE/NVD monitoring) and their disposition:

```memo-query
kind: [SOUPSoftwareModule, OTSSoftwareModule]
display: table
columns: name, doc
sort: name
empty: "No SOUP components defined."
```

---

## 4. Vulnerability Findings

Identified vulnerabilities and their assessment are listed below:

| CVE / Finding | Component | Severity (CVSS) | Status | Mitigation |
| --- | --- | --- | --- | --- |
| | | | | |

---

## 5. Penetration Test Results

Summarize the scope, methodology, and findings of penetration testing.

_[TODO: Summarize penetration testing scope, methodology, and findings]_

---

## 6. Residual Vulnerabilities

Vulnerabilities remaining after mitigation, with the rationale for their acceptability:

_[TODO: Document any accepted residual vulnerabilities with justification]_

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}
