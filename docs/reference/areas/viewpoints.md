# Viewpoints

**Source:** `src/viewpoints/`  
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
`DiagramViewKind`, and `DocumentViewKind`.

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
