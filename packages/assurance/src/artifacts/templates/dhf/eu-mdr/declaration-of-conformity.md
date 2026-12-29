---
id: declaration-of-conformity
title: EU Declaration of Conformity
category: Regulatory & Compliance
standard: Regulation (EU) 2017/745
clauses: ["Article 19", "Annex IV"]
required_for: ["CE", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

> **This is a draft form.** It declares nothing until the manufacturer has finished the conformity assessment, filled in every item and signed it. Remove this note and the preparation section before signing.

## 1. Declaration

The items follow Annex IV of Regulation (EU) 2017/745.

| Annex IV item | Content |
| --- | --- |
| **1. Manufacturer** | _Name or trade name, address of the registered place of business, single registration number (SRN)_ |
| **1. Authorized representative** | _Name, address, SRN; or not applicable_ |
| **2. Responsibility** | _Statement that the manufacturer alone is responsible for issuing this declaration_ |
| **3. Basic UDI-DI** | _TBD_ |
| **4. Product** | {{project.product}} _with product code or catalogue number_ |
| **4. Intended purpose** | _As in the instructions for use_ |
| **5. Risk class** | _Class and rule of Annex VIII_ |
| **6. Conformity statement** | _Statement that the device conforms to Regulation (EU) 2017/745 and to each other EU act listed below. Add it only when it is true_ |
| **7. Common specifications** | _Reference of each one used, or none_ |
| **8. Notified body** | _Name and number, assessment procedure, certificate numbers; or not applicable_ |
| **9. Other information** | _TBD_ |

### 1.1 Other EU Acts Covered

One declaration covers every EU act that needs one for this device (Article 19(2)).

| Act | Why it applies |
| --- | --- |
| _e.g., Directive 2011/65/EU (RoHS)_ | _TBD_ |

### 1.2 Signature

| Item | Content |
| --- | --- |
| **Place and date of issue** | _TBD_ |
| **Name and function** | _TBD_ |
| **Signed for and on behalf of** | _TBD_ |
| **Signature** | |

---

## 2. Preparation (Remove Before Signing)

### 2.1 Intended Purpose and Class in the Model

```memo-query
kind: IntendedUse
display: table
columns: name, indication, contraindication, patientPopulation, clinicalBenefit, regulatoryClassification
sort: name
empty: "No IntendedUse defined."
```

### 2.2 Devices and Releases Covered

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

### 2.3 Checks Before Signing

| Check | Done |
| --- | --- |
| The *GSPR Checklist* has no open row | _TBD_ |
| The technical documentation is complete and matches the released device | _TBD_ |
| The clinical evaluation supports the intended purpose | _TBD_ |
| Certificates are valid and cover this device | _TBD_ |
| The basic UDI-DI matches the database entry and the certificate | _TBD_ |
| Translations exist for each Member State that asks for one | _TBD_ |
| The person signing has the authority to do so | _TBD_ |

### 2.4 Keeping It Current

The manufacturer must keep the declaration up to date (Article 19(1)). Issue it again when the device, its class, the certificates, the manufacturer's details or the legislation change. Keep it for at least 10 years after the last device is placed on the market, or 15 years for an implantable device (Article 10(8)).

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
