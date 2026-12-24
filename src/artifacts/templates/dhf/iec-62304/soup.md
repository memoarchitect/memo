---
id: soup
title: SOUP List (Software of Unknown Provenance)
category: Architecture & Design
standard: IEC 62304:2006+AMD1:2015
clauses: ["5.1.7", "7.1.2", "7.1.3", "8.1.2"]
required_for: ["CE", "FDA_510k", "FDA_PMA", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This document lists the software of unknown provenance (SOUP) in **{{project.product}}**. IEC 62304 calls software of unknown provenance SOUP: software that is already available and was not made for this device, or whose development records are not adequate. FDA uses the term off-the-shelf (OTS) software.

### 1.1 What Belongs in This Document
- Each SOUP component, its supplier, licence and versions.
- Where the software uses it.
- Its safety class and the decision to accept it.
- How it is watched and supported.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **What each component must do** → *SOUP Specification* (`iec-62304/soup-specification`).
- **Evaluation of published anomalies** → *SOUP Anomaly Evaluation* (`iec-62304/soup-anomaly-evaluation`).
- **Tests and results** → *SOUP Test Protocol* (`iec-62304/soup-test-protocol`).
- **The machine-readable list** → *Software Bill of Materials (SBOM)* (`iec-62304/sbom`).

> **Regulatory basis:** IEC 62304 §8.1.2 identifies each SOUP item by title, manufacturer and a unique designation such as a version. FDA describes the documentation it recommends in *Off-The-Shelf Software Use in Medical Devices* (2023).

---

## 2. SOUP Inventory

The complete inventory of SOUP and third-party components in **{{project.product}}**, generated from the model:

```memo-query
where: kind is SOUPSoftwareModule
display: table
columns: name, libraryName, supplier, licenseExpression, packageUrl, integrationKind, complexity, safetyClass, documentationLevel
sort: name
empty: "No SOUP components defined. Add SOUPSoftwareModule or OTSSoftwareModule elements to the model."
```

### 2.1 Versions

Each version of a SOUP component:

```memo-query
kind: SOUPVersion
display: table
columns: name, revision, releaseDate, endOfSupport, status
sort: name
empty: "No SOUP version is recorded. Add a SOUPVersion that is #ReleaseOf the component, one per version."
```

### 2.2 Where It Is Used

```memo-query
select: relationships
kind: dependsOnSoup
display: table
columns: target, source, source.kind
sort: target
empty: "No software item is linked to a SOUP component. Add a DependsOnSoup connection from the software item to the component."
```

---

## 3. SOUP Risk Assessment

State what happens in the device if the component fails or gives a wrong result, and why its use is acceptable.

```memo-query
where: kind is SOUPSoftwareModule
display: table
columns: name, riskAcceptance, anomalyReviewRequired
sort: name
empty: "No SOUP components to evaluate."
```

### 3.1 Known Anomalies

The result of evaluating the supplier's anomaly list, for each version. A component whose review is not required says why in its risk acceptance:

```memo-query
kind: SOUPVersion
display: table
columns: name, revision, knownAnomalies
sort: name
empty: "No SOUP version is recorded."
```

---

## 4. SOUP Maintenance

### 4.1 Update Monitoring

| Topic | Answer |
| --- | --- |
| **Sources watched for each component, such as supplier notices and vulnerability databases** | _TBD_ |
| **How often, and by whom** | _TBD_ |
| **How a finding becomes a change request** | _TBD_ |

### 4.2 Support

```memo-query
where: kind is SOUPSoftwareModule
display: table
columns: name, sourceCodeAvailable, supportPlan
sort: name
empty: "No SOUP components defined."
```

### 4.3 Version Pinning

A product release contains each SOUP version it ships. A new version is a new record, so an earlier product release keeps the version it contained.

---

## 5. Agreement with the SBOM

The SBOM comes from the build and lists every component. This document explains the ones the device depends on. Compare the two at each release:

| Difference between this list and the SBOM | Reason |
| --- | --- |
| _TBD_ | _TBD_ |

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
