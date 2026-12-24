# Next release

The changes on this page are in the repository and are not yet published to npm. The version number is set when the release is made. The release has breaking changes, so it raises the minor number.

## Update an existing model

| Before | Now |
| --- | --- |
| `DeployedOn` between runtime software and what it runs on | `RunsOn` |
| `DeploysTo` | `DeployedOn` |
| `BuildsInto` | `PackagedIn` |
| `HostedBy` | Containment: nest the node, or link it with `ContainsPart` |
| `goalStatement` on a use case | `useCaseStatement` |
| `HazardRelatedScenario` | `HazardArisesIn` |
| `ClinicalProcedureWorkflow` | `ClinicalProcedure`, with a `ClinicalWorkflow` |
| `OperativeScenario` and `OperativeAction` in a clinical workflow | `ClinicalScenario` and `ClinicalStep` |
| `vulnerabilityDisposition` on a vulnerability | `VulnerabilityAssessment` |
| A `ConformsTo` link to `cfr820_30` or one of its paragraphs | A link to `cfr820_10c`, and one to the matching ISO 13485 clause |

## Deployment relations renamed

**Breaking.** The three deployment relations now say what each one states:

- `PackagedIn` links a software element to the `SoftwareDeploymentUnit` that contains it. It was `BuildsInto`.
- `DeployedOn` links a deployment unit to the `ProcessingNode` it is installed on. It was `DeploysTo`.
- `RunsOn` links a software component or a runtime environment to the runtime environment or processing node it executes on. It was `DeployedOn`.

`DeployedOn` is still a valid name with a different meaning. Rename it to `RunsOn` first, and `DeploysTo` to `DeployedOn` second. In the other order, the two relations become one and cannot be told apart.

```sysml
allocation : PackagedIn allocate infusionManager to pumpFirmware;
allocation : DeployedOn allocate pumpFirmware to mainController;
allocation : RunsOn allocate infusionControlThread to rtosPartition;
```

## Containment replaces HostedBy

**Breaking.** `HostedBy` is removed. A board or enclosure contains its processing node, and containment is not an allocation.

To update a model, nest the node in the part that contains it. Where the two are declared apart, link them with `ContainsPart`. The container comes first, so the two ends change places:

```sysml
// Before
allocation : HostedBy allocate mcu to mainBoard;

// Now
connection : ContainsPart connect mainBoard to mcu;
```

Do not convert a link that says where software runs. Use `DeployedOn` for a deployment unit and `RunsOn` for runtime software.

## Use cases and clinical procedures

**Breaking.** MEMO says "use case" throughout. `goalStatement` is now `useCaseStatement`.

- `ClinicalProcedure`, in the clinical extension, is a kind of `ClinicalUseCase`. It replaces `ClinicalProcedureWorkflow`. A procedure has a `ClinicalWorkflow`, and it states its indications, target anatomy and endpoints.
- `ClinicalChallenge` and `ClinicalOpportunity` record what was learned about a procedure. `ClinicalLeadsToNeed` links each one to the need it leads to.
- `ClinicalInstrument` is the base for the instruments that a project declares. `Uses` links a step to an instrument, and `ActsOn` links it to what it acts on.
- `ArisesIn` links a need to the work in which it arises.
- The trigger, the pre- and post-conditions and the expected result of the work are stated on the workflow, once for all its scenarios. An alternate scenario states only what differs. `CR-ONT-138` checks this.

## Scenarios and steps typed by level

**Breaking.** A scenario and a step now say which level they are at, as the use case and the workflow do.

- `ClinicalScenario` and `ClinicalStep` are new. Use them in a `ClinicalWorkflow`. `OperativeScenario` and `OperativeAction` stay for an `OperationalWorkflow`. `Scenario` and `ScenarioStep` are their abstract bases.
- `FunctionalScenario` and `FunctionalStep` are new. A functional flow has scenarios, and the steps are theirs. A flow that owns its steps is still read.
- `likelihood` is on `OperativeScenario` only, and `plannedSuccessProbability` on `OperativeAction` only, because both describe work with a selected system.
- `CR-ONT-139` reports a scenario or a step in work of the other level. `CR-ONT-140` reports an operational workflow that refines a clinical workflow, scenario or use case instead of a clinical step. `CR-ONT-141` warns when a functional flow owns a functional step itself.
- A clinical step needs an operational workflow only where a system takes part. A step without one is complete.

