---
id: ifu
title: Instructions for Use
category: Labeling & User Documentation
standard: Regulation (EU) 2017/745
clauses: ["Regulation (EU) 2017/745 §Annex I §23.1", "Regulation (EU) 2017/745 §Annex I §23.4", "21 CFR Part 801 §801.5", "21 CFR Part 801 §801.109", "IEC 60601-1:2005+AMD1:2012+AMD2:2020 §7.9.2"]
required_for: ["CE", "MDR", "FDA_510k"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

These Instructions for Use (IFU) tell the user of **{{project.product}}** what the device is for, how to use it safely, and what to do when something goes wrong. This template is the controlled source for the user manual. Remove the authoring guidance before release.

### 1.1 What Belongs in This Document
- Intended purpose, indications, contra-indications, users and patients.
- Warnings, precautions, side-effects and the remaining risks the user must know.
- Preparation, operation, alarms and faults, cleaning, storage and disposal.
- Accessories and other equipment that may be used with the device.
- IT, network and security conditions for software.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **What is printed on the device and its packaging** → *Labeling Specification* (`labeling/labeling-spec`).
- **Repair and maintenance by service staff** → *Service and Maintenance Manual* (`labeling/service-manual`).
- **A short aid at the point of use** → *Quick Reference Guide* (`labeling/quick-reference`).
- **Training content and competence checks** → *Operator Training Plan* (`labeling/training-plan`).
- **Evidence that users understand the instructions** → *Summative Evaluation* (`iec-62366/summative-eval`).

> **Regulatory basis:** Regulation (EU) 2017/745, Annex I, section 23, and 21 CFR 801.5 and 801.109. ISO 20417:2026 covers the information that a manufacturer supplies.

### 1.3 Requirements This Document Must Meet

```memo-query
kind: Requirement
where: requirementType == "RequirementTypeKind::ifu"
display: table
columns: name, doc, acceptanceCriteria
sort: name
empty: "No instructions-for-use requirement defined."
```

> **Authoring guidance:** In the US, a device for lay users needs adequate directions for use (21 CFR 801.5). A prescription device is exempt when it meets 21 CFR 801.109, but its labeling must still give the information a practitioner needs. Write for the least trained intended user, in the languages each market asks for.

---

## 2. Identification

| Item | Content |
| --- | --- |
| **Device name and models** | {{project.product}} _and the models covered_ |
| **Manufacturer and address** | _Legal manufacturer, registered place of business_ |
| **EU authorized representative** | _If the manufacturer is outside the EU_ |
| **Software version covered** | _TBD_ |
| **Prescription statement (US)** | _"Rx only", if the device is sold on prescription_ |
| **IFU revision and date of issue** | _TBD_ |
| **Meaning of symbols used** | _Ref: symbols glossary in the Labeling Specification_ |

---

## 3. Intended Purpose

### 3.1 Indications, Contra-indications and Patients

```memo-query
kind: IntendedUse
display: table
columns: name, indication, contraindication, patientPopulation, clinicalBenefit, regulatoryClassification
sort: name
empty: "No IntendedUse defined."
```

### 3.2 Intended Users

State any special training or qualification the user must have.

```memo-query
kind: User
display: table
columns: name, userPopulation, intendedQualification, intendedTraining, doc
sort: name
empty: "No User defined."
```

### 3.3 Conditions of Use

```memo-query
kind: UseEnvironment
display: table
columns: name, lighting, noise, temperatureRange, infectionControlConstraints, doc
sort: name
empty: "No UseEnvironment defined."
```

### 3.4 Clinical Benefits and Performance

```memo-query
kind: Benefit
display: table
columns: name, beneficialOutcome, beneficiary, clinicalSignificance, supportingEvidence
sort: name
empty: "No Benefit defined."
```

Give the performance the user needs to use the device properly, and the accuracy of every measuring function, with SI units.

---

## 4. Warnings, Precautions and Remaining Risks

Put each warning again at the step where it applies. State the hazard, what can happen, and how to avoid it.

### 4.1 Remaining Risks to Disclose

```memo-query
kind: Risk
except: CyberRisk
where: discloseToUser == true
display: table
columns: name, doc, residualRiskZone, disclosureLocation
sort: name
empty: "No risk marked for disclosure to the user."
```

### 4.2 Information for Safety Used as a Risk Control

Every row must appear in the text of this IFU. Record the section in the *Labeling Specification*.

```memo-query
kind: RiskControlMeasure
except: CyberMitigation
where: controlKind == "RiskControlKind::informationForSafety"
display: table
columns: name, implementationKind, doc, verificationStatus
sort: name
empty: "No information-for-safety control defined."
```

### 4.3 Uses to Warn Against

```memo-query
kind: ReasonablyForeseeableMisuse
display: table
columns: name, misuseContext, foreseeableBasis, doc
sort: name
empty: "No ReasonablyForeseeableMisuse defined."
```

### 4.4 Outside Influences

| Influence | Limit or precaution |
| --- | --- |
| _Electromagnetic fields, nearby radio equipment_ | _Ref: IEC 60601-1-2 §5_ |
| _MRI, radiation, electrosurgery, defibrillation_ | _TBD_ |
| _Temperature, humidity, pressure_ | _TBD_ |
| _Effect of this device on other equipment_ | _TBD_ |

---

## 5. Preparation and Set-Up

1. _Unpack the device and check it for damage._
2. _Install and connect it. Name who may do this._
3. _Clean, disinfect or sterilize as needed before first use._
4. _Do the checks that show the device is ready to use, and state the expected result of each._

### 5.1 Accessories and Compatible Equipment

| Item | Identification | Restriction |
| --- | --- | --- |
| _TBD_ | _Part number_ | _TBD_ |

---

## 6. Operation

### 6.1 Controls and Displays

```memo-query
kind: UserInterface
display: table
columns: name, doc
sort: name
empty: "No UserInterface defined."
```

### 6.2 Operating Steps

Write one numbered procedure for each task. Give one action per step, then the response the user should see.

```memo-query
kind: [ClinicalStep, OperativeAction]
display: table
columns: name, doc
sort: name
empty: "No ClinicalStep or OperativeAction defined."
```

### 6.3 Alarms and Messages

```memo-query
kind: NotificationSpec
display: table
columns: name, priority, visualNotification, audioNotification, doc
sort: name
empty: "No NotificationSpec defined."
```

| Alarm or message | Meaning | What to do |
| --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ |

### 6.4 Faults and Emergency Actions

Say how to bring the patient and the device to a safe condition when the device fails or changes its performance.

| Sign | Immediate action | Next step |
| --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ |

---

## 7. Cleaning, Reprocessing and Reuse

State the validated method, the limit on the number of cycles, and the signs that a part must no longer be used. For a single-use device, state the known risks of using it again.

---

## 8. User Maintenance, Storage and Disposal

| Topic | Instruction |
| --- | --- |
| **Checks and maintenance by the user** | _Task and interval_ |
| **Consumables** | _How to identify and replace them_ |
| **Storage and transport** | _Limits_ |
| **Expected service life** | _TBD_ |
| **Disposal** | _Biological, sharp, battery, electrical and data hazards_ |

---

## 9. Software, Network and Security

| Topic | Instruction |
| --- | --- |
| **Minimum hardware and operating system** | _TBD_ |
| **Network conditions and open ports** | _TBD_ |
| **Accounts, access and passwords** | _TBD_ |
| **Updates and end of support** | _How updates arrive, how to check them, when support ends_ |
| **What to do about a suspected security event** | _TBD_ |

---

## 10. Reporting an Incident

In the EU, the IFU must tell users and patients to report any serious incident to the manufacturer and to the competent authority of their Member State. Add the reporting route for each other market.

| Contact | Details |
| --- | --- |
| **Manufacturer** | _Phone, email, hours_ |
| **Authority** | _One row for each market_ |

---

## 11. Content Check Against the Regulations

| Topic | Source | Section here | Applies? If not, why |
| --- | --- | --- | --- |
| Identification, special storage, sterile state, single use | MDR Annex I §23.4(a) | 2, 7, 8 | _TBD_ |
| Purpose, indications, contra-indications, patients, users | MDR Annex I §23.4(b) | 3 | _TBD_ |
| Benefits and performance | MDR Annex I §23.4(c), (e) | 3.4 | _TBD_ |
| Link to the summary of safety and clinical performance | MDR Annex I §23.4(d) | _TBD_ | _TBD_ |
| Remaining risks and side-effects | MDR Annex I §23.4(g) | 4 | _TBD_ |
| Preparation, facilities, training | MDR Annex I §23.4(i), (j) | 3.2, 5 | _TBD_ |
| Installation check, maintenance, calibration | MDR Annex I §23.4(k) | 5, 8 | _TBD_ |
| Sterile packaging, reprocessing, reuse | MDR Annex I §23.4(l) to (p) | 7 | _TBD_ |
| Use with other equipment | MDR Annex I §23.4(q) | 5.1 | _TBD_ |
| Radiation | MDR Annex I §23.4(r) | 4.4 | _TBD_ |
| Malfunction, outside influences, interference | MDR Annex I §23.4(s) | 4.4, 6.4 | _TBD_ |
| Substances and implant materials | MDR Annex I §23.4(t), (u) | _TBD_ | _TBD_ |
| Disposal | MDR Annex I §23.4(v) | 8 | _TBD_ |
| Lay users: when to consult a professional | MDR Annex I §23.4(w) | _TBD_ | _TBD_ |
| Issue date and revision | MDR Annex I §23.4(y) | 2 | _TBD_ |
| Serious incident notice | MDR Annex I §23.4(z) | 10 | _TBD_ |
| Patient information for implants | MDR Annex I §23.4(aa) | _TBD_ | _TBD_ |
| Hardware, network and security needs of software | MDR Annex I §23.4(ab) | 9 | _TBD_ |
| Accompanying documents of electrical equipment | IEC 60601-1 §7.9.2 | _All_ | _TBD_ |
| Date of issue or latest revision, prescription device | 21 CFR 801.109(e) | 2 | _TBD_ |

> **Electronic IFU:** In the EU, Implementing Regulation (EU) 2021/2226, as amended by (EU) 2025/1234, sets the conditions. It covers devices for professional users; lay users still get paper. Do the risk assessment it asks for and offer paper copies.

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
