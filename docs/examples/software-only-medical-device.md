# Software-Only Medical Device

This example models a software medical device deployed on off-the-shelf infrastructure. The software structure includes its modules, algorithm and supplied software. Deployment records identify the software unit and execution target.

The model does not add a manufacturer-designed hardware assembly merely to wrap the software. It still identifies the execution platform needed to describe deployment. Use the example to distinguish software design responsibility from the infrastructure on which the software runs.

[Open the source model](https://github.com/memoarchitect/memo/tree/main/examples/software-only-medical-device).

<a id="where-this-sits-in-memo"></a>

## Model coverage

| Part of the ontology | Definitions it uses | Reference |
| --- | --- | --- |
| Logical | `System` | [Logical](../ontology/logical.md) |
| Implementation | `Algorithm`, `OTSSoftwareModule`, `SoftwareModule`, `SoftwareSystem` | [Implementation](../ontology/implementation.md) |
| Realization | `ProcessingNode`, `SoftwareDeploymentUnit` | [Realization](../ontology/realization.md) |
| Requirements | `Need`, `Requirement` | [Requirements](../ontology/requirements.md) |
| Views and methodology | `MemoDiagramView`, `ModelMethodBinding` | [Views and methodology](../reference/areas/viewpoints.md) |

**MEMO relationships it uses:** `DeploysTo`, `DerivesFrom`, `HostedBy`. See [Relationships](../reference/building-blocks.md#relationships) for what each one claims and which ends are legal.

**Native SysML relationships it uses:** `allocate`, `satisfy`, `dependency`, `#refinement`, `expose`.

**Architecture layers it does not populate:** operational, functional.
