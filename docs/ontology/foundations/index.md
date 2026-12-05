# Foundations

The foundations define the shared types, relationships and notation used in
architecture and assurance. Core types provide common properties such as identity
and status. The other areas define engineering artifacts, model views, methodology
and selectable model rules.

| Area | What it holds |
| --- | --- |
| [Core](../../reference/areas/core.md) | the definitions shared by the rest of the ontology: the base types every element specializes, and the relationships used across layers and disciplines |
| [Artifacts](../../reference/areas/artifacts.md) | what kind of output a model-backed artifact is, and the controlled records and their lifecycle |
| [Viewpoints](../../reference/areas/viewpoints.md) | how model content is selected and presented for a stated concern, and the views that apply it |
| [Methodology](../../reference/areas/methodology.md) | how a project selects and governs its use of the ontology |
| [Rules](../../reference/areas/rules.md) | selectable constraints that a methodology chooses to apply to a model |

## How MEMO builds on SysML

MEMO does not add new kinds of element to SysML v2. A MEMO model uses SysML's own `part`,
`action`, `port`, `item`, `requirement`, `state` and the rest, written the way the SysML
specification writes them. What MEMO adds is a **library of definitions**, the types those
elements are defined by.

MEMO supplies shared **base definitions** for the principal SysML kinds it uses.
These bases hold shared attributes such as `status`. Specializing a base preserves the SysML kind: a `HardwareAssembly` is still a `part def`.

| SysML kind | MEMO base | Definitions you use, for example | Use the base directly? |
| --- | --- | --- | --- |
| `part def` | `MemoPart` (abstract) | `System`, `LogicalComponent`, `HardwareAssembly`, `SoftwareComponent` | no |
| `action def` | `MemoAction` | `OperativeAction`, `SystemFunction`, `ComponentFunction` | no |
| `port def` | `MemoPort` | `LogicalPort`, `PhysicalPort`, `DataPort` | no |
| `interface def` | `MemoInterface` (abstract) | `PhysicalInterface` | no |
| `item def` | `MemoItem` (abstract) | `InterfaceItem`, `Hazard`, `DataItem` | no |
| `use case def` | `MemoUseCase` (abstract) | `ClinicalUseCase`, `OperationalUseCase` | no |
| `requirement def` | `MemoRequirementElement` (abstract) | `Need`, `Requirement` | no |
| `verification def` | `MemoVerificationCase` | `VerificationCase` | no |
| `state def` | `MemoState` | `StateMachine`, for the machine | **yes**, for the states inside a machine: `state standby : MemoState` with its `stateKind` set |
| `part def` | `MemoEvidence` | `TestRun`, `ScreenCapture`, security assessment records | **yes**, for general evidence; prefer a specific subtype when it fits |

The direct-use column is modeling guidance. It does not claim that every
discouraged base usage is rejected by the compiler or by a MEMO rule.

Use the following conventions:

- **Define an element by the most specific definition that fits.** Rules read both. A rule on a base applies to every element of that kind.
For example, a `MemoPort` rule checks port direction.
Rules on specific definitions carry the layer's meaning.
CR-ONT-079 applies to `part x : HardwareAssembly`, not a part typed by `MemoPart`. A base alone says only
  which SysML kind an element is. Mode states can use `MemoState` directly. General evidence can use `MemoEvidence`,
  while test executions and other specialized records use its concrete subtypes.
- **Example boxes identify their MEMO type.** A box labeled `«HardwareAssembly»`
  above `oximeter` shows that the example uses `HardwareAssembly`. This is the
  documentation's visual key. In SysML text, write `part oximeter : HardwareAssembly;`.
  Definition diagrams show the native kind, such as `«part def»`, above the
  definition name.
- **You will see a base used directly in small samples.** Some diagram samples type a payload as
  `item payload : MemoItem` to keep a picture short. That is a placeholder, not a pattern: in a
  real model the payload is defined by an `InterfaceItem` or by a definition that specializes
  `DataItem`.

## How to read the figures

In the element maps at the top of each layer page, amber cards identify abstract types and white cards identify concrete types. Hollow-triangle arrows point from a child to its direct parent. A dashed card refers to a parent defined in another group. Parents outside the page are named on the cards.

Example diagrams identify MEMO types and element names. Definition diagrams show the type hierarchy.

| You see | It means |
| --- | --- |
| «User», «OperativeAction», or another MEMO type over an element name | the MEMO definition used by that example element |
| «part def», «action def», … over a definition name | the SysML kind of the definition named below it ([why](#how-memo-builds-on-sysml)) |
| <span class="memo-swatch" style="background:#e8f1fc;border-color:#2f6fc4"></span> blue box | an **architecture** element: part of the device or its use model (`memo::architecture`) |
| <span class="memo-swatch" style="background:#fdebea;border-color:#c7433f"></span> red box | an **assurance** element: a requirement, analysis, assessment or evidence record (`memo::assurance`) |
| <span class="memo-swatch" style="background:#e7f5ea;border-color:#2f8a4a"></span> green box | a **methodology** element: how the work is planned and run (`memo::methodology`) |
| <span class="memo-swatch" style="background:#f1f3f5;border-color:#7a8794"></span> grey box | a **core** element shared by everything (`memo::core`) |
| solid line, **bold** label | one of MEMO's own relationships, such as `Motivates` |
| dashed line, *italic* label | a native SysML v2 relationship, such as `actor` or `allocate` |
| line with a diamond | containment: the diamond end owns the other |
| dotted line | a reference feature, such as a scenario's `useContext` |
| bold box with **NEW** | in a step figure, what that step adds; faded boxes came earlier |

The architecture tutorials build their figures in steps. The layer pages explain
the elements and relationships used in those tutorials.

## Inspect a large diagram

Activate an image with a click or Enter. The viewer opens at a readable width and keeps the full diagram scrollable. Use **+** and **−** to zoom, **Fit width** to align it with the window, or **Original size** to return to the source size. Drag to pan, or use the scrollable area with the keyboard. Escape closes the viewer and returns focus to the image. **Open image** retains access to the SVG itself.
