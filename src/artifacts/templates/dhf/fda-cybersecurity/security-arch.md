---
id: security-arch
title: Cybersecurity Architecture Description
category: Architecture & Design
standard: FDA Cybersecurity Guidance 2023
clauses: ["V.B", "IEC 81001-5-1:2021 §5.3"]
required_for: ["FDA_510k", "FDA_PMA"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This document shows how the architecture of **{{project.product}}** protects its connections, data and updates.

### 1.1 What Belongs in This Document
- The four views FDA recommends: global system, multi-patient harm, updates, and security use cases.
- Zones, trust boundaries and what crosses them.
- Each communication path with its protocol, authentication and encryption.
- The security controls in each category.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Threats and their risk** → *Cybersecurity Threat Model* (`fda-cybersecurity/threat-model`).
- **The system architecture** → *System Architecture Description* (`system/sad`).
- **The software architecture** → *Software Architecture Description* (`iec-62304/sad`).
- **Security test results** → *Vulnerability Assessment and Penetration Testing Report* (`fda-cybersecurity/vuln-assessment`).
- **Security information for users** → *Instructions for Use* (`labeling/ifu`).

> **Regulatory basis:** FDA's guidance *Cybersecurity in Medical Devices* (February 2026), section V.B, with the control categories of Appendix 1 and the details of Appendix 2.

---

## 2. Global System View

Show the device, everything it connects to, and the connections: hospital network, cloud, update servers, home network, and other devices.

{{diagram:security-architecture}}

```memo-query
kind: AttackSurface
display: table
columns: name, entryPointKind, reachableFrom, wireless, authenticationExpected, encrypted, doc
sort: name
empty: "No AttackSurface defined."
```

---

## 3. Trusted Zones and Communication Paths

```memo-query
kind: TrustBoundary
display: table
columns: name, boundaryType, crossingConstraint, trustAssumption, doc
sort: name
empty: "No TrustBoundary defined."
```

### 3.1 Interfaces

```memo-query
kind: [LogicalInterface, PhysicalInterface]
display: table
columns: name, kind, layer, doc
sort: name
empty: "No interfaces defined."
```

### 3.2 Communication Paths

```memo-query
kind: SpectraDataFlow
display: table
columns: name, dataClassification, protocol, encryptedInTransit, authenticated, crossesTrustBoundary, doc
sort: name
empty: "No SpectraDataFlow defined."
```

One row for each path between two assets, unused ones included:

| From, to | Data, code or commands | Protocol, version, port or channel | Authentication | Encryption and integrity | What happens when the connection is lost |
| --- | --- | --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ |

### 3.3 Keys, Passwords and Certificates

| Credential | How it is made | Where it is kept | How it is distributed, changed and revoked |
| --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ |

> **Authoring guidance:** Give enough detail to follow data, code and commands from any asset to any other. Name algorithms and key lengths. Do not write real keys or passwords in this document.

---

## 4. Multi-Patient Harm View

| Topic | Answer |
| --- | --- |
| **Can one attack reach several devices at the same time?** | _TBD_ |
| **What happens to the patients if it does** | _TBD_ |
| **How the device and the system prevent it, or respond** | _TBD_ |

---

## 5. Updateability and Patchability View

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
| **Path of an update from the build to the device, including parts others control** | _TBD_ |
| **How the device checks that an update is genuine and complete** | _TBD_ |
| **What happens if an update fails or is interrupted** | _TBD_ |
| **Protection against return to an old version with known weaknesses** | _TBD_ |

---

## 6. Security Use Case Views

One view for each function through which an attack could affect safety or effectiveness:

| Function | Operating state | Diagram | Controls that protect it |
| --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ |

> **Authoring guidance:** If you leave out one of the views, explain why. A device with network or cloud access needs more security use cases than one with a single USB port.

---

## 7. Security Controls

```memo-query
kind: CyberMitigation
display: table
columns: name, cyberControlKind, securityMechanism, controlReference, verificationExpectation, doc
sort: name
empty: "No CyberMitigation defined."
```

### 7.1 Other Risk Controls

```memo-query
kind: RiskControlMeasure
display: table
columns: name, layer, doc
sort: name
empty: "No other risk controls defined."
```

### 7.2 Control Categories

| Category | Controls in this device, or why none | Requirement | Evidence |
| --- | --- | --- | --- |
| Authentication | _TBD_ | _TBD_ | _TBD_ |
| Authorization | _TBD_ | _TBD_ | _TBD_ |
| Cryptography | _TBD_ | _TBD_ | _TBD_ |
| Integrity of code, data and execution | _TBD_ | _TBD_ | _TBD_ |
| Confidentiality | _TBD_ | _TBD_ | _TBD_ |
| Event detection and logging | _TBD_ | _TBD_ | _TBD_ |
| Resiliency and recovery | _TBD_ | _TBD_ | _TBD_ |
| Updatability and patchability | _TBD_ | _TBD_ | _TBD_ |

---

## 8. Cybersecurity Design Principles Applied

| Principle | How the design applies it | Reference |
| --- | --- | --- |
| Least privilege | _TBD_ | _TBD_ |
| Defense in depth | _TBD_ | _TBD_ |
| Secure defaults | _TBD_ | _TBD_ |
| Fail safe under attack: essential functions continue | _TBD_ | _TBD_ |
| Secure start of the software | _TBD_ | _TBD_ |

---

## 9. Security Testing

Findings recorded in the model:

```memo-query
kind: SecurityFinding
display: table
columns: name, findingIdentifier, severity, findingStatus, testedEndpoint
sort: name
empty: "No SecurityFinding defined."
```

The methods and results are in the *Vulnerability Assessment and Penetration Testing Report* (`fda-cybersecurity/vuln-assessment`).

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
