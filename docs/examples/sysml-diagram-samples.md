# Standard SysML diagram samples

The [standard SysML diagram sample project](https://github.com/memoarchitect/memo/tree/main/examples/sysml-diagram-samples)
ships with the ontology package. Its views are in
`model/systems/sysml_diagram_samples/viewpoints/shared/views/diagram_samples.sysml`. Each view selects
elements from the sample files in `model/systems/sysml_diagram_samples/viewpoints/samples/`.

Use the [diagram definitions](../reference/areas/viewpoints.md#choosing-a-diagram-definition)
to choose a family. The table lists the short codes Architect uses for navigation and
the SysML presentation for each sample.

!!! info "Rendering these views"

    This page covers what the sample model *declares*. Opening the views in a
    graphical workbench is [MEMO Architect](https://github.com/memoarchitect/memo-architect)'s
    job, and is documented there.

| View | Diagram type | View kind | Demonstrates |
| --- | --- | --- | --- |
| `tree_view.sysml` | `bdd` | general | Block Definition Diagram — a decomposition hierarchy. |
| `interconnection_view.sysml` | `ibd` | interconnection | Internal Block Diagram — nested parts, boundary ports, typed connectors. |
| `action_flow_view.sysml` | `afd` | actionflow | Activity / action flow — actions, item flows, successions. |
| `functional_flow_view.sysml` | `ffd` | actionflow | Functional flow — swimlanes per realising component, typed data/energy flows. |
| `context_view.sysml` | `context` | general | System context — the system as one block among the external actors, systems, and use context it interacts with. |
| `requirements_view.sysml` | `req` | general | Requirements — stakeholder needs deriving into system requirements. |
| `state_transition_view.sysml` | `stm` | statetransition | State machine — pump operating modes and their triggered transitions. |
| `structure_view.sysml` | `bdd`, `ftd`, `general` | general | Block definitions with ports, a specialization and a part used three times (`kettleDefinitions`), functions three levels deep (`functionTree`), and definitions, a usage and functions with their allocations on one drawing (`kettleOverview`). |
| `tree_view.sysml` | `bdd`, `tree` | general | The decomposition again as nested boxes (`blockContainment`), as a table (`blockTable`) and on a plain tree view (`partsTree`). |
| `package_view.sysml` | `pkg` | general | Three packages and what each owns (`layerPackageTree`). |
| `connector_view.sysml` | `ibd` | interconnection | One charging station drawn once for each display setting: every port and line (`chargingStationIBD`), no nested ports or names (`chargingStationPorts`), lines gathered with a count (`chargingStationSummary`), only parts, coloured by a legend (`chargingStationParts`), lines coloured by a legend (`chargingStationConnectorLegend`), and bindings skipped (`chargingStationDirect`). |
| `containment_view.sysml` | `containment`, `ibd` | interconnection | Components grouped by where they are mounted (`greenhouseContainers`), and a drawing arranged by hand whose positions, port walls, line bends and note are kept in the view (`greenhouseArranged`). |
| `nested_system_view.sysml` | `nested` | interconnection | A system opened level by level, with the hardware and software that realize it (`kilnNested`), and the same system with its hardware alone (`kilnNestedHardware`). `kilnIBD` is an `ibd` built from two smaller views: it reuses `firingControlIBD` and declares `chamberDetail`. |
| `parametric_view.sysml` | `par` | interconnection | Two times of a part bound to a constraint (`leakGuardBudget`). |
| `activity_lanes_view.sysml` | `act`, `afd` | actionflow | Lanes by performer, a step two people share, an unassigned step, a loop, and items on the lines (`packParcelFlow`), and the same flow as a table (`packParcelTable`). |
| `state_labels_view.sysml` | `stm` | statetransition | Triggers, guards, effects, a transition to the same state, nested states, and a transition with only a name (`doorStateMachine`). |
| `sequence_fragments_view.sysml` | `seq` | sequence | Two chains with optional, break and parallel fragments (`ticketSequence`). |
| `use_case_levels_view.sysml` | `ucd` | general | The top level only, and every level with each line style (`libraryUseCases` and its `Orthogonal`, `Curved` and `Arc` views). |
| `context_sides_view.sysml` | `context` | general | People, external systems, surroundings and an imposed condition on the four sides of the boundary (`weatherStationContext`), and a context view kind the project defines itself (`weatherStationPeople`). |
| `risk_view.sysml` | `risk` | general | From cause to harm, with the controls that break the chain (`hotPlateRisk`). |
| `threat_model_view.sysml` | `threat-model` | general | An asset, its entry point, the threat, the attacker, the weakness and the mitigation (`updateThreatModel`). |
| `trace_view.sysml` | `grid`, `trace`, `alloc` | grid | A plain grid (`requirementGrid`), a requirements trace (`fanRequirementsTrace`), an allocation table (`fanAllocation`), a traceability matrix (`fanVerificationMatrix`) and a dependency matrix (`fanDependencyMatrix`). |
| `screen_view.sysml` | `geometry` | geometry | A captured screen with its regions drawn over it, one of which opens another screen (`timerScreenLayout`). |
| `behavior_tree_view.sysml` | `btree` | general | A behavior tree with fallback, retry decorator, sequence, blackboard bindings, invoked functions and a subtree (`returnToDockBT`, `callForHelpBT`). |

## Read an IBD as a connected structure

An internal block diagram has an unambiguous direction of flow: an upstream port
produces an item and a downstream port consumes it. The connectors should point
from producer to consumer; a renderer must not reverse them to fit a preferred
layout.

## What these samples are not

They are not a device reference model and they do not teach the MEMO ontology.
For an example containing device behavior, risk analyses and verification records, use the [GPCA pump walkthrough](gpca-walkthrough.md). Its `model/samples/` folder also contains sample views.

<a id="where-this-sits-in-memo"></a>

## Model coverage

| Part of the ontology | Definitions it uses | Reference |
| --- | --- | --- |
| Operational | `OperationalEntity`, `OperationalUseCase`, `OperativeAction`, `OperativeScenario`, `UseContext`, `User` | [Operational](../ontology/operational.md) |
| Functional | `FunctionalFlow`, `SystemFunction` | [Functional](../ontology/functional.md) |
| Logical | `ComponentContainer`, `ComponentExchange`, `DataPort`, `InterfaceItem`, `LogicalComponent`, `LogicalPort`, `StateMachine`, `System` | [Logical](../ontology/logical.md) |
| Implementation | `HardwareAssembly` | [Implementation](../ontology/implementation.md) |
| Requirements | `Need`, `Requirement` | [Requirements](../ontology/requirements.md) |
| Safety and risk | `FailureMode`, `Harm`, `HazardCause`, `Hazard`, `HazardousSituation`, `RiskControlMeasure` | [Safety and risk](../ontology/safety-risk.md) |
| Cybersecurity | `AttackSurface`, `CyberMitigation`, `CybersecurityAsset`, `Threat`, `ThreatActor`, `Vulnerability` | [Cybersecurity](../ontology/cybersecurity.md) |
| Verification and validation | `VerificationCase` | [Verification and validation](../ontology/verification-validation.md) |
| Human factors | `ScreenCapture`, `UIElement` | [Human factors](../ontology/human-factors.md) |
| Core | `MemoItem`, `MemoPort`, `MemoState` | [Core](../reference/areas/core.md) |
| Views and methodology | `ColorStyle`, `MemoActionFlowView`, `MemoActivityView`, `MemoAllocationView`, `MemoBlockDefinitionView`, `MemoBrowserView`, `MemoContainmentView`, `MemoContextView`, `MemoDependencyMatrixView`, `MemoFmeaView`, `MemoFunctionalFlowView`, `MemoFunctionalTreeView`, `MemoGeneralView`, `MemoGridView`, `MemoInternalBlockView`, `MemoLayoutNode`, `MemoLegend`, `MemoOperationalFlowView`, `MemoPackageView`, `MemoParametricView`, `MemoRequirementsTraceView`, `MemoRequirementsView`, `MemoRiskView`, `MemoScreenLayoutView`, `MemoSequenceView`, `MemoStateTransitionView`, `MemoStyle`, `MemoThreatModelView`, `MemoTraceabilityMatrixView`, `MemoTreeView`, `MemoUseCaseView`, `ModelMethodBinding` | [Views and methodology](../reference/areas/viewpoints.md) |

**MEMO relationships it uses:** `AppliesInContext`, `AttributedToThreatActor`, `CapturesScreen`, `Causes`, `DerivesFrom`, `Exploits`, `ExposesAsset`, `GroupedIn`, `InteractsInContext`, `LeadsToHarm`, `LogicalConnector`, `MemoRelationship`, `Mitigates`, `NavigatesTo`, `ThreatenedBy`, `TracesRisk`. See [Relationships](../reference/building-blocks.md#relationships) for what each one claims and which ends are legal.

**Native SysML relationships it uses:** `actor`, `subject`, `allocate`, `satisfy`, `dependency`, `flow`, `bind`, succession (`first … then`), `include`, `transition`, `expose`.

**Architecture layers it does not populate:** realization.
