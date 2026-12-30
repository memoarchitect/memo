# Viewpoints

**Source:** `src/foundation/diagrams/`, and `viewpoints/` in each layer and discipline  
**Namespace:** `memo::viewpoints`

[Source layout](../index.md#source-layout)

A viewpoint specifies the stakeholders, concerns, selected content and presentation conventions for a kind of view. A view applies those conventions to a particular project model. For example, a function-allocation view selects project functions, components and their allocations so that a reviewer can examine how responsibilities are assigned.

The viewpoint is reusable across projects. The view refers to the actual elements in one project. Those elements retain their identities and ownership, so changing a component does not require separately editing a copy in each diagram.

Choose the content according to the review. A component diagram alone cannot show whether all required functions have allocations; that review also needs the functions and allocation relationships. A verification-coverage review needs the targets and assessment links relevant to the scope being checked.

![Viewpoints: every element, viewpoint and view definition it declares, by subfolder.](../../assets/ontology/area-viewpoints.svg){ .memo-presentation-graphic }

## Namespace structure

```text
viewpoints/
├── definitions/
├── catalog/
├── context/
├── operational/
├── functional/
├── logical/
├── software/
├── physical/
├── requirements/
├── risk/
├── cybersecurity/
├── usability/
├── verification/
└── clinical/
```

## Elements

| Element family | Purpose |
| --- | --- |
| `MemoViewpoint` | State concern, audience, scope, selection, and presentation contract |
| `ViewSelectionQuery`, `ViewInclusionRule` | Select elements and relationships from an existing model |
| `MemoView` | Common model-specific view definition |
| `MemoDiagramView` | Describe diagram-oriented presentation |
| `MemoDocumentBackedView`, `MemoDocumentView` | Describe controlled document-oriented presentation |
| Catalog and concern-specific viewpoints | Provide reusable contracts for context, architecture, assurance, and evidence concerns |

## Choosing a diagram definition

Declare the view with the type that answers the review question. Its definition supplies the
`MemoDiagramKind` family and the presentation. The family determines which relationships
Tools accepts. A project can specialize a definition and inherit its rules.

| Family | Definition | What to show |
| --- | --- | --- |
| Context | `MemoContextView` | A single system of interest and the participants that interact with it |
| Activity | `MemoActionFlowView`, `MemoOperationalFlowView`, `MemoFunctionalFlowView` | Actions or functions in execution order |
| Tree | `MemoBlockDefinitionView`, `MemoFunctionalTreeView`, `MemoPackageView` | A hierarchy of parts, functions or packages |
| Behavior tree | `MemoBehaviorTreeView` | One behavior tree, its nodes in tick order, and the subtrees and functions it invokes |
| Internal block | `MemoInternalBlockView`, `MemoParametricView` | Internal parts, ports, connections or bindings |
| Internal block | `MemoNestedSystemView` | One system or part, opened level by level |
| General | `MemoGeneralView` | A free-form graph of selected elements and relationships |
| Sequence | `MemoSequenceView` | Ordered interactions between lifelines |
| State machine | `MemoStateTransitionView` | States and their transitions |

A grid, browser or document has its own presentation. For example, use
`MemoAllocationView` for an allocation table and `MemoBrowserView` for a list of functions.
A functional tree follows decomposition. A functional flow follows the steps that execute.

### A context view

The [diagram samples](../../examples/sysml-diagram-samples.md) declare a connection
from each participant to the subject. This excerpt shows one participant and its interaction.

[![The clinician programs therapy on the infusion system. The view shows only the external interaction.](../../assets/modeling/context-view.svg){ .memo-presentation-graphic }](../../assets/modeling/context-view.svg)

```sysml
connection clinicianToInfusionSystem : InteractsInContext connect clinician to infusionSystem {
    attribute :>> contextSide = ContextSideKind::'actor';
    attribute :>> interactionLabel = "Programs therapy";
}

view systemContextDiagram : MemoContextView {
    expose infusionSystem;
    expose clinician;
    ref :>> subjectElement = infusionSystem;
    ref :>> viewpointDefinition = contextViewpoint;
    part :>> selectionQuery {
        attribute :>> includeRelationshipKinds = ("InteractsInContext");
    }
}
```

The view includes the subject and the participant. Only `InteractsInContext` and its
specializations describe boundary interactions. Use an internal block view to inspect
the ports and connections inside the system.

### The part a block diagram belongs to

An internal block diagram and a block definition diagram each belong to one part.
`MemoInternalBlockView` and `MemoBlockDefinitionView` declare it as
`ref part subjectElement : MemoPart[1]`, so the link is part of the model,
whichever tool or editor the diagram is written in.

- For a block definition diagram, it is the root of the tree. The tree can go down any number of levels.
- For an internal block diagram, it is the part whose inside the diagram details. An inner part can be opened to show its own inside.

The other parts in the diagram come from what the view exposes, so you do not link them one by one. A block definition diagram with two
separate wholes needs the part that holds both as its root. If no part holds both, use one diagram for
each, or a `MemoGeneralView`.

To link a diagram, bind `subjectElement` to a part usage. Other parts can be drawn beside it:

```sysml
view chargingStationIBD : MemoInternalBlockView {
    expose chargingStation::**;
    expose vehicle::**;
    ref :>> subjectElement = chargingStation;
    ref :>> viewpointDefinition = logicalArchitectureViewpoint;
}
```

Name a nested part with a feature chain:

```sysml
ref :>> subjectElement = chargingStation.powerModule;
```

A diagram that exposes one part and nothing beside it needs no `subjectElement`.
Write a diagram of a part definition this way, because a reference names a usage and not a definition:

```sysml
view gearboxInside : MemoInternalBlockView {
    expose DrillGearbox::**;
    ref :>> viewpointDefinition = logicalArchitectureViewpoint;
}
```

A package is not a link: `expose plant::*;` alone does not say which part the diagram is about.

`memo validate` checks the link, and its findings are warnings:

| Rule | Reports |
| --- | --- |
| `CR-ONT-147` | an internal block diagram linked to no single part |
| `CR-ONT-148` | a block definition diagram linked to no single part |
| `CR-ONT-150` | a nested system view linked to no single part |

One part can have many diagrams, and a diagram can show content that a bigger diagram also shows.

A methodology can change the severity of these rules or disable them.

### A nested system view

A nested system view opens one system or part level by level. Each level shows the parts
inside, their ports and connections, and the way down into each part. The levels follow
containment and `RealizedBy`, so a system leads to the hardware and software that realize it.

Write the part and the viewpoint. The view needs nothing else:

```sysml
view kilnNested : MemoNestedSystemView {
    ref :>> subjectElement = kiln;
    ref :>> viewpointDefinition = logicalArchitectureViewpoint;
}
```

To show one structure alone, add `nestedStructure`. Hardware and software realize a logical
part and are not inside it, so the view opens on what realizes the part it names:

```sysml
attribute :>> nestedStructure = NestedStructureKind::hardware;
```

| Value | Shows |
| --- | --- |
| not stated | every structure |
| `logical` | logical components |
| `hardware` | physical elements |
| `software` | software elements |

To start at a part definition, expose that definition and leave `subjectElement` out:

```sysml
view driveNested : MemoNestedSystemView {
    expose DrillDrive::**;
    ref :>> viewpointDefinition = logicalArchitectureViewpoint;
}
```

The drawing is worked out from the model each time, so a part added to the system appears
without a change to the view, and there is no layout to save. Use `MemoInternalBlockView`
for one level that you arrange by hand.

### A view inside a bigger view

Write a small view once and put it in a bigger one. The bigger view then shows what the small
view shows, together with what it exposes itself:

```sysml
view firingControlIBD : MemoInternalBlockView {
    expose kiln::firingControl::**;
    ref :>> subjectElement = kiln.firingControl;
    ref :>> viewpointDefinition = logicalArchitectureViewpoint;
}

view kilnIBD : MemoInternalBlockView {
    expose kiln;
    ref :>> subjectElement = kiln;
    ref :>> viewpointDefinition = logicalArchitectureViewpoint;
    ref view controlDetail :> firingControlIBD;
}
```

There are two forms:

| Form | Use |
| --- | --- |
| `ref view controlDetail :> firingControlIBD;` | reuse a view that is written elsewhere |
| `view chamberDetail : MemoInternalBlockView { … }` in the body of the bigger view | write the small view where it is used |

- Each view names its own part. The small view is also a view of its own in the view list. One
  written inside another has the outer name in its id, such as `kilnIBD.chamberDetail`.
- A small view can hold smaller views. A view that leads back to itself is read once.
- When the bigger view selects relationships, the selection of the small view is added to it.
- Only the content is shared. Each view keeps its own layout.
- A nested system view shows its part alone, so a view inside one adds nothing.

### Migrating an existing diagram

Replace the base `MemoDiagramView` declaration with the appropriate definition above.
Remove the old string `diagramType` assignment and redundant presentation overrides.
Keep the view identity and viewpoint binding. Check the exposed elements and the
selection query against the chosen definition, then run `memo validate` in the project.

## Relationships

A viewpoint's `framedConcerns` references concern definitions.
Its `memoStakeholders` references stakeholder definitions.
Neither field stores enum values.
A view selects existing model content with the native `expose` member, not a
typed relationship — see [Naming and native constructs](../naming-and-native-constructs.md).
Selection does not change ownership of the selected element.

## Enumerations

Viewpoint definitions use controlled values for audience, concern,
presentation, output, diagram kind, document kind, and workflow stage. Examples
include `ConcernKind`, `PresentationKind`, `ViewOutputKind`,
`DiagramViewKind`, `MemoDiagramKind`, and `DocumentViewKind`.

| Concern area | View definitions |
| --- | --- |
| Context | system context |
| Operational | use cases and participants |
| Functional | function structure and allocation |
| Logical | components, interfaces, and allocations |
| Software | software structure |
| Physical | composition and network deployment |
| Requirements | traceability |
| Risk | hazard, risk, control, and evidence chain |
| Cybersecurity | threats and assessment |
| Usability | tasks, use errors, and evaluation evidence |
| Verification | verification coverage |
| Clinical | clinical evidence selected from base or extension content |

## SysML source

[Browse the generated viewpoints API](../../sysml-api/index.md#viewpoints).
