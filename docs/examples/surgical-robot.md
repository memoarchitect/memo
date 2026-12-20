# Surgical Robot

The model describes primary and monitoring channels, an interlock, physical actuation and a haptic operator interface. The channels have separate responsibilities and an `IndependentOf` relationship recording the basis of their independence claim.

Follow the monitoring dependency and force flow to see how the channel structure relates to the physical design. The independence record needs assessment of the stated differences and shared dependencies; the presence of two channels alone does not establish it.

[Open the source model](https://github.com/memoarchitect/memo/tree/main/examples/surgical-robot).

## Read the monitoring claim before the physical path

The primary and monitoring channels are separate logical components. `IndependentOf` records the stated basis: separate sensing, power and processing. The link preserves the design claim and its rationale; it does not perform the common-cause analysis.

The physical path runs from the joint drive's output port to the instrument shaft's input port. The source names that flow `exTipForce`. Patient-contact information belongs to the shaft, while the actuator is explicitly non-contacting.

`elHapticGrip` is an `OperatorInterfaceElement` because it is physical hardware the surgeon holds. This avoids representing a physical grip as a rendered software control. Compare its guarded-actuation property with the shaft's contact properties: they describe different concerns on different parts.

[![Connected elements in this example](../assets/ontology/example-surgical-robot.svg){ .memo-presentation-graphic }](../assets/ontology/example-surgical-robot.svg)

### Read the declarations

These excerpts are included from the repository model. They show selected declarations, not a standalone file; the source link above opens the full model.

```sysml
--8<-- "docs/_snippets/examples/surgical-robot.sysml"
```

<a id="where-this-sits-in-memo"></a>

## Model coverage

| Part of the ontology | Definitions it uses | Reference |
| --- | --- | --- |
| Logical | `LogicalComponent`, `System` | [Logical](../ontology/logical.md) |
| Implementation | `Actuator`, `MechanicalPart`, `OperatorInterfaceElement` | [Implementation](../ontology/implementation.md) |
| Realization | `PhysicalPort` | [Realization](../ontology/realization.md) |
| Views and methodology | `MemoInternalBlockView`, `ModelMethodBinding` | [Views and methodology](../reference/areas/viewpoints.md) |

**MEMO relationships it uses:** `IndependentOf`, `LogicalTransfer`. See [Relationships](../reference/building-blocks.md#relationships) for what each one claims and which ends are legal.

**Native SysML relationships it uses:** `dependency`, `flow`, `expose`.

**Architecture layers it does not populate:** operational, functional.

The [memo-surgical-robotics-example](https://github.com/memoarchitect/memo-surgical-robotics-example) repository applies these patterns inside a complete surgical robotic system.
