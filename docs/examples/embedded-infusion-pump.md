# Embedded Infusion Pump

The example separates source-code modules, runtime tasks and deployed software. A module describes how code is organized. A runtime component records scheduling and timing. A deployment unit identifies the built software placed on a processing node.

Follow the build and deployment allocations to relate these structures. Requirements and verification records refer to the same design. This is useful when reviewing how a change to code organization or execution placement affects the implementation.

[Open the source model](https://github.com/memoarchitect/memo/tree/main/examples/embedded-infusion-pump).

## Follow the control software into the device

The module is the code structure. `BuildsInto` records its contribution to `duControlImage`, and `DeploysTo` records where the image is installed. The `rtControlLoop` thread runs in the `rteBareMetal` partition. Follow both `DeployedOn` links to reach the same processor, `mcuSafety`. Its refinement link identifies the module it implements.

The runtime record states a 10 ms period and deadline and a 2.5 ms execution-time budget. Those are design values. `reqControlLoopDeadline` states the deadline as a requirement and includes a native constraint. The verification case defines the check; `runControlLoopDeadline1` records one illustrative execution.

Compare the runtime budget with the test run's measured value and tested configuration. A declared budget, a verification procedure and a test result answer different questions. The example run is illustrative; it is not evidence about a manufactured pump.

[![Connected elements in this example](../assets/ontology/example-embedded-infusion-pump.svg){ .memo-presentation-graphic }](../assets/ontology/example-embedded-infusion-pump.svg)

### Read the declarations

These excerpts are included from the repository model. They show selected declarations, not a standalone file; the source link above opens the full model.

```sysml
--8<-- "docs/_snippets/examples/embedded-infusion-pump.sysml"
```

<a id="where-this-sits-in-memo"></a>

## Model coverage

| Part of the ontology | Definitions it uses | Reference |
| --- | --- | --- |
| Logical | `Layer`, `System` | [Logical](../ontology/logical.md) |
| Implementation | `FirmwareComponent`, `SoftwareModule`, `SoftwareProcess`, `SoftwareSubprogram`, `SoftwareThread` | [Implementation](../ontology/implementation.md) |
| Realization | `Container`, `ContainerImage`, `MemoryDevice`, `OperatingSystem`, `OperatingSystemKernel`, `ProcessingNode`, `RTOSPartition`, `SoftwareDeploymentUnit` | [Realization](../ontology/realization.md) |
| Requirements | `Need`, `Requirement` | [Requirements](../ontology/requirements.md) |
| Safety and risk | `Hazard`, `RiskControlMeasure` | [Safety and risk](../ontology/safety-risk.md) |
| Verification and validation | `TestRun`, `VerificationCase` | [Verification and validation](../ontology/verification-validation.md) |
| Core | `MemoEvidence` | [Core](../reference/areas/core.md) |
| Views and methodology | `MemoBlockDefinitionView`, `ModelMethodBinding` | [Views and methodology](../reference/areas/viewpoints.md) |

**MEMO relationships it uses:** `AllowedToUse`, `BuildsInto`, `ControlImplementedBy`, `DeployedOn`, `DeploysTo`, `DerivesFrom`, `InLayer`, `MemoryBinding`, `Mitigates`, `ProducesEvidence`. See [Relationships](../reference/building-blocks.md#relationships) for what each one claims and which ends are legal.

**Native SysML relationships it uses:** `subject`, `allocate`, `satisfy`, `dependency`, `#refinement`, `expose`.

**Architecture layers it does not populate:** operational, functional.
