---
id: detailed-design
title: Software Component and Sub-system Design Specification
category: Architecture & Design
standard: IEC 62304:2006+AMD1:2015
clauses: ["5.4", "5.4.1", "5.4.2", "5.4.3", "5.4.4", "21 CFR Part 820 §820.10(c)", "ISO 13485:2016 §7.3.4"]
required_for: ["CE", "FDA_510k", "FDA_PMA", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Document Scope

This Software Component and Sub-system Design Specification (SDS) provides the implementation-ready detailed design for **{{project.product}}** software subsystems, modules, and software units in accordance with IEC 62304:2006+AMD1:2015 §5.4 and ISO 13485:2016 §7.3.4 (required by 21 CFR 820.10(c)).

> **Authoring guidance:** Create one SDS per major software subsystem (or a unified SDS for smaller Class A/B devices) so that each document remains focused, reviewable, and traceable to its parent software items in the *Software Architecture Description*.

### 1.1 What Belongs in This Document
- Decomposition of scoped software subsystems into software modules/units and callable subprograms (IEC 62304 §5.4.1).
- Allocated component functions, algorithms, clinical performance claims, and state behavior.
- Data models, persistence schemas, and configuration artifacts.
- User interface software elements, UI states, events, and interaction flows (for UI subsystems).
- Detailed software port and exchange contracts (message payloads, timing, error codes) (IEC 62304 §5.4.3).
- Error handling, defensive programming, resource budgets, and unit verification criteria (IEC 62304 §5.4.2).

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Device-wide software partitioning, runtime deployment, and SOUP selection** → *Software Architecture Description* (`iec-62304/sad`).
- **System-level HW/SW allocation** → *System Architecture Description* (`system/sad`).
- **Hardware register maps and physical circuit design** → *Hardware Component / Sub-system Design Specification* (`iec-60601/hw-detailed-design`).
- **Unit/integration test execution results** → *Software Integration Test Plan* (`iec-62304/integration-test`).

---

## 2. Scoped Software Subsystems, Modules, and Subprograms (IEC 62304 §5.4.1)

### 2.1 Software Subsystems in Scope

```memo-query
kind: SoftwareSubsystem
display: table
columns: name, safetyClass, complexity, doc
sort: name
empty: "No SoftwareSubsystem elements defined."
```

### 2.2 Software Modules / Units

```memo-query
kind: SoftwareModule
except: SOUPSoftwareModule
display: table
columns: name, moduleKind, safetyClass, implementationLanguage, namespacePath, responsibility, doc
sort: name
empty: "No SoftwareModule elements defined."
```

### 2.3 Callable Subprograms

```memo-query
kind: SoftwareSubprogram
display: table
columns: name, safetyClass, complexity, doc
sort: name
empty: "No SoftwareSubprogram elements defined."
```

---

## 3. Allocated Functions, Algorithms, and Behavioral Design

### 3.1 Component Functions

```memo-query
kind: ComponentFunction
display: table
columns: name, doc
sort: name
empty: "No ComponentFunction elements defined."
```

### 3.2 Algorithms and Clinical Logic

```memo-query
kind: Algorithm
display: table
columns: name, algorithmKind, inputSummary, outputSummary, clinicalPerformanceClaim, doc
sort: name
empty: "No Algorithm elements defined."
```

### 3.3 State Machine and Control Flow

{{diagram:state-machine}}

> **Authoring guidance:** For every stateful software unit, define valid states, legal transitions, guard conditions, timeout handling, and recovery/fail-safe behavior for invalid inputs or unexpected events.

---

## 4. Data Models and Configuration Artifacts

### 4.1 Data Models and Persistence

```memo-query
kind: DataModel
display: table
columns: name, schemaReference, persistenceScope, doc
sort: name
empty: "No DataModel elements defined."
```

### 4.2 Configuration Artifacts

```memo-query
kind: ConfigurationArtifact
display: table
columns: name, configurationScope, version, doc
sort: name
empty: "No ConfigurationArtifact elements defined."
```

---

## 5. User Interface Software Design (If Applicable)

Include this section for subsystems that implement operator or patient user interfaces; cross-reference the *User Interface Specification* (`iec-62366/ui-spec`) for usability requirements.

### 5.1 UI Elements and Screens

```memo-query
kind: [UserInterface, UIElement]
display: table
columns: name, kind, doc
sort: kind
empty: "No UserInterface or UIElement elements defined."
```

### 5.2 UI States, Events, and Interaction Flows

```memo-query
kind: [StateMachine, UIAction, InteractionFlow]
display: table
columns: name, kind, doc
sort: kind
empty: "No UI behavioral elements defined."
```

---

## 6. Detailed Software Interface Contracts (IEC 62304 §5.4.3)

Define the exact input/output data types, units, ranges, call/event semantics, and timing contracts for each software port and component exchange.

```memo-query
kind: [SoftwareDataPort, SoftwareEventPort, SoftwareEventDataPort, ComponentExchange]
display: grouped
group_by: component
columns: name, kind, doc
sort: kind
empty: "No detailed software ports or component exchanges defined."
```

| Interface / Port | Direction | Payload / Data Type | Valid Range / Units | Rate / Timing Constraint | Error / Timeout Behavior |
| --- | --- | --- | --- | --- | --- |
| _TBD_ | _In / Out_ | _TBD_ | _TBD_ | _e.g., 100 Hz / 10 ms max_ | _Latched fault + safe state_ |

---

## 7. Error Handling, Resource Budgets, and Defensive Design

| Software Unit | Stack / Heap / CPU Budget | Concurrency & Locking Strategy | Input Validation & Bounds Checks | Fault Detection & Recovery |
| --- | --- | --- | --- | --- |
| _TBD_ | _e.g., 4 KB stack, no dynamic alloc_ | _Lock-free ring buffer / mutex_ | _Range + NaN + CRC check_ | _Return error code; notify watchdog_ |

---

## 8. Detailed Design Verification Criteria (IEC 62304 §5.4.4)

Record who reviewed the detailed design, against which version of the architecture, and what they found.

- [ ] Every software unit traces to a parent software item in the *Software Architecture Description* and to *SRS* requirements.
- [ ] No unit uses an interface, resource or dependency that the architecture does not show.
- [ ] Each interface states its data types, ranges, units, error codes and timing, so that two engineers would build the same thing.
- [ ] Each risk control assigned to this subsystem has a design element and a planned test.
- [ ] The planned unit tests and coverage goals suit the unit's software safety class.

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
