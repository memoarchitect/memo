# Building blocks

## Elements

A definition specifies a reusable type. A usage applies that type to a model element, such as one component or one scenario step. The element index below lists the definitions supplied by MEMO.

| Source area | Elements | Reference |
| --- | --- | --- |
| Core | Shared base types, dimensions, terminology, and semantic metadata | [Core](areas/core.md#elements) |
| Operational | Actors, stakeholders, use context, use cases, activities, workflows, and scenarios | [Architecture](../ontology/operational.md) |
| Functional | Functions, actions, flows, behavior, modes, states, and constraints | [Architecture](../ontology/functional.md) |
| Logical | Logical components, interfaces, ports, connectors, exchanges, and decisions | [Architecture](../ontology/logical.md) |
| Implementation | Software, hardware, and user-interface definitions | [Architecture](../ontology/implementation.md) |
| Realization | Physical nodes, runtime environments, deployment units, and deployed flows | [Architecture](../ontology/realization.md) |
| Assurance | Requirements, risk, cybersecurity, human factors, verification, validation, and evidence | [Assurance](../ontology/assurance/index.md) |
| Artifacts | Artifact classifications and controlled records | [Artifacts](areas/artifacts.md#elements) |
| Viewpoints | Viewpoint contracts, selection definitions, and views | [Viewpoints](areas/viewpoints.md#elements) |
| Methodology | Scope, profiles, patterns, workflow, gates, usage rules, and project bindings | [Methodology](areas/methodology.md#elements) |

[Browse element declarations by layer and discipline.](../sysml-api/elements.md)

## Relationships

MEMO uses native SysML v2 relationships when they express the intended meaning.
It adds typed `connection def`s and `allocation def`s when the native form would lose meaning in a medical-device argument.
[Write a relationship](../modeling/relationships.md) explains the syntax.
Each layer page explains the relevant relationships in context.

| Purpose | Native SysML | MEMO relationships |
| --- | --- | --- |
| Operational context | `actor`, `subject` | `AppliesInContext`, `SituatedIn`, `InteractsInContext`, `Governs` |
| Use cases and workflow | `include use case`, `succession` | `Motivates`, `RequiresCapability`, `EnablesUseCase`, `RealizesUseCase` |
| Function and architecture | `allocate`, `perform`, `#refinement dependency`, `flow`, `bind` | `IndependentOf`, `BindsToInterface`, `ConnectionBinding` |
| Implementation and deployment | `dependency` | `BuildsInto`, `DeploysTo`, `HostedBy`, `ProvidesEnvironment`, `MemoryBinding`, `FlowTraversesBinding`, `DependsOnSoup` |
| Requirements and risk | `satisfy` | `DerivesFrom`, `Causes`, `LeadsToHarm`, `IdentifiesHazard`, `Mitigates`, `ControlImplementedBy` |
| Cybersecurity and safety | | `ThreatenedBy`, `Exploits`, `CrossesTrustBoundary`, `ImpactsSafety`, `DerivesCyberRequirement` |
| Verification and evidence | `subject`, `perform` | `Validates`, `ProducesEvidence`, `PerformsStep`, `TestedByUsability`, `EvaluatesTask` |

[Browse relationship declarations by layer and discipline.](../sysml-api/relationships.md)

## Enumerations

Enumerations are SysML `enum def` declarations that define controlled values.

| Used by | Examples |
| --- | --- |
| Core identity and classification | `ElementStatusKind`, `LifecycleStateKind`, `RealizationStageKind`, `CrossCuttingConcernKind` |
| Operational | `UseCaseKind`, `ResourceKind`, `ScenarioKind`, `DemandLevelKind` |
| Functional and logical | `ActionKind`, `FunctionalFlowKind`, `TimingConstraintKind`, `InterfaceKind`, `DirectionKind`, `ComponentRoleKind` |
| Implementation and realization | `ModuleKind`, `RuntimeKind`, `SafetyClassKind`, `UIElementFormKind`, `DeploymentKind`, `ProcessingNodeKind` |
| Assurance | `RequirementTypeKind`, `SeverityKind`, `ProbabilityKind`, `RiskControlKind`, `ThreatCategoryKind`, `MemoVerificationMethodKind` |
| Viewpoints and methodology | `PresentationKind`, `ViewOutputKind`, `DiagramViewKind`, `WorkflowStageKind`, `RuleStrengthKind` |

[Browse enumeration declarations by layer and discipline.](../sysml-api/enumerations.md)
