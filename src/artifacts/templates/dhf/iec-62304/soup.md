---
id: soup
title: SOUP List (Software of Unknown Provenance)
category: Architecture & Design
standard: IEC 62304:2006+AMD1:2015
clauses: ["8.1.2"]
required_for: ["CE", "FDA_510k", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose

This document lists all Software of Unknown Provenance (SOUP) components used in **{{project.product}}** per IEC 62304:2006 §8.1.2. SOUP includes off-the-shelf software, open-source libraries, and third-party components that were not developed under a quality management system.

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

For each SOUP component, the potential impact on device safety must be evaluated.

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

_[TODO: Describe the process for monitoring SOUP components for security patches and updates]_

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

## 5. SBOM Integration

Describe how this document relates to the machine-readable SBOM (e.g. SPDX/CycloneDX) produced by the build pipeline.

_[TODO: Reference Software Bill of Materials (SBOM) for FDA cybersecurity requirements]_

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}
