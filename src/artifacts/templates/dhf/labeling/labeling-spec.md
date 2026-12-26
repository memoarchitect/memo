---
id: labeling-spec
title: Labeling Specification and Symbols Checklist
category: Labeling & User Documentation
standard: 21 CFR Part 801
clauses: ["801.15", "801.18", "801.20", "801.40", "801.45", "801.50", "801.109", "21 CFR Part 820 §820.45", "Regulation (EU) 2017/745 §Annex I §23.2", "Regulation (EU) 2017/745 §Annex I §23.3", "IEC 60601-1:2005+AMD1:2012+AMD2:2020 §7.2"]
required_for: ["FDA_510k", "CE", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This specification defines every label for **{{project.product}}**: what it says, which symbols it carries, where it goes, and how it is checked before release.

### 1.1 What Belongs in This Document
- The list of labels: device, unit pack, shipping pack, software screen.
- The content, symbols, size and position of each label.
- The Unique Device Identifier (UDI) and its data carrier.
- The symbols glossary.
- The link from each warning to the risk control it carries out.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **The text of the user manual** → *Instructions for Use* (`labeling/ifu`).
- **Screen design and alarm behavior** → *User Interface Specification* (`iec-62366/ui-spec`).
- **Printing and inspection on the production line** → *Design Transfer Plan* (`21cfr820/transfer-plan`).
- **Advertising and promotion** → the manufacturer's own review procedure. Claims there must match the intended use here.

---

## 2. Labeling Requirements

```memo-query
kind: Requirement
where: requirementType == "RequirementTypeKind::labeling"
display: table
columns: name, doc, acceptanceCriteria
sort: name
empty: "No labeling requirement defined."
```

---

## 3. Label Inventory

| Label | Part number and revision | Where it goes | Languages and markets | How it is made |
| --- | --- | --- | --- | --- |
| _Device label_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ |
| _Unit pack_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ |
| _Shipping pack_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ |
| _Software "About" screen_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ |

### 3.1 Products and Releases Covered

```memo-query
kind: RegulatedDevice
display: table
columns: name, jurisdiction, submissionId, doc
sort: name
empty: "No RegulatedDevice defined."
```

```memo-query
kind: ReleaseRecord
except: [DocumentRevision, SOUPVersion]
display: table
columns: name, partNumber, revision, softwareVersion, releaseDate
sort: name
empty: "No ReleaseRecord defined."
```

---

## 4. Content of the Label

Mark each row *Yes* with the label that carries it, or *No* with the reason.

| Content | US source | EU source | On which label |
| --- | --- | --- | --- |
| Device name | — | MDR Annex I §23.2(a) | _TBD_ |
| What the device is and is for, if not obvious | 21 CFR 801.5 | MDR Annex I §23.2(b) | _TBD_ |
| Manufacturer name and address | 21 CFR 801.1 | MDR Annex I §23.2(c) | _TBD_ |
| EU authorized representative | — | MDR Annex I §23.2(d) | _TBD_ |
| Contains a medicinal substance, or human or animal tissue | — | MDR Annex I §23.2(e) | _TBD_ |
| Lot or serial number | 21 CFR 801.40 (in the UDI) | MDR Annex I §23.2(g) | _TBD_ |
| UDI | 21 CFR 801.20 | MDR Annex I §23.2(h) | _TBD_ |
| Use-by date, or date of manufacture | 21 CFR 801.18 (format) | MDR Annex I §23.2(i), (j) | _TBD_ |
| Storage and handling conditions | — | MDR Annex I §23.2(k) | _TBD_ |
| Sterile state and method | — | MDR Annex I §23.2(l), §23.3 | _TBD_ |
| Warnings that need immediate attention | 21 CFR 801.15 (prominence) | MDR Annex I §23.2(m) | _TBD_ |
| Single use; reprocessed single use | — | MDR Annex I §23.2(n), (o) | _TBD_ |
| Custom-made; clinical investigation only | — | MDR Annex I §23.2(p), (q) | _TBD_ |
| Statement that it is a medical device | — | MDR Annex I §23.2(q) | _TBD_ |
| Prescription statement ("Rx only") | 21 CFR 801.109(b) | — | _TBD_ |
| CE mark, and notified body number where one is involved | — | MDR Article 20 | _TBD_ |
| Electrical ratings and safety markings | — | IEC 60601-1 §7.2 | _TBD_ |

> **Authoring guidance:** Where 21 CFR 801.18 applies, write a date as year-month-day, for example 2026-01-31.

---

## 5. Warnings on Labels

A warning that carries out a risk control must be traced and verified like any other control.

```memo-query
kind: RiskControlMeasure
except: CyberMitigation
where: controlKind == "RiskControlKind::informationForSafety"
display: table
columns: name, implementationKind, doc, verificationStatus
sort: name
empty: "No information-for-safety control defined."
```

| Control | Wording on the label | Label or IFU section | Verified by |
| --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ |

---

## 6. Unique Device Identifier

| Item | Value | Source |
| --- | --- | --- |
| **Issuing agency** | _TBD_ | 21 CFR 830.20; MDR Article 27(2) |
| **Device identifier (UDI-DI), each pack level** | _TBD_ | 21 CFR 801.20 |
| **Basic UDI-DI (EU)** | _TBD_ | MDR Annex VI Part C |
| **Production identifiers used** | _Lot, serial, dates, software version_ | 21 CFR 801.40 |
| **Carrier** | _Plain text and a machine-readable form_ | 21 CFR 801.40 |
| **Direct marking** | _Needed when the device is reused and reprocessed before each use_ | 21 CFR 801.45 |
| **Software display** | _Start screen or "About" menu_ | 21 CFR 801.50 |
| **Database entries** | _GUDID; EUDAMED_ | 21 CFR 830.300; MDR Article 29 |

State which design change needs a new device identifier, and who decides.

---

## 7. Symbols Checklist and Glossary

Copy no symbol by hand; use the artwork in the licensed standard. Reference numbers are from ISO 15223-1. Delete the rows that do not apply and add any from IEC 60601-1 or IEC 60417.

| Symbol title | Reference | Explanation for the user | Used on |
| --- | --- | --- | --- |
| Manufacturer | 5.1.1 | _TBD_ | _TBD_ |
| Date of manufacture | 5.1.3 | _TBD_ | _TBD_ |
| Use-by date | 5.1.4 | _TBD_ | _TBD_ |
| Batch code | 5.1.5 | _TBD_ | _TBD_ |
| Catalogue number | 5.1.6 | _TBD_ | _TBD_ |
| Serial number | 5.1.7 | _TBD_ | _TBD_ |
| Do not re-use | 5.4.2 | _TBD_ | _TBD_ |
| Consult instructions for use | 5.4.3 | _TBD_ | _TBD_ |
| Caution | 5.4.4 | _TBD_ | _TBD_ |
| Medical device | 5.7.7 | _TBD_ | _TBD_ |
| Unique device identifier | 5.7.10 | _TBD_ | _TBD_ |

> **Authoring guidance:** In the US, a symbol may stand without text next to it only under 21 CFR 801.15(c)(1). It then needs a glossary in the labeling, and a clear statement in English on or in the package saying where the glossary is. Amendment 1 of ISO 15223-1 changed the authorized representative symbol; check that the artwork is current.

---

## 8. Legibility, Durability and Release

| Check | Acceptance criterion | Evidence |
| --- | --- | --- |
| Readable at the expected distance and light | _TBD_ | _TBD_ |
| Stays readable after cleaning, wear and the stated service life | _TBD_ | _TBD_ |
| Machine-readable code scans | _TBD_ | _TBD_ |
| Translation checked by a qualified person | _TBD_ | _TBD_ |
| Label examined for accuracy before release or storage | _Results recorded, as 21 CFR 820.45 asks_ | _TBD_ |
| Label matches the cleared or certified intended use | _TBD_ | _TBD_ |

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
