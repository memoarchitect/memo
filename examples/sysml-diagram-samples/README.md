# Standard SysML v2 diagram samples

An openable MEMO Architect project whose only purpose is to show **every kind of
diagram MEMO defines, and what each kind can draw**, on small self-contained
samples. Together the views do not describe a product or reference architecture:
each exists only to exercise one kind of drawing. The samples model only what a
drawing needs, so the model rules report gaps in them, such as a risk control
with no verification. `memo validate` therefore ends with errors here. They are
expected.

Open it read-only in the Architect UI:

```sh
memo --example standard-sysml-diagrams
```

Each view uses a specialized diagram definition declared in
`model/systems/sysml_diagram_samples/viewpoints/shared/views/diagram_samples.sysml` (the samples trace to
different viewpoints, so they are filed under `shared`), exposing its own dummy
elements, which live in `model/systems/sysml_diagram_samples/viewpoints/samples/`. The Architect explorer groups each authored view by the layer
of its model content.

`model/systems/sysml_diagram_samples/arch/logical/sysml_v2_activity_example.sysml` is the SysML v2 activity-diagram
acceptance fixture, and is the single copy — it sits with the rest of the
model's SysML rather than in a parallel `reference/` tree. The bundled parser
accepts its decision, merge, accept/send, termination and guard syntax, and
`standard_activity_view.sysml` is the view that draws it.

| View | Diagram type | View kind | Renders |
| --- | --- | --- | --- |
| `drill_down_view.sysml` | `ibd`, `afd` | interconnection, actionflow | Ways into a lower level from a usage typed by a definition: a part and an action with an authored child view (`gearboxInside`, `calibrateDetail`), a part with parts two levels deep and no view (`motor`), a part with only ports (`controller`), and an action with child steps and no view. |
| `tree_view.sysml` | `bdd` | general | Block Definition Diagram — a decomposition hierarchy. |
| `interconnection_view.sysml` | `ibd` | interconnection | Internal Block Diagram — nested parts, boundary ports, typed connectors. |
| `action_flow_view.sysml` | `afd` | actionflow | Activity / action flow — actions, item flows, successions. |
| `standard_activity_view.sysml` | `afd` | actionflow | Standard SysML v2 activity — decision, merge, fork, join, accept, send, terminate, guarded successions. |
| `functional_flow_view.sysml` | `ffd` | actionflow | Functional flow — swimlanes per realising component, typed data/energy flows. |
| `operational_behaviour_view.sysml` | `ofd` | actionflow | Operational flow — clinical-role swimlanes, concurrent preparation, and a composite therapy step. |
| `context_view.sysml` | `context` | general | Operational system context — a black-box system of interest inside an explicit boundary, with actors, peer systems, environment, and typed interactions outside it. |
| `requirements_view.sysml` | `req` | general | Requirements — stakeholder needs deriving into system requirements. |
| `use_case_view.sysml` | `ucd` | general | Use case — relationship-driven actors, included and specialized cases, and model-owned `usecase:level` / `edge` presentation hints. |
| `state_transition_view.sysml` | `stm` | statetransition | State machine — pump operating modes and their triggered transitions. |
| `sequence_view.sysml` | `seq` | sequence | Sequence — a functional flow's ordered steps, each allocated to its performing lifeline. |
| `grid_view.sysml` | `fmea` | grid | FMEA worksheet — three FailureMode rows, one table section with columns auto-derived from their attributes. |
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

The diagram type column gives the short code used for navigation. In SysML,
declare a typed view such as `MemoBlockDefinitionView` or `MemoContextView`.
Both use the general presentation, but only the context view selects a subject
and its `InteractsInContext` relationships. The catalog also includes browser
views for inspecting the selected elements.

Three enumerations describe a diagram, and they answer different questions.
`MemoDiagramKind` is the family it is drawn as, `DiagramViewKind` is the SysML
view it presents, and `PresentationKind` is how it appears in a document. The
samples cover every literal of the first two. A context diagram is its own
family but a `general` SysML view; grid, browser and geometry are SysML views
with no family of their own.

## Read in Architect

Open **Books → SysML Diagram Gallery**. Use **Tiles** to find a viewpoint and **Book** to read its sections.
