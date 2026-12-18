# Standard SysML v2 diagram samples

An openable MEMO Architect project whose only purpose is to render **one small,
self-contained diagram per standard SysML v2 view kind**. Together the views do
not describe a product or reference architecture — each exists only to exercise
one renderer.

Open it read-only in the Architect UI:

```sh
memo-architect --example standard-sysml-diagrams
```

Each view is a `MemoDiagramView` declared in
`model/catalog/viewpoints/shared/views/diagram_samples.sysml` (the samples trace to
different viewpoints, so they are filed under `shared`), exposing its own dummy
elements, which live in `model/catalog/samples/`. The Architect explorer groups each authored view by the layer
of its model content.

`model/catalog/sysml_v2_activity_example.sysml` is the SysML v2 activity-diagram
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
| `use_case_view.sysml` | `ucd` | general | Use case — relationship-driven actors, include/extend links, and model-owned `usecase:level` / `edge` presentation hints. |
| `state_transition_view.sysml` | `stm` | statetransition | State machine — pump operating modes and their triggered transitions. |
| `sequence_view.sysml` | `seq` | sequence | Sequence — a functional flow's ordered steps, each allocated to its performing lifeline. |
| `grid_view.sysml` | `fmea` | grid | FMEA worksheet — three FailureMode rows, one table section with columns auto-derived from their attributes. |

SysML v2 standardizes the model semantics; a diagram is a presentation of those
semantics. The Architect renderer selects the template from each view's
`viewKind`, so the same model can be re-presented in any compatible kind.

Six of the eight standard view kinds are covered above (general, interconnection,
actionflow, statetransition, sequence, grid). `browser` and `geometry` still have
no sample here — both are reached by an explicit `viewKind` declaration with no
legacy `diagramType` to demonstrate one against (a document-backed view resolves to
`browser` by default; `geometry` has no legacy mapping at all — see
memo-tools view-kinds.ts), so each needs its own small worked example rather than
following this table's `diagramType` pattern directly.

## Read in Architect

Open **Books → SysML Diagram Gallery**. Use **Tiles** to find a viewpoint and **Book** to read its sections.