To update a model, change the scenarios and steps of each clinical workflow to the clinical types. Their ids do not change. Move a refinement from an operational workflow to a clinical workflow onto the clinical step the work belongs to.

## States and behavior trees in the logical layer

`StateMachine`, `ModeConfiguration` and `TransitionRecord` move from the functional layer to the logical layer, because a state belongs to a component. An import of the whole of MEMO still finds them.

- `InvokesFunction` links a state, or an action or condition node of a behavior tree, to the function it invokes. A state states it with `entry`, `do` or `exit`. A component still performs its function. `CR-ONT-142` reports any other source.
- `BehaviorTree` and its control, decorator, action, condition and subtree nodes are new. `CR-ONT-143` checks the number of children of each node.

See [State what a component does in each mode](../ontology/logical.md#state-what-a-component-does-in-each-mode) and [Decide with a behavior tree](../ontology/logical.md#decide-with-a-behavior-tree).

## Systems, subsystems and containers

- `HardwareSystem` and `HardwareSubsystem` are new physical assemblies, and `SoftwareSubsystem` is a new software element.
- `ComponentContainer` and `GroupedIn` group logical components on a stated basis, and `MemoContainmentView` shows them.
- `RealizesCapability` links a system or a component to the operational capability it provides. `RealizesFeature` accepts a system, a component or a variant.

## Calls to the API of a SOUP item

`APICall` is a call to the API of a SOUP item. A component function that is allocated to the SOUP item performs it, and `CallsVersion` names the versions the call was checked against. `CR-MED-117` checks both. See [Trace a SOUP function to its calls and tests](../ontology/implementation.md#trace-a-soup-function-to-its-calls-and-tests).

## Cybersecurity

**Breaking.** `vulnerabilityDisposition` is removed from `Vulnerability`. `VulnerabilityAssessment` states the decision for one vulnerability in one software item and system, with the statuses that VEX documents use: under investigation, not affected, affected and fixed. `CR-MED-042` and `CR-MED-043` check that each vulnerability is assessed and that each decision has its reason.

- `SecurityAssessmentScope` replaces the text attribute `assessmentScope`.
- A threat has one or more STRIDE categories in `threatCategory`. `cweReference` and `controlReference` accept several values.
- `StoredInformation` names information that is kept and says if it is encrypted at rest. `informationDomain` says what kind of information an asset holds.
- `SpectraFlowAssertion` states, on a flow or an interface of the model, what the architecture does not say about data on the move: how sensitive it is, whether it is encrypted and whether the receiver checks who sent it. It is based on SPECTRA 1.0 beta 1. Everything else a SPECTRA exchange asks for comes from MEMO's own elements: the protocol from `Interface.protocol`, the crossing of a boundary from `SecurityAssessmentScope`, the kind of a component from its own MEMO kind, its zone from `TrustBoundary.enclosedElement` and its exposure from `AttackSurface.exposureLevel`.
- `ExchangeField` states which MEMO element fills each column of the SPECTRA tables. The export and the import of MEMO Architect both read it. See [Mapping to SPECTRA](../ontology/spectra-mapping.md).
- `AttackSurfaceExclusion` records that an entry point is not a way in, with the reason.

See the [Cybersecurity](../ontology/cybersecurity.md) layer.

## Risk management

**Breaking.** `HazardRelatedScenario` is now `HazardArisesIn`, and its target is any action: a scenario, a step or a function.

- A risk can state its probability in two factors, its risk zone before and after control, and its benefit-risk decision. A risk control can state what it changes and by how much.
- A software failure mode can state its category and its fault condition.
- The `risk_analysis` extension is new and optional. It adds essential performance assessments, adverse events, clinical study hazards, post-market signals and the risks that a control introduces.
- Citation-only standards packs are added for ISO/TR 24971, IEC 61025, ISO 14155, ISO/TR 20416 and IEC/TR 80002-1. They identify clauses and do not reproduce the text of the standard.

## Data fields only on items that carry data

**Breaking.** `semantics`, `unit`, `encoding` and `timestampRequired` move from `MemoItem` to `DataItem`, `InterfaceItem` and `LogicalExchangeItem`. A model that sets them on another kind of item, such as a risk item, must remove them or change the item's type.

## Hardware port types

`PhysicalPort` now has subtypes for the technology a port uses: `AnalogPort`, `DigitalPort`, `DiscretePort`, `PulsePort` and `PowerPort`, with serial, USB, Ethernet, video and wireless types under `DigitalPort`. A question about `DigitalPort` finds all of them. See [Choose a port type](../modeling/hardware.md#choose-a-port-type).

- A digital port states the most it can carry in `maximumBitRateBps`. The types for one speed have it filled in, such as `Ethernet1000BaseTPort` and `Usb3Gen2Port`. `PhysicalInterface.bitRateBps` stays the rate of one link.
- `CR-ONT-144` warns when a link is faster than either of its ports. `CR-ONT-145` warns when it joins ports that signal in different ways. `CR-ONT-146` warns when its `signalingKind` disagrees with its ports.
- A rule now reads an attribute value that an element has from its type. Before, it read only what the element itself stated.

Existing ports and links stay valid. A model that already declares a port type with one of these names must rename its own.

## Query a model from Python

`memo_model.py`, which ships in `@memoarchitect/tools`, now answers questions about MEMO kinds and relations. `of_kind` finds the usages of a type and of the types under it, `linked` follows a relation, `contents` lists what is inside an element, and `value` reads an attribute, inherited or not. The answers are the same with each supported compiler.

[Query a model from Python](../how-to/query-from-python.md) explains the setup, with four starter scripts on a new sample model, the patient warmer. It also covers the Python libraries and REPLs of OpenSysML, SysML Toolkit and SysIDE.

## Requirements and terms

- `RequirementTypeKind` adds user need, SOUP, firmware, security, usability, labeling and regulatory requirements.
- `GlossaryTerm` and `Abbreviation` record the terms that documents use.

## 21 CFR Part 820 as it is now

**Breaking.** The clause library described section 820.30, which FDA removed on February 2, 2026. The library now holds sections 820.10 and 820.10(c). Section 820.10(c) applies ISO 13485:2016 clause 7.3, so the FDA 510(k) and PMA regimes now require the ISO 13485 clauses too, and a coverage report for an FDA device lists them.

| Removed | ISO 13485 clause to link to |
| --- | --- |
| `cfr820_30b` | `iso13485Clause7_3_2`, new |
| `cfr820_30c` | `iso13485Clause7_3_3` |
| `cfr820_30d` | `iso13485Clause7_3_4` |
| `cfr820_30e` | `iso13485Clause7_3_5`, new |
| `cfr820_30f` | `iso13485Clause7_3_6` |
| `cfr820_30g` | `iso13485Clause7_3_7` |
| `cfr820_30h` | `iso13485Clause7_3_8`, new |
| `cfr820_30i` | `iso13485Clause7_3_9` |
| `cfr820_30j` | `iso13485Clause7_3_10` |

The standard keeps its element, `cfr21Part820`. All document templates that cited section 820.30 cite the new clauses.

## FDA cybersecurity guidance as it is now

**Breaking.** FDA replaced its cybersecurity guidance on February 3, 2026. The clause library now describes that edition, and its names no longer carry a year, so the next edition does not rename them.

| Before | Now |
| --- | --- |
| `fdaCybersecurity2023` | `fdaCybersecurity` |
| `memo_artifacts_standards_fda_cybersecurity_2023` | `memo_artifacts_standards_fda_cybersecurity` |
| `FDA Cybersecurity Guidance 2023` in a document's `standard:` or `clauses:` | `FDA Cybersecurity Guidance` |
| ids `STD-FDA-CYBER-2023-…` | ids `STD-FDA-CYBER-…` |

The clause elements, such as `fdaCyberSection5A`, keep their names and their section numbers.

Section VII, on cyber devices, is new: `fdaCyberSection7`. The post-market surveillance plan and the SBOM cite it.

## EU MDR and FDA labeling clauses

The clause library now holds the EU MDR (`euMdr`, Regulation (EU) 2017/745) and FDA's device labeling rule (`cfr21Part801`, 21 CFR Part 801). It holds only the articles, annex sections and paragraphs that a document template cites. It also adds clauses for complaints, servicing, labeling, and corrective and preventive action to ISO 13485 and 21 CFR Part 820, and the marking and accompanying document clauses of IEC 60601-1.

A coverage report lists these clauses for a device in the CE and MDR regimes, or in the FDA regimes, so its number of open clauses goes up. No existing link changes.

## Document templates

- New templates: system-of-systems, hardware architecture and hardware design descriptions, three interface control documents, a test protocol, bench test and technical reports, a clinical study protocol and report, and a model health report.
- New clinical evaluation templates for EU MDR Article 61 and Annex XIV: evaluation plan and report, and post-market clinical follow-up plan and report.
- New labeling and user documentation templates: instructions for use, labeling specification and symbols checklist, service and maintenance manual, quick reference guide, and operator training plan.
- New planning, regulatory and quality templates: design and development plan, EU MDR Annex I checklist, EU declaration of conformity form, post-market surveillance plan, periodic safety update report, and nonconformance and CAPA record.
- The system architecture, software architecture and software detailed design templates are rewritten. Their ids do not change. Each says what belongs in the document and what belongs elsewhere.
- The design control templates (user needs, inputs, outputs, reviews, verification, validation, transfer, changes, index) are rewritten with the same ids. They now show which requirement each design element satisfies and which test verifies it, and list the test runs.
- The risk management templates are rewritten with the same ids. They show risks before and after control, the chain from hazard to harm, and what each control mitigates. The interface section of the FMEA now lists the failure modes of interfaces and ports; it was always empty.
- The software templates (development plan, requirements, integration and system test, traceability, change log, SOUP documents, software bill of materials) are rewritten with the same ids. The traceability matrix now separates system from software requirements. The system test plan records unresolved anomalies, and the change log records the version history, as FDA's 2023 software guidance describes.
- The usability templates (plan, use specification, task analysis, use-related risk analysis, user interface specification, formative and summative evaluation) are rewritten with the same ids. They follow FDA's human factors guidance of May 2026, and show use errors with the task and the element where each one happens. The use-related risk analysis listed hazards by a layer that no hazard has; it now lists the use errors.
- The cybersecurity templates (threat model, architecture, vulnerability assessment, surveillance plan, incident response) are rewritten with the same ids. They follow FDA's cybersecurity guidance of February 2026, and show assets, entry points, trust boundaries, threats, findings and security controls from the model. Response times that no source supports are removed.
- The system and hardware requirements specifications, the standards conformance checklist and the standards traceability matrix are rewritten with the same ids. The hardware specification separates electromagnetic emissions (IEC 60601-1-2 clause 7) from immunity (clause 8), and the matrix also covers usability, quality management and cybersecurity standards.
- The new and rewritten templates cite 21 CFR 820.10(c) and ISO 13485 clause 7.3 for design and development. Section 820.30 was removed from 21 CFR Part 820 on February 2, 2026.

## Examples and documentation

- [SysML diagram samples](../examples/sysml-diagram-samples.md) has one sample for each kind of diagram.
- [External references](../reference/external-references.md) lists the standards, libraries and tools that MEMO refers to, and how each one is used.

## A block diagram belongs to one part

`MemoInternalBlockView` and `MemoBlockDefinitionView` now declare `subjectElement` as one `MemoPart`: the root of a block definition diagram, or the part whose inside an internal block diagram details. The other parts come from what the view exposes. Two new rules, both warnings, find diagrams that float:

- `CR-ONT-147` and `CR-ONT-148`: the diagram is linked to no single part. Set `subjectElement`, or expose one part and nothing beside it. A diagram that exposes a whole package is linked to no part.

See [The part a block diagram belongs to](../reference/areas/viewpoints.md#the-part-a-block-diagram-belongs-to).

## A part is declared once

`CR-ONT-149`, a warning, finds the same part declared twice: two parts with one name and one type, in the same whole or with one of them in none. Usages of one shared definition, parts that a relationship joins, and parts in different wholes are not reported.

## Nested system view

`MemoNestedSystemView` opens one system or part level by level, down through the hardware and software that realize it. It states the part in `subjectElement` and, when wanted, one structure in `nestedStructure`: logical, hardware or software. The drawing is worked out from the model, so it has no layout to save. `CR-ONT-150` warns when the view is linked to no single part.

See [A nested system view](../reference/areas/viewpoints.md#a-nested-system-view).

## A view inside a bigger view

A view can reuse a smaller one, `ref view controlDetail :> firingControlIBD;`, or declare one in its body. The bigger view shows what the small view shows, so the small view is written once. A view declared inside another is now in the view list.

See [A view inside a bigger view](../reference/areas/viewpoints.md#a-view-inside-a-bigger-view).
