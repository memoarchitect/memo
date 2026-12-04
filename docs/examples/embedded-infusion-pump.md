# Embedded Infusion Pump

The example separates source-code modules, runtime tasks and deployed software. A module describes how code is organized. A runtime component records scheduling and timing. A deployment unit identifies the built software placed on a processing node.

Follow the build and deployment allocations to relate these structures. Requirements and verification records refer to the same design. This is useful when reviewing how a change to code organization or execution placement affects the implementation.

[Open the source model](https://github.com/memoarchitect/memo/tree/main/examples/embedded-infusion-pump).

<a id="where-this-sits-in-memo"></a>

## Model coverage

| Part of the ontology | Definitions it uses | Reference |
| --- | --- | --- |
| Logical | `System` | [Logical](../ontology/logical.md) |
| Implementation | `SoftwareComponent`, `SoftwareModule` | [Implementation](../ontology/implementation.md) |
| Realization | `ProcessingNode`, `RuntimeEnvironment`, `SoftwareDeploymentUnit` | [Realization](../ontology/realization.md) |
| Requirements | `Need`, `Requirement` | [Requirements](../ontology/requirements.md) |
| Verification and validation | `TestRun`, `VerificationCase` | [Verification and validation](../ontology/verification-validation.md) |
| Core | `MemoEvidence` | [Core](../reference/areas/core.md) |
| Views and methodology | `MemoDiagramView`, `ModelMethodBinding` | [Views and methodology](../reference/areas/viewpoints.md) |

**MEMO relationships it uses:** `BuildsInto`, `DeploysTo`, `DerivesFrom`, `HostedBy`, `ProducesEvidence`, `ProvidesEnvironment`. See [Relationships](../reference/building-blocks.md#relationships) for what each one claims and which ends are legal.

**Native SysML relationships it uses:** `subject`, `allocate`, `satisfy`, `dependency`, `#refinement`, `expose`.

**Architecture layers it does not populate:** operational, functional.
