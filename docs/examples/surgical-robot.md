# Surgical Robot

The model describes primary and monitoring channels, an interlock, physical actuation and a haptic operator interface. The channels have separate responsibilities and an `IndependentOf` relationship recording the basis of their independence claim.

Follow the monitoring dependency and force flow to see how the channel structure relates to the physical design. The independence record needs assessment of the stated differences and shared dependencies; the presence of two channels alone does not establish it.

[Open the source model](https://github.com/memoarchitect/memo/tree/main/examples/surgical-robot).

<a id="where-this-sits-in-memo"></a>

## Model coverage

| Part of the ontology | Definitions it uses | Reference |
| --- | --- | --- |
| Logical | `LogicalComponent`, `System` | [Logical](../ontology/logical.md) |
| Implementation | `Actuator`, `MechanicalPart`, `OperatorInterfaceElement` | [Implementation](../ontology/implementation.md) |
| Realization | `PhysicalPort` | [Realization](../ontology/realization.md) |
| Views and methodology | `MemoDiagramView`, `ModelMethodBinding` | [Views and methodology](../reference/areas/viewpoints.md) |

**MEMO relationships it uses:** `IndependentOf`, `LogicalTransfer`. See [Relationships](../reference/building-blocks.md#relationships) for what each one claims and which ends are legal.

**Native SysML relationships it uses:** `dependency`, `flow`, `expose`.

**Architecture layers it does not populate:** operational, functional.
