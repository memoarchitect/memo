# GPCA — Views

A **view** in ISO/IEC/IEEE 42010 expresses the architecture from the
perspective of one viewpoint, addressing that viewpoint's concerns. GPCA has
26 views: 17 diagram views governed by a viewpoint, and 9 document views that
assemble regulatory deliverables.

## Diagram views

Each row names the viewpoint it conforms to and the SysML v2 view kind it
renders as.

| View | Viewpoint | View kind |
|---|---|---|
| GPCA System Context View | Context | `general` |
| GPCA Use Case View | Operational | `general` |
| GPCA Scenario Sequence View | Operational | `sequence` |
| GPCA Function Allocation View | Functional | `grid` |
| GPCA Function Browser | Functional | `browser` |
| GPCA Logical Architecture View | Logical architecture | `general` |
| GPCA System Decomposition View | Logical architecture | `general` |
| GPCA Device Interconnect View | Logical architecture | `interconnection` |
| GPCA Top-Level Mode State View | Logical architecture | `statetransition` |
| GPCA Infusion Delivery Action Flow | Logical architecture | `actionflow` |
| GPCA Software Architecture View | Software | `interconnection` |
| GPCA Physical Architecture and BOM View | Physical | `grid` |
| GPCA Requirements Traceability View | Requirements | `grid` |
| GPCA Risk Mitigation Chain View | Risk | `general` |
| GPCA FMEA and Fault Tree View | Risk | `grid` |
| GPCA Cybersecurity View | Cybersecurity | `general` |
| GPCA V&V Coverage View | Verification | `grid` |

### Distribution by view kind

| View kind | Count |
|---|---|
| `general` | 6 |
| `grid` | 5 |
| `interconnection` | 2 |
| `statetransition` | 1 |
| `sequence` | 1 |
| `browser` | 1 |
| `actionflow` | 1 |

The `general` views present selected elements and relationships. The `grid` views present matrix results. The behavioral views describe action sequences and state transitions.

## Document views

Nine views produce documents rather than diagrams. They carry no `viewKind` —
their output is a structured document assembled from the model.

| Document view | Deliverable |
|---|---|
| Architecture Description | Architecture Description, DHF |
| Software Design Description | SDD, QMSR |
| Risk Management File | RMF, QMSR |
| Hazard Analysis Report | Hazard Analysis Report, RMF |
| Cybersecurity Threat Model | Threat Model, QMSR |
| Cybersecurity Assessment | Cybersecurity Risk Assessment, RMF, QMSR |
| Usability Engineering File | Usability Engineering File, DHF |
| Verification and Validation | VV, DHF, QMSR |
| Design History File Index | DHF |

## Anatomy of a view

The following declaration is included directly from the mode-state view source:

```sysml
package memo_examples_gpca_pump_viewpoints_logical_views_logical_mode_state_view {
    private import memo::*;
    private import ScalarValues::*;


    view gpcaModeStateView : MemoDiagramView {
        expose memo_examples_gpca_pump_viewpoints_logical_views_logical_mode_state_view::*;
        attribute depth = 2;
        @MemoIdentity { :>> providedId = "VIEW-BHV-001"; :>> label = "GPCA_ModeStateView"; :>> shortDescription = "The CriSys Fig 4.1 mode hierarchy (OFF, ON, IDLE, THERAPY, PAUSED, ACTIVE, BASAL, SQUARE_BOLUS, PATIENT_BOLUS) and all guarded transitions."; }
        doc /* Hierarchical state diagram per CriSys §4.1 Fig 4.1: OFF and ON at top level, IDLE and THERAPY under ON, PAUSED (KVO delivery) and ACTIVE under THERAPY, and BASAL / SQUARE_BOLUS (auto-scheduled) / PATIENT_BOLUS under ACTIVE — with the REQ 4-47 transitions, Inhibited_* macro guards, and same-step-critical markings. */
        attribute :>> outputKind = (ViewOutputKind::diagram);
        attribute :>> presentationKind = (PresentationKind::stateDiagram);
        attribute :>> viewKind = DiagramViewKind::statetransition;
        attribute :>> diagramType = "stm";
        attribute :>> dataSourceDescription = "GPCA behavior machine, mode states, and transitions";
        attribute :>> autoPopulate = true;
        attribute :>> queryDescription = "Include the mode machine, the Fig 4.1 mode tree (Composes edges), transitions, and safety properties.";
        part :>> selectionQuery {
            @MemoIdentity { :>> providedId = "QRY-BHV-101"; :>> label = "GPCA_ModeStateQuery"; }
            attribute :>> includeElementKinds = ("StateMachine", "MemoState", "BehaviorProperty", "TimingConstraint");
            attribute :>> includeLayers = ("behavior");
            attribute :>> selectionExpression = "product == 'GPCA'";
            attribute :>> rationaleText = "Auto-populate the mode state view from the behavior layer.";
        }
        ref :>> viewpointDefinition = logicalArchitectureViewpoint;
    }
}
```

The declaration records the viewpoint, selection and document use:

1. `viewpointDefinition` names the viewpoint it conforms to.
2. `selectionQuery` records the selection criteria, and native `expose` identifies the exposed content.
3. The output, presentation and diagram-kind fields identify the intended representation.

## Depth is a view decision

The mode-state view exposes four levels of nesting (OFF/ON → IDLE/THERAPY →
PAUSED/ACTIVE → BASAL/SQUARE_BOLUS/PATIENT_BOLUS). `depth = 2` sets the view's default depth.
The reviewer chooses how much to unfold in the renderer.
That choice does not change the model.

Both moves are properties of the view declaration — folding a composite state in
place, and drilling into one so it becomes its own diagram. Neither alters the
model; both change only what is on screen. The same two moves work on the
action-flow view for composite actions.

Continue to [Correspondences](correspondences.md).
