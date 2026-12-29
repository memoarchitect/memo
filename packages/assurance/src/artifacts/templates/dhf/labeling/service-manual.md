---
id: service-manual
title: Service and Maintenance Manual
category: Labeling & User Documentation
standard: IEC 60601-1:2005+AMD1:2012+AMD2:2020
clauses: ["7.9.3", "Regulation (EU) 2017/745 §Annex I §23.4(k)", "ISO 13485:2016 §7.5.4", "21 CFR Part 820 §820.35(b)"]
required_for: ["CE", "MDR", "FDA_510k"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This manual gives trained service staff what they need to install, check, maintain and repair **{{project.product}}**, and to return it to use safely. It serves as the technical description that IEC 60601-1 asks for with electrical equipment.

### 1.1 What Belongs in This Document
- Who may service the device, and the hazards they face.
- Installation, acceptance checks and calibration.
- Preventive maintenance tasks and intervals.
- Fault finding, replacement of parts, and the tests after a repair.
- Software installation, updates and security care during service.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Daily use, cleaning and user checks** → *Instructions for Use* (`labeling/ifu`).
- **Drawings and design detail** → *Hardware Detailed Design* (`iec-60601/hw-detailed-design`).
- **Results of one service visit** → the service record (Section 9 lists what it holds).
- **Analysis of service data for safety signals** → the post-market surveillance records.

> **Regulatory basis:** Regulation (EU) 2017/745, Annex I, section 23.4(k), and IEC 60601-1 §7.9.3 for the technical description. ISO 20417:2026 covers the information that a manufacturer supplies.

---

## 2. Service Personnel and Safety

| Task group | Who may do it | Training needed |
| --- | --- | --- |
| _User-level checks_ | _TBD_ | _TBD_ |
| _Preventive maintenance_ | _TBD_ | _TBD_ |
| _Repair inside the enclosure_ | _TBD_ | _TBD_ |

### 2.1 Hazards During Service

Use the list to find the situations that can also arise with covers off, power on or safeguards disabled. State the protection for each.

```memo-query
kind: HazardousSituation
display: table
columns: name, doc
sort: name
empty: "No HazardousSituation defined."
```

---

## 3. Technical Description

### 3.1 Ratings and Limits

| Item | Value |
| --- | --- |
| **Supply voltage, frequency and power** | _TBD_ |
| **Fuses and protective devices** | _Type and rating_ |
| **Operating, transport and storage conditions** | _TBD_ |
| **Protection class and applied part type** | _TBD_ |
| **Essential performance** | _TBD_ |

### 3.2 Hardware Parts

```memo-query
where: kind is PhysicalElement
display: table
columns: name, kind, doc
sort: name
empty: "No hardware part defined."
```

### 3.3 Software Parts

```memo-query
kind: [SoftwareSystem, SoftwareComponent, SoftwareModule]
display: table
columns: name, kind, doc
sort: name
empty: "No software part defined."
```

### 3.4 Released Configurations

```memo-query
kind: ReleaseRecord
except: [DocumentRevision, SOUPVersion]
display: table
columns: name, partNumber, revision, softwareVersion, releaseDate
sort: name
empty: "No ReleaseRecord defined."
```

---

## 4. Installation and Acceptance

1. _Check the site: power, earth, space, floor load, network._
2. _Install and connect the device._
3. _Set the configuration and record it._
4. _Do the electrical safety tests and the functional checks._
5. _Record the results and hand over the device._

---

## 5. Preventive Maintenance

Base each interval on reliability data, wear tests or the supplier's data, and give the source.

| Task | Interval | Tools and materials | Acceptance criterion | Basis for the interval |
| --- | --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ |

### 5.1 Calibration

| Parameter | Limit | Reference equipment | Interval |
| --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ |

---

## 6. Fault Finding and Repair

### 6.1 Alarms and Messages

```memo-query
kind: NotificationSpec
display: table
columns: name, priority, visualNotification, audioNotification, doc
sort: name
empty: "No NotificationSpec defined."
```

### 6.2 Faults

| Sign or code | Likely cause | Check | Repair |
| --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ |

### 6.3 Parts That May Be Replaced

| Part | Part number | Who may replace it | Tests after replacement |
| --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ |

---

## 7. Software, Data and Security

| Topic | Instruction |
| --- | --- |
| **Check that software is genuine before installing it** | _TBD_ |
| **Service accounts and remote access** | _Who holds them, how they are closed after the visit_ |
| **Patient data on the device** | _How it is protected during service and erased before disposal or return_ |
| **Settings to restore after service** | _TBD_ |

---

## 8. Return to Use

The device goes back to use only when each check that applies has passed.

| Check | Limit | Applies after |
| --- | --- | --- |
| _Electrical safety (for example, to IEC 62353)_ | _TBD_ | _TBD_ |
| _Functional check, with alarms_ | _TBD_ | _TBD_ |
| _Safety functions and interlocks_ | _TBD_ | _TBD_ |
| _Labels present and readable_ | _TBD_ | _Every visit_ |

---

## 9. Service Record

21 CFR 820.35(b) lists what a US service record must hold, and ISO 13485 §7.5.4 asks for service records to be analyzed. Record at least:

- the device name, its UDI or other identification, and the date of service;
- who did the work, what was done, and the test and inspection data;
- any sign of a complaint or reportable event, and to whom it was passed.

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
