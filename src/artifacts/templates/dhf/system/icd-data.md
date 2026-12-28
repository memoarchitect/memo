---
id: icd-data
title: Data Interface Control Document
category: Architecture & Design
standard: ISO/IEC/IEEE 42010:2022
clauses: ["5", "6", "IEC 62304:2006+AMD1:2015 §5.3.2", "IEC 62304:2006+AMD1:2015 §5.4.3", "21 CFR Part 820 §820.10(c)", "ISO 13485:2016 §7.3.4"]
required_for: ["CE", "FDA_510k", "FDA_PMA", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This Data Interface Control Document (Data ICD) defines the logical data models, semantic meanings, units, coordinate frames, wire encodings, quality-of-service budgets, and schema evolution rules for data exchanged across interfaces of **{{project.product}}**.

### 1.1 What Belongs in This Document
- Data producers, consumers, clinical/operational semantics, and privacy/PHI classification.
- Logical data models, schemas, and persistence boundaries (`DataModel`).
- Message/record catalog: field definitions, data types, units, valid ranges, coordinate frames, encoding/endianness, timestamps, sequence counters, and integrity checks.
- Quality-of-service (QoS) constraints: publish rates, end-to-end latency budgets, staleness thresholds, and loss/reordering policies.
- Schema versioning, backward/forward compatibility rules, and data security/audit requirements.

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Physical connectors, cables, pinouts, mechanical mounting, and electrical isolation** → *System / Component ICD* (`system/icd-system`) or *System-to-System ICD* (`system/icd-interface`).
- **Internal software algorithms and state machines** → *Software Component / Sub-system Design Specification* (`iec-62304/detailed-design`).
- **Full threat modeling and attack path analysis** → *Cybersecurity Threat Model* (`fda-cybersecurity/threat-model`).

---

## 2. Data Exchange Context and Ownership

Identify the producing and consuming systems/components, the clinical or operational meaning of the data, and whether the payload contains Protected Health Information (PHI) or safety-critical control/measurement values.

### 2.1 Logical Data Interfaces and Ports

```memo-query
kind: [LogicalInterface, SoftwareDataPort, SoftwareEventDataPort, ComponentExchange]
display: grouped
group_by: component
columns: name, kind, doc
sort: kind
empty: "No logical or software data interfaces defined."
```

| Data Stream / Channel | Producer | Consumer(s) | Safety Criticality (Class A / B / C) | Contains PHI / PII | Clinical / Operational Purpose |
| --- | --- | --- | --- | --- | --- |
| _e.g., PoseTelemetry_ | _Tracking Subsystem_ | _Control & Display_ | _Class C_ | _No_ | _Real-time tool pose for guidance_ |
| _e.g., PatientStudyExport_ | _Host Console_ | _Hospital EHR / PACS_ | _Class B_ | _Yes_ | _DICOM / HL7 FHIR procedure record_ |

---

## 3. Logical Data Models and Schemas

```memo-query
kind: DataModel
display: table
columns: name, schemaReference, persistenceScope, doc
sort: name
empty: "No DataModel elements defined in the model."
```

### 3.1 Reference Conventions (Units, Coordinate Frames, and Time)

Explicitly define conventions shared across messages so producers and consumers cannot silently disagree:
- **Units of Measure:** SI units, or units accepted for use with SI (e.g., `mm`, `mL/h`, `kPa`, `rad`, `ms`) — never implicit.
- **Coordinate Reference Frames:** Origin, axis orientation (right-handed/left-handed), quaternion convention (`[w, x, y, z]` vs. `[x, y, z, w]`), and transformation hierarchy (e.g., patient frame, camera/endoscope frame, robot base frame).
- **Time & Clock Synchronization:** Epoch (UTC vs. monotonic boot time), resolution (ms/µs/ns), clock-sync mechanism (PTP/NTP/hardware sync), and maximum tolerable clock skew.
- **Missing / Invalid Value Representation:** Explicit sentinel/validity flags (never silent zero-substitution for missing sensor data).

---

## 4. Message Catalog and Wire Mapping

Document each message, frame, file format, or API payload carried across the interface.

### 4.1 Wire Format and Encoding Summary

| Message / Payload ID | Serialization (Protobuf / JSON / CBOR / Binary / HL7 / DICOM) | Byte Order / Character Set | Integrity Check (CRC-32 / HMAC / Signature) | Schema File / Ref |
| --- | --- | --- | --- | --- |
| _TBD_ | _TBD_ | _Little-endian / UTF-8_ | _CRC-32C + sequence counter_ | _schemas/v1/msg.proto_ |

### 4.2 Field-Level Payload Specification

| Message ID | Field Name | Data Type | Units / Frame | Valid Range / Enum | Required | Semantics & Out-of-Range Handling |
| --- | --- | --- | --- | --- | --- | --- |
| _MSG-001_ | `timestamp_ns` | `uint64` | _ns (monotonic)_ | _> 0_ | _Yes_ | _Reject stale frame if age > budget_ |
| _MSG-001_ | `sequence_id` | `uint32` | _count_ | _0..2^32-1_ | _Yes_ | _Detect dropped or reordered packets_ |

---

## 5. Quality of Service, Latency, and Fault Semantics

### 5.1 End-to-End Flows and Latency Budgets

```memo-query
kind: EndToEndFlow
display: table
columns: name, latencyBudgetMs, analysisPurpose, doc
sort: name
empty: "No EndToEndFlow elements defined."
```

### 5.2 Staleness, Loss, and Backpressure Rules

| Channel | Nominal Rate | Max Latency Budget | Staleness Timeout | Dropped / Corrupt Frame Action | Buffering / Replay Policy |
| --- | --- | --- | --- | --- | --- |
| _TBD_ | _e.g., 100 Hz_ | _≤ 20 ms_ | _50 ms_ | _Discard + increment fault counter_ | _No replay for real-time control_ |

---

## 6. Schema Versioning and Compatibility Policy

- **Versioning Scheme:** Semantic versioning (`MAJOR.MINOR.PATCH`) embedded in message headers or handshake negotiation.
- **Backward / Forward Compatibility:** Rules for adding optional fields, deprecating fields, and rejecting breaking `MAJOR` mismatches before entering clinical mode.
- **Configuration Artifacts:** Reference controlled schema/IDL definitions tracked in the model:

```memo-query
kind: ConfigurationArtifact
display: table
columns: name, configurationScope, version, doc
sort: name
empty: "No ConfigurationArtifact elements defined."
```

---

## 7. Data Security, Privacy, and Auditability

- **Transport & Storage Protection:** Encryption in transit (e.g., TLS 1.3 / DTLS) and at rest for stored logs or exports.
- **PHI Minimization & De-identification:** Rules for stripping or pseudonymizing patient identifiers in service logs, telemetry, and crash dumps.
- **Audit Logging:** Tamper-evident logging of schema-version handshakes, integrity failures, and clinical record exports (IEC 81001-5-1, FDA Cybersecurity Guidance).

---

## 8. Data Interface Verification Criteria

- [ ] Schema validation and golden-vector serialization/deserialization tests pass on both producer and consumer.
- [ ] Unit, coordinate-frame, and endianness conversions are verified end-to-end.
- [ ] Fuzzing / malformed-payload, staleness-timeout, and sequence-gap fault-injection tests pass without unsafe behavior.

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
