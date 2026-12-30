# What stays the same in 1.x

From version 1.0, MEMO follows [semantic versioning](https://semver.org/). A model that works with 1.0 works with every later 1.x release. A change that breaks a model needs version 2.0.

The packages of MEMO share the first number of their version, and the other two count for each package on its own. Use packages with the same first number together, and pin exact versions in a project under design control. [Versions and releases](versions.md) lists the versions that were tested together. MEMO Architect names the MEMO versions it works with in its release notes.

## The exception in 1.2.0

Version 1.2.0 breaks this promise once. The default methodology and the extensions became packages of their own, so `import memo::*` no longer brings in the methodology. A model made with 1.0 or 1.1 needs `import memo_methodology::*` and its packages as dependencies. MEMO reports this and names the command that makes the change, `memo migrate-packages`. See the [1.2.0 release notes](../release-notes/1.2.0.md).

## The packages of 1.3.0

Version 1.3.0 divides the ontology into [packages](../architecture/packages.md). Almost every model from 1.2 works as it is: every SysML package gives the names it gave before. Three cases need a change, and `memo upgrade` makes it:

- **An editor or program that reads folders.** The definitions are no longer all in `node_modules/@memoarchitect/ontology/src`. The command adds the folders to a `syside.toml`. For another program, [Install with npm](../how-to/install/npm.md#2-point-the-modeling-environment-at-it) says which ones to add.
- **A project that uses the anatomy structures and lists only the clinical package.** The clinical package no longer installs them. The command adds the packages of the body systems it uses to the project.
- **A logical port that sets an AADL attribute**, such as `Latency` or `Data_Rate`. AADL describes software at run time, so it moved to the implementation layer, and `LogicalPort` no longer has its seven attributes. The command names AADL on that port: `port reading : LogicalPort, AADL::Feature { ... }`. The software ports, the physical ports and all other logical ports stay as they are.

**Use one side of 1.3 in a project.** An ontology from before 1.3 does not work with the clinical or the risk analysis package from 1.3 on, and the other way round. npm refuses such an installation, and MEMO reports one error that names both versions. `memo upgrade` moves the whole project to one release. The anatomy packages work with both, and a project that stays on 1.2 keeps working, also with a newer MEMO Tools. MEMO Architect always uses the ontology it comes with.

## What the promise covers

| Part | What does not change in 1.x |
| --- | --- |
| Ontology | The names of definitions, attributes, relationship ends, enumeration values and packages, and their meaning. The type of an attribute does not change, and an optional attribute does not become required |
| Clause library | The names of the standards and clauses |
| Rules | The id of a rule and what it checks |
| Document templates | The id of a template |
| Command line | The names of the commands and options of `memo` and `memo-architect` |
| Code | The names that `@memoarchitect/tools` and `@memoarchitect/architect/plugin` export |
| Project files | A project that opens in 1.0 opens in later 1.x releases |

## What can change in a 1.x release

- New definitions, optional attributes, enumeration values, clauses, templates and commands.
- New rules, at the severity of a warning or lower. A new rule can report something in a model that had no findings. A project can tailor it.
- A rule can be corrected when it reports something that is not a fault, or misses a fault that it says it checks. The release notes name each one.
- The text of rules, labels, descriptions and document templates.
- The pages of MEMO Architect, and how diagrams are drawn.
- The generated short ids of elements that state no id of their own. State `providedId` on an element that other records refer to.
- The supported versions of the SysML compilers.

A name that will be removed in 2.0 is first marked as deprecated in a 1.x release, with its replacement.

## What is deprecated

These names work in every 1.x release. They are removed or moved in 2.0, and `memo migrate-packages` will then make the change.

| Deprecated in 1.3 | Use now, or from 2.0 |
| --- | --- |
| `potentialHarm` and `severityIfFailed` on a step that is not a critical task | Give the step the type `CriticalTask` as well: `action a : ClinicalStep, CriticalTask` |
| `selectionRationale` on `OperativeScenario` | `HazardRelatedUseScenario`, which is an operative scenario |
| `securityObjective`, `abuseCase` and `defaultCategory` on `OperativeScenario` | `AttackPath`, which is an operative scenario |
| `verificationEnvironment` and `stimulusSummary` on `OperativeScenario` | `TestScenario` |
| `actorDescription`, `assumptionSummary` and `guaranteeSummary` on `OperativeScenario` | `Requirement` |
| The package `@memoarchitect/extension-risk-analysis`, with `memo_extension_risk_analysis` | `memo::*`, or `memo_assurance_safety_risk_extended::*` from `@memoarchitect/risk` |
| `AnatomySelector` and the anatomy presets | The [anatomy packages](../ontology/extensions/anatomy.md) |

In 2.0 some types move to the package of their discipline or domain. A file that imports `memo::*` does not notice. These are the clinical use case, workflow, scenario and step (to the clinical package), `Motivates` (to requirements), `ErrorAtElement` (to human factors), `ControlImplementedBy` (to risk), and `DerivesCyberRequirement` and `CrossesTrustBoundary` (to cybersecurity).

## What is still a draft

These parts are in 1.0 so that you can use them, but they are not covered by the promise. A 1.x release can change them, and its release notes say how to update a model.

| Part | Why |
| --- | --- |
| SPECTRA: `SpectraFlowAssertion`, `SpectraDataClassificationKind`, `ExchangeTerm`, `ExchangeField`, and the export and import in MEMO Architect | They follow SPECTRA 1.0 beta 1. OMG can change the format before the final version |
| Behavior trees: `BehaviorTree` and its nodes | New in 1.0 |
| The risk analysis records, `RiskAnalysis...` | New in 1.0 |
| `ControlledArtifact`, `DocumentDefinition` and `DhfDocumentBinding` | They overlap. One way to record a document will replace them |
| The `memo-query` block in documents and dashboards, and the `memo.dhf.yaml` file | A standard query language and one way to choose documents will replace them |

## Standards and regulations

The clause library records which edition of a standard or regulation it describes. When a new edition is published, a 1.x release can add its clauses. It does not remove the clauses that a model already refers to.

MEMO helps a team to organize its records. Using it does not make a product or a process compliant.
