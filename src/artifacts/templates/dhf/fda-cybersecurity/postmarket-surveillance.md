---
id: postmarket-surveillance
title: Post-Market Cybersecurity Surveillance Plan
category: Cybersecurity & Post-Market
standard: FDA Cybersecurity Guidance 2023
clauses: ["VI"]
required_for: ["FDA_510k", "FDA_PMA"]
---

{{include:shared/snippets/document-control-header.md}}

---

## 1. Purpose

Defines ongoing cybersecurity surveillance for **{{project.product}}** in the post-market phase per FDA's 2023 guidance.

---

## 2. Surveillance Sources

- NVD / CVE database monitoring for SOUP vulnerabilities
- ICS-CERT / FDA MedSun cybersecurity alerts
- Vulnerability reports from customers and researchers
- Threat intelligence feeds

---

## 3. SOUP Monitoring

Describe the process for ongoing monitoring of SOUP components for newly published vulnerabilities.

```memo-query
kind: [SOUPSoftwareModule, OTSSoftwareModule]
display: table
columns: name, doc
sort: name
empty: "No SOUP components to monitor."
```

---

## 4. Response Timelines

Define target timelines for triage, containment, remediation, and notification per incident class.

| Severity | CVSS Score | Response Target |
| --- | --- | --- |
| Critical | 9.0–10.0 | 30 days |
| High | 7.0–8.9 | 60 days |
| Medium | 4.0–6.9 | 90 days |
| Low | < 4.0 | Next release |

---

## 5. Patch and Update Process

Describe how security patches are developed, verified, approved, and deployed to fielded devices.

_[TODO: Describe how security patches are tested, validated, and released]_

---

{{include:shared/snippets/revision-history-table.md}}
