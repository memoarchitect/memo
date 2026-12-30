---
id: threat-model
title: Cybersecurity Threat Model
category: Cybersecurity & Post-Market
disciplines: ["disciplineSafetyRisk", "disciplineCybersecurity"]
document_kind: threatModel
standard: FDA Cybersecurity Guidance
clauses: ["V.A", "V.B"]
required_for: ["FDA_510k", "FDA_PMA"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This threat model finds how **{{project.product}}**, and the system it works in, can be attacked, and what protects it. It covers the whole life of the device, from supply chain to disposal.

### 1.1 What Belongs in This Document
- The assets to protect, and the ways in.
- Assumptions about the environment.
- Threats, attack paths and weaknesses.
- The controls against each threat, and the threats that remain.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **How the architecture protects each connection** → *Cybersecurity Architecture Description* (`fda-cybersecurity/security-arch`).
- **Test results** → *Vulnerability Assessment and Penetration Testing Report* (`fda-cybersecurity/vuln-assessment`).
- **Safety risks without an attacker** → *Hazard Analysis Report* (`iso-14971/har`).
- **Vulnerabilities found after release** → *Post-Market Cybersecurity Surveillance Plan* (`fda-cybersecurity/postmarket-surveillance`).

> **Regulatory basis:** FDA's guidance *Cybersecurity in Medical Devices* (February 2026), section V.A.1 (threat modeling) and V.A.2 (cybersecurity risk assessment). IEC 81001-5-1 covers security in the software life cycle.

---

## 2. Method and Assumptions

| Topic | Answer |
| --- | --- |
| **Method, and why it fits this device** | _TBD_ |
| **People who took part** | _TBD_ |
| **Life-cycle stages covered: supply, manufacture, deployment, use with other devices, update, disposal** | _TBD_ |

### 2.1 Assumptions

```memo-query
kind: CybersecurityAssumption
display: table
columns: name, statement, owner, validity, reviewDate
sort: name
empty: "No CybersecurityAssumption defined."
```

> **Authoring guidance:** Assume that a hospital network is hostile: an attacker can read, change, drop and replay traffic. State every assumption that moves a protection to someone else, such as a firewall that the hospital provides.

---

## 3. System Assets

```memo-query
kind: CybersecurityAsset
display: table
columns: name, assetKind, confidentialityNeed, integrityNeed, availabilityNeed, safetyRelevant, privacyRelevant, doc
sort: name
empty: "No CybersecurityAsset defined."
```

### 3.1 Software and Interfaces

```memo-query
kind: [SoftwareSystem, InterfaceElement, SoftwareModule]
except: TrustBoundary
display: table
columns: name, kind, layer, doc
sort: name
empty: "No system assets defined."
```

---

## 4. Entry Points and Attack Surface

```memo-query
kind: AttackSurface
display: table
columns: name, entryPointKind, reachableFrom, wireless, authenticationExpected, encrypted, doc
sort: name
empty: "No AttackSurface defined."
```

### 4.1 Assets That Each Entry Point Exposes

```memo-query
select: relationships
kind: exposesAsset
display: table
columns: source, target, target.assetKind
sort: source
empty: "No attack surface is linked to an asset. Add ExposesAsset links."
```

### 4.2 Interfaces

```memo-query
kind: [LogicalInterface, PhysicalInterface]
display: table
columns: name, kind, layer, doc
sort: name
empty: "No interfaces defined."
```

### 4.3 Interfaces Left Out

```memo-query
kind: AttackSurfaceExclusion
display: table
columns: name, exclusionReason, assessor, assessmentDate
sort: name
empty: "No AttackSurfaceExclusion defined."
```

> **Authoring guidance:** Include service connectors, debug ports, removable media, update channels, and interfaces that are present but not used.

---

## 5. Threat Catalog

```memo-query
kind: Threat
display: table
columns: name, threatCategory, threatSource, attackVector, precondition, doc
sort: threatCategory
empty: "No Threat defined."
```

### 5.1 Threats to Each Asset

```memo-query
select: relationships
kind: threatenedBy
display: table
columns: source, target, target.threatCategory
sort: source
empty: "No asset is linked to a threat. Add ThreatenedBy links."
```

### 5.2 Attack Paths

```memo-query
kind: AttackPath
display: table
columns: name, entryPoint, attackGoal, doc
sort: name
empty: "No AttackPath defined."
```

### 5.3 Weaknesses That Threats Use

```memo-query
select: relationships
kind: exploits
display: table
columns: source, target, target.cweReference
sort: source
empty: "No threat is linked to a vulnerability. Add Exploits links."
```

### 5.4 STRIDE Check

Say for each category which threats cover it, or why none applies.

| Category | Threats, or why none applies |
| --- | --- |
| Spoofing: pretending to be someone else | _TBD_ |
| Tampering: changing data or code | _TBD_ |
| Repudiation: denying an action | _TBD_ |
| Information disclosure | _TBD_ |
| Denial of service | _TBD_ |
| Elevation of privilege | _TBD_ |

### 5.5 Other Analyses

```memo-query
kind: [FMEAWorksheet, FaultTree, HAZOPStudy]
display: table
columns: name, kind, layer, doc
sort: name
empty: "No related analysis defined."
```

---

## 6. Cybersecurity Risk Assessment

```memo-query
kind: CyberRisk
display: table
columns: name, exploitabilityEstimate, attackComplexity, detectability, patientSafetyContribution, essentialPerformanceImpact, doc
sort: name
empty: "No CyberRisk defined."
```

```memo-query
kind: CyberRiskAssessment
display: table
columns: name, assessmentStage, severityEstimate, riskLevel, acceptability, controlsAppliedSummary, assessor
sort: assessmentStage
empty: "No CyberRiskAssessment defined."
```

| Topic | Answer |
| --- | --- |
| **How risk is scored before and after controls** | _TBD_ |
| **Criteria for acceptance** | _TBD_ |
| **How a security risk becomes an entry in the safety risk file** | _TBD_ |

> **Authoring guidance:** Assess how easily a weakness can be exploited, not how often attacks happened in the past. Exploits become easier over the life of the device. A weakness in CISA's Known Exploited Vulnerabilities Catalog should be designed out.

---

## 7. Security Controls

```memo-query
kind: CyberMitigation
display: table
columns: name, cyberControlKind, securityMechanism, controlReference, verificationExpectation, doc
sort: name
empty: "No CyberMitigation defined."
```

### 7.1 What Each Control Mitigates

```memo-query
select: relationships
kind: mitigates
where: source.kind is CyberMitigation
display: table
columns: source, target, target.kind
sort: source
empty: "No security control is linked to what it mitigates."
```

### 7.2 Other Risk Controls

```memo-query
kind: RiskControlMeasure
except: CyberMitigation
display: table
columns: name, layer, doc
sort: name
empty: "No other risk controls defined."
```

---

## 8. Unmitigated Threats

Compare sections 5 and 7.1. List each threat without a control:

| Threat | Why there is no control | Residual risk | Risk transferred to the user? How the user is told | Accepted by, date |
| --- | --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ |

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
