# What stays the same in 2.x

MEMO follows [semantic versioning](https://semver.org/). A model that works with 2.0 works with every later 2.x release. A change that breaks a model needs version 3.0, and comes with a command that makes the change.

The packages of MEMO share the first number of their version, and the other two count for each package on its own. Use packages with the same first number together, and pin exact versions in a project under design control. [Versions and releases](versions.md) lists the versions that were tested together. MEMO Architect names the MEMO versions it works with in its release notes.

## Moving to 2.0

Run `memo upgrade`, or `memo migrate` without MEMO Architect. It brings a project from any 1.x version to 2.0, changes only what 2.0 needs, and lists each change. Run it with `--dry-run` first to see the list. Commit your project before you run it.

A model that imports `memo::*` and uses the common types, such as `System`, `Requirement`, `Hazard` and `RiskControlMeasure`, needs no change.

### Names that changed

One name now means one thing. The command renames these:

| In 1.2 | In 2.0 | Why |
| --- | --- | --- |
| `Interface` | `MemoInterface` | There were two types for the same thing |
| `LogicalExchange` | `LogicalTransfer` | There were two types for the same thing |
| `PhysicalFlow` | `PhysicalTransfer` | There were two types for the same thing |
| `MemoRequirement` | `Requirement` | There were two types for the same thing |
| `ModelKind` | `ArchitectureModelKind` | It is a kind of architecture model, not the MEMO kind of an element |
| `MethodologyWorkflowStep` | `ModelingStep` | "Workflow" means the work of people with a system |
| `SystemArchitect`, `SafetyEngineer` and the other nine role types | `MemoStakeholder` | They added nothing to it. The roles themselves, such as `safetyEngineer`, are still there |

### Packages that changed

A file that imports `memo::*` does not notice these. The command changes the imports of the others:

| In 1.2 | In 2.0 |
| --- | --- |
| `memo_core_common` | `memo_core_elements` |
| `memo_assurance_safety_risk` and the packages that start with it | `memo_assurance_risk` |
| `memo_extension_risk_analysis` | `memo_assurance_risk_extended`, which is part of `memo::*` |
| `memo_architecture_operational_context_stakeholders` | `memo_architecture_description` |
| `memo_methodology_core` | `memo_methodology_definitions` |
| `memo_methodology_workflow` | `memo_modeling_steps` |
| `memo_methodology_gates` | `memo_assurance_quality_gates` |

Some types moved to the package of their discipline or domain: the clinical use case, workflow, scenario and step (clinical), `Motivates` (requirements), `ErrorAtElement` (human factors), `ControlImplementedBy` (risk), `DerivesCyberRequirement` and `CrossesTrustBoundary` (cybersecurity).

### One way to write a relationship

Version 1.2 had 100 keywords that repeated a relationship type, such as `#mitigates` for `Mitigates`. They are removed, because SysML already types a connection. The command writes `#mitigates connection a connect x to y;` as `connection a : Mitigates connect x to y;`.

### Attributes that moved

In 1.2 every element had attributes that only some use. They are now on the types they are about. If your model sets one on another element, the command keeps the value as the element's own attribute.

| Attribute | Where it is now |
| --- | --- |
| `partNumber`, `revision` | What is built, bought or released: systems, components, hardware, software and releases |
| `potentialHarm`, `severityIfFailed` | `CriticalTask` |
| `selectionRationale` | `HazardRelatedUseScenario` |
| `defaultCategory`, `abuseCase`, `securityObjective` | `AttackPath` |
| `verificationEnvironment`, `stimulusSummary` | `TestScenario` |
| `assumptionSummary` | `Requirement` |
| `realizationStage`, `crossCuttingConcerns`, `subjectDescription`, `actorDescription`, `guaranteeSummary` | Removed. The package of an element says its layer, and SysML has `subject`, `actor` and `ensure` |

If failing a step can cause serious harm, add the type yourself: `action a : ScenarioStep, CriticalTask`. The command does not decide that for you.

### What was removed

| Removed | Use instead |
| --- | --- |
| `ModelingPattern`, `Archetype`, `ElementUsageRule`, `RelationUsageRule`, `MethodologyLibrary`, `ResolvedMethodology`, `DhfDocumentBinding` | The imports of a methodology and the constraints of the ontology. Nothing read these records |
| `ConsistencyRule` and its four special forms | A SysML `constraint`, as all rules of MEMO are |
| `HazardMaxControlsRule`, `SwComponentMaxInterfacesRule` | Nothing. A fixed number is not a rule for every device |
| The seven states of `RosActionExecution` | States of your own state machine |
| `DiagramIntentMapping`, `EnumRendering`, `ViewRule`, `ViewInclusionRule`, `ArtifactKindDef`, `ElementKindAlias` | Nothing used them |
| `AnatomySelector` and the anatomy presets | The [anatomy packages](../ontology/extensions/anatomy.md). The selector has selected nothing since 1.2 |
| The package `@memoarchitect/extension-risk-analysis` | The ontology, which holds its content. The command removes the dependency |

### Packages of layers and disciplines

The ontology is divided into [packages](../architecture/packages.md). Three more cases need a change, and the command makes it:

- **An editor or program that reads folders.** The definitions are no longer all in `node_modules/@memoarchitect/ontology/src`. The command adds the folders to a `syside.toml`. For another program, [Install with npm](../how-to/install/npm.md#2-point-the-modeling-environment-at-it) says which ones to add.
- **A project that uses the anatomy structures and lists only the clinical package.** The clinical package no longer installs them. The command adds the packages of the body systems it uses.
- **A logical port that sets an AADL attribute**, such as `Latency` or `Data_Rate`. AADL describes software at run time, so it is in the implementation layer. The command names AADL on that port: `port reading : LogicalPort, AADL::Feature { ... }`.

### Findings that can differ

- The rules on residual risk now also check a `Risk` that states its residual estimate itself. In 1.2 they checked only the separate `ResidualRisk` element, so most models had no check.
- Every other finding of a 1.2 model stays the same after the upgrade.

**Use one side of 2.0 in a project.** An ontology 1.2 does not work with the clinical package from 2.0, and the other way round. npm refuses such an installation, and MEMO reports one error that names both versions. A project that stays on 1.2 keeps working, also with a newer MEMO Tools. MEMO Architect always uses the ontology it comes with.

## What the promise covers

| Part | What does not change in 2.x |
| --- | --- |
| Ontology | The names of definitions, attributes, relationship ends, enumeration values and packages, and their meaning. The type of an attribute does not change, and an optional attribute does not become required |
| Clause library | The names of the standards and clauses |
| Rules | The id of a rule and what it checks |
| Document templates | The id of a template |
| Command line | The names of the commands and options of `memo` and `memo-architect` |
| Code | The names that `@memoarchitect/tools` and `@memoarchitect/architect/plugin` export |
| Project files | A project that opens in 2.0 opens in later 2.x releases |

## What can change in a 2.x release

- New definitions, optional attributes, enumeration values, clauses, templates and commands.
- New rules, at the severity of a warning or lower. A new rule can report something in a model that had no findings. A project can tailor it.
- A rule can be corrected when it reports something that is not a fault, or misses a fault that it says it checks. The release notes name each one.
- The text of rules, labels, descriptions and document templates.
- The pages of MEMO Architect, and how diagrams are drawn.
- The generated short ids of elements that state no id of their own. State `providedId` on an element that other records refer to.
- The supported versions of the SysML compilers.

A name that will be removed in 3.0 is first marked as deprecated in a 2.x release, with its replacement.

## What is deprecated

Nothing at the moment. Names that were deprecated in 1.x are removed in 2.0.

## What is still a draft

These parts are there so that you can use them, but they are not covered by the promise. A 2.x release can change them, and its release notes say how to update a model.

| Part | Why |
| --- | --- |
| SPECTRA: `SpectraFlowAssertion`, `SpectraDataClassificationKind`, `ExchangeTerm`, `ExchangeField`, and the export and import in MEMO Architect | They follow SPECTRA 1.0 beta 1. OMG can change the format before the final version |
| Behavior trees: `BehaviorTree` and its nodes | New in 1.0 |
| The risk analysis records, `RiskAnalysis...` | New in 1.0 |
| `ControlledArtifact` and `DocumentDefinition` | They overlap. One way to record a document will replace them |
| The `memo-query` block in documents and dashboards, and the `memo.dhf.yaml` file | A standard query language and one way to choose documents will replace them |

## Standards and regulations

The clause library records which edition of a standard or regulation it describes. When a new edition is published, a 2.x release can add its clauses. It does not remove the clauses that a model already refers to.

MEMO helps a team to organize its records. Using it does not make a product or a process compliant.
