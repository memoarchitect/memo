# Manual Surgical Instrument

The example describes a passive needle holder as an assembly of mechanical parts. It records patient contact on the relevant part and relates the instrument to its operational task.

Use it to study physical decomposition without adding software structures. The model has a limited scope: its lack of a functional analysis is not a general rule that manual devices have no functions. Add other layers when the engineering question requires them.

[Open the source model](https://github.com/memoarchitect/memo/tree/main/examples/manual-surgical-instrument).

<a id="where-this-sits-in-memo"></a>

## Model coverage

| Part of the ontology | Definitions it uses | Reference |
| --- | --- | --- |
| Operational | `OperativeAction` | [Operational](../ontology/operational.md) |
| Logical | `System` | [Logical](../ontology/logical.md) |
| Implementation | `MechanicalPart`, `PhysicalAssembly` | [Implementation](../ontology/implementation.md) |
| Views and methodology | `MemoDiagramView`, `ModelMethodBinding` | [Views and methodology](../reference/areas/viewpoints.md) |

**Native SysML relationships it uses:** `dependency`, `#refinement`, `expose`.

**Architecture layers it does not populate:** functional, realization.
