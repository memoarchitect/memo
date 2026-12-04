# Functional, Logical, Physical

A pressure-limiting function is allocated to a logical protection component. That component has both a software realization and a mechanical realization. The example shows how one required behavior can depend on more than one implementation technology.

Start with the operational activity and follow its function allocation. Then inspect the `RealizedBy` links to the software and mechanical part. The separate declarations preserve the distinction between required behavior, assigned responsibility and selected implementation.

[Open the source model](https://github.com/memoarchitect/memo/tree/main/examples/functional-logical-physical).

<a id="where-this-sits-in-memo"></a>

## Model coverage

| Part of the ontology | Definitions it uses | Reference |
| --- | --- | --- |
| Operational | `OperativeAction` | [Operational](../ontology/operational.md) |
| Functional | `FunctionalFlow`, `SystemFunction` | [Functional](../ontology/functional.md) |
| Logical | `LogicalComponent`, `System` | [Logical](../ontology/logical.md) |
| Implementation | `MechanicalPart`, `SoftwareModule` | [Implementation](../ontology/implementation.md) |
| Requirements | `Need`, `Requirement` | [Requirements](../ontology/requirements.md) |
| Verification and validation | `ValidationCase`, `VerificationCase` | [Verification and validation](../ontology/verification-validation.md) |
| Core | `MemoEvidence` | [Core](../reference/areas/core.md) |
| Views and methodology | `MemoDiagramView`, `ModelMethodBinding` | [Views and methodology](../reference/areas/viewpoints.md) |

**MEMO relationships it uses:** `DerivesFrom`, `ProducesEvidence`, `RealizedBy`, `Validates`. See [Relationships](../reference/building-blocks.md#relationships) for what each one claims and which ends are legal.

**Native SysML relationships it uses:** `subject`, `perform`, `allocate`, `satisfy`, `expose`.

**Architecture layers it does not populate:** realization.
