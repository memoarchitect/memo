# Manual Surgical Instrument

The example describes a passive needle holder as an assembly of mechanical parts. It records patient contact on the relevant part and relates the instrument to its operational task.

Use it to study physical decomposition without adding software structures. The model has a limited scope: its lack of a functional analysis is not a general rule that manual devices have no functions. Add other layers when the engineering question requires them.

[Open the source model](https://github.com/memoarchitect/memo/tree/main/examples/manual-surgical-instrument).

## Follow the instrument's parts

`needleHolder` records the instrument's purpose. `jawAssembly` describes the gripping surface and records patient contact, while `ratchetLock` describes maintaining the clamping force. Their contact fields differ because contact is assessed for the individual part.

The two links in the source are refinement dependencies from the instrument to the detailed records. They do **not** declare nested part ownership. Use this example to read those declarations; do not infer a complete assembly tree from the drawing.

After reading the declarations, compare `patientContact` on the jaw and lock. The jaw supplies contact nature and duration; the lock is explicitly non-contacting. This is a more useful distinction than assigning one contact value to the entire instrument.

[![Connected elements in this example](../assets/ontology/example-manual-surgical-instrument.svg){ .memo-presentation-graphic }](../assets/ontology/example-manual-surgical-instrument.svg)

### Read the declarations

These excerpts are included from the repository model. They show selected declarations, not a standalone file; the source link above opens the full model.

```sysml
--8<-- "docs/_snippets/examples/manual-surgical-instrument.sysml"
```

<a id="where-this-sits-in-memo"></a>

## Model coverage

| Part of the ontology | Definitions it uses | Reference |
| --- | --- | --- |
| Operational | `OperativeAction` | [Operational](../ontology/operational.md) |
| Logical | `System` | [Logical](../ontology/logical.md) |
| Implementation | `MechanicalPart`, `PhysicalAssembly` | [Implementation](../ontology/implementation.md) |
| Views and methodology | `MemoBlockDefinitionView`, `ModelMethodBinding` | [Views and methodology](../reference/areas/viewpoints.md) |

**Native SysML relationships it uses:** `dependency`, `#refinement`, `expose`.

**Architecture layers it does not populate:** functional, realization.
