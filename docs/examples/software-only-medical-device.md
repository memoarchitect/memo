# Software-Only Medical Device

This example models a software medical device deployed on off-the-shelf infrastructure. The software structure includes its modules, algorithm and supplied software. Deployment records identify the software unit and execution target.

The model does not add a manufacturer-designed hardware assembly merely to wrap the software. It still identifies the execution platform needed to describe deployment. Use the example to distinguish software design responsibility from the infrastructure on which the software runs.

[Open the source model](https://github.com/memoarchitect/memo/tree/main/examples/software-only-medical-device).

## Separate the code from the running service

`swGradingModule` wraps the grading model and handles input validation. It depends on `soupInference`, the supplied inference library. The library record carries the supplier, version, classification and known anomalies rather than copying those properties onto the application module.

`svcGrading` (`CloudService`) describes the running service: its contract, discovery, update and rollback policies. A refinement dependency relates it to `swGradingModule`. `swGradingModule` `BuildsInto` `duContainerImage` (`ContainerImage`), and `DeploysTo` places that image on `nodeCloud`.

At runtime, `DeployedOn` binds `svcGrading` onto `gradingContainer` (`Container`), `gradingContainer` onto `cloudContainerRuntime` (`ContainerRuntime`), and `cloudContainerRuntime` onto `nodeCloud`. Packaging (`BuildsInto`/`DeploysTo`) and execution placement (`DeployedOn`) stay separate so a review can trace both build provenance and runtime isolation.

[![Connected elements in this example](../assets/ontology/example-software-only-medical-device.svg){ .memo-presentation-graphic }](../assets/ontology/example-software-only-medical-device.svg)

### Read the declarations

These excerpts are included from the repository model. They show selected declarations, not a standalone file; the source link above opens the full model.

```sysml
--8<-- "docs/_snippets/examples/software-only-medical-device.sysml"
```

<a id="where-this-sits-in-memo"></a>

## Model coverage

| Part of the ontology | Definitions it uses | Reference |
| --- | --- | --- |
| Logical | `System` | [Logical](../ontology/logical.md) |
| Implementation | `Algorithm`, `CloudService`, `OTSSoftwareModule`, `SoftwareModule`, `SoftwareSystem` | [Implementation](../ontology/implementation.md) |
| Realization | `Container`, `ContainerImage`, `ContainerRuntime`, `ProcessingNode` | [Realization](../ontology/realization.md) |
| Requirements | `Need`, `Requirement` | [Requirements](../ontology/requirements.md) |
| Views and methodology | `MemoBlockDefinitionView`, `ModelMethodBinding` | [Views and methodology](../reference/areas/viewpoints.md) |

**MEMO relationships it uses:** `BuildsInto`, `DeployedOn`, `DeploysTo`, `DerivesFrom`. See [Relationships](../reference/building-blocks.md#relationships) for what each one claims and which ends are legal.

**Native SysML relationships it uses:** `allocate`, `satisfy`, `dependency`, `#refinement`, `expose`.

**Architecture layers it does not populate:** operational, functional.
