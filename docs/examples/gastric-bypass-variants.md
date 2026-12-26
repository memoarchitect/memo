# Gastric Bypass Variants

The example compares three platforms against one clinical workflow. The clinical model defines the work without product-specific estimates. Each platform has an operational workflow whose action usages carry that platform's duration, success probability and instrument assignments.

[![Three platform workflows supply estimates for one trade study.](../assets/modeling/platform-workflows.svg){ .memo-presentation-graphic }](../assets/modeling/platform-workflows.svg)

Native refinement relates the operational actions to the clinical steps. Repeated work uses additional action usages, and `perform` identifies the platform or user carrying it out. A separate functional flow describes the robot functions performed by the product-specific activities; it is not a third operational level.

Resources carry capacity cost rates and unit costs in the project's declared currency. The model derives workflow cost, duration and success values from the action usages. A `TradeStudy` compares the platform variants using those derived values.

The values are invented for this modeling example. Run `memo-architect evaluate` to inspect the derived results and the trade study's selection; they are not clinical or economic findings.

[Open the source model](https://github.com/memoarchitect/memo/tree/main/examples/gastric-bypass-variants).

<a id="where-this-sits-in-memo"></a>

## Model coverage

| Part of the ontology | Definitions it uses | Reference |
| --- | --- | --- |
| Operational | `ClinicalUseCase`, `OperationalEntity`, `Workflow`, `ClinicalStep`, `ClinicalScenario`, `OperativeAction`, `OperativeScenario`, `ProcedureCost`, `ProcedureDuration`, `ScenarioSuccess`, `OperationalUseCase`, `OperationalWorkflow`, `User`, `WorkflowResource` | [Operational](../ontology/operational.md) |
| Functional | `FunctionalFlow`, `SystemFunction` | [Functional](../ontology/functional.md) |
| Logical | `System` | [Logical](../ontology/logical.md) |
| Views and methodology | `MemoFunctionalFlowView`, `MemoOperationalFlowView`, `ModelMethodBinding` | [Views and methodology](../reference/areas/viewpoints.md) |

**MEMO relationships it uses:** `RealizesUseCase`. See [Relationships](../reference/building-blocks.md#relationships) for what each one claims and which ends are legal.

**Native SysML relationships it uses:** `perform`, `allocate`, `dependency`, `#refinement`, succession (`first … then`), `expose`.

**Architecture layers it does not populate:** implementation, realization.
