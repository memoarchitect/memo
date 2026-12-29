---
id: sbom
title: Software Bill of Materials (SBOM)
category: Architecture & Design
disciplines: ["disciplineCybersecurity"]
standard: IEC 62304:2006+AMD1:2015
clauses: ["8.1.2", "FDA Cybersecurity Guidance §VII"]
required_for: ["FDA_510k", "FDA_PMA", "CE"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This document describes the software bill of materials (SBOM) of **{{project.product}}**: where the machine-readable file is, what it covers, and what is known about the support and the vulnerabilities of each component.

### 1.1 What Belongs in This Document
- The components: own software, purchased, open source, and what they depend on.
- The machine-readable SBOM and how it was made.
- Support status and end-of-support date.
- Known vulnerabilities and their assessment.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Why each SOUP component is acceptable** → *SOUP List (Software of Unknown Provenance)* (`iec-62304/soup`).
- **Published anomalies that are not vulnerabilities** → *SOUP Anomaly Evaluation* (`iec-62304/soup-anomaly-evaluation`).
- **Threats and controls** → *Cybersecurity Threat Model* (`fda-cybersecurity/threat-model`).

> **Regulatory basis:** Section 524B(b)(3) of the FD&C Act requires an SBOM for a cyber device. FDA's cybersecurity guidance (February 2026), sections V.A.4 and VII, recommends a machine-readable SBOM with the baseline attributes of the 2021 NTIA document, and the support level and end-of-support date of each component.

---

## 2. First-Party Software

Software developed in-house for this system is listed below from the model:

```memo-query
kind: [SoftwareSystem, SoftwareComponent, SoftwareModule]
except: [SOUPSoftwareModule, OTSSoftwareComponent]
display: table
columns: name, kind, layer, doc
sort: name
empty: "No first-party software items defined."
```

---

## 3. SOUP and Third-Party Components

Third-party and SOUP components in the model:

```memo-query
kind: [SOUPSoftwareModule, OTSSoftwareModule]
display: table
columns: name, supplier, licenseExpression, packageUrl, supportPlan, doc, layer
sort: name
empty: "No SOUP components defined."
```

---

## 4. Dependency Versions

```memo-query
kind: SOUPVersion
display: table
columns: name, revision, releaseDate, endOfSupport, checksum
sort: name
empty: "No SOUPVersion defined."
```

### 4.1 The Machine-Readable SBOM

| Item | Value |
| --- | --- |
| File and where it is kept | _TBD_ |
| Format and its version (SPDX or CycloneDX) | _TBD_ |
| Software version it describes | _TBD_ |
| Author, and signature | _TBD_ |
| Date, and SBOM version | _TBD_ |
| Tool and its version | _TBD_ |
| Made from source, from the build, or from the binary | _TBD_ |

### 4.2 Data for Each Component

Record for each component its name, version, producer and identifier (such as a package URL), and what it depends on. The *2026 Minimum Elements for a Software Bill of Materials* (CISA and partners, July 2026) replace the 2021 minimum elements and add the hash value and its algorithm, and the licence.

FDA also recommends, for each component:

| Component | Support: maintained, no longer maintained, or abandoned | End-of-support date |
| --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ |

> **Authoring guidance:** Generate the SBOM from the build, and make a new one for each release. Cover all levels of dependency. Mark what is unknown, and separately what is known but withheld. If FDA cannot be given a piece of SBOM information, give the reason.

---

## 5. Vulnerability Assessment

```memo-query
kind: Vulnerability
display: table
columns: name, cveReference, cweReference, discoveryMethod, cvssBaseScore, cvssVector
sort: name
empty: "No Vulnerability defined."
```

### 5.1 Assessments

```memo-query
kind: VulnerabilityAssessment
display: table
columns: name, exploitabilityStatus, notAffectedReason, decisionStatement, fixedInVersion, assessor, assessmentDate
sort: name
empty: "No VulnerabilityAssessment defined."
```

| Source searched | Date | Search terms or tool |
| --- | --- | --- |
| CISA Known Exploited Vulnerabilities Catalog | _TBD_ | _TBD_ |
| National Vulnerability Database | _TBD_ | _TBD_ |
| Supplier notices | _TBD_ | _TBD_ |

> **Authoring guidance:** For each known vulnerability, say how it was found, assess its safety and security risk for the device and the system, and describe the controls. Describe compensating controls in detail.

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
