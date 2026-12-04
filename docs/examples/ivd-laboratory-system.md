# IVD Laboratory System

The laboratory-system example handles specimens as well as measurement data. Its analyzer assembly contains fluidic and optical components. Flows describe specimen movement, and the measurement result has a coded terminology binding.

Read the physical structure and specimen path together, then follow the result into the information exchange. The operational activity identifies the panel being performed. This distinguishes the material handled by the analyzer from the information it reports.

[Open the source model](https://github.com/memoarchitect/memo/tree/main/examples/ivd-laboratory-system).

<a id="where-this-sits-in-memo"></a>

## Model coverage

| Part of the ontology | Definitions it uses | Reference |
| --- | --- | --- |
| Operational | `OperativeAction` | [Operational](../ontology/operational.md) |
| Logical | `LogicalExchangeItem`, `System` | [Logical](../ontology/logical.md) |
| Implementation | `FluidicComponent`, `OpticalComponent`, `PhysicalAssembly` | [Implementation](../ontology/implementation.md) |
| Realization | `PhysicalPort` | [Realization](../ontology/realization.md) |
| Verification and validation | `ValidationCase` | [Verification and validation](../ontology/verification-validation.md) |
| Views and methodology | `MemoDiagramView`, `ModelMethodBinding` | [Views and methodology](../reference/areas/viewpoints.md) |

**MEMO relationships it uses:** `LogicalTransfer`, `Validates`. See [Relationships](../reference/building-blocks.md#relationships) for what each one claims and which ends are legal.

**Native SysML relationships it uses:** `flow`, `expose`.

**Architecture layers it does not populate:** functional.
