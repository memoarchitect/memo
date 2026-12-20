# IVD Laboratory System

The laboratory-system example handles specimens as well as measurement data. Its analyzer assembly contains fluidic and optical components. Flows describe specimen movement, and the measurement result has a coded terminology binding.

Read the physical structure and specimen path together, then follow the result into the information exchange. The operational activity identifies the panel being performed. This distinguishes the material handled by the analyzer from the information it reports.

[Open the source model](https://github.com/memoarchitect/memo/tree/main/examples/ivd-laboratory-system).

## Read the specimen path and result separately

`fluidSampleProbe` owns `pSpecimenOut`; `fluidReactionCuvette` owns `pSpecimenIn`. The source declares `exSpecimenFlow` between those port features and classifies its content as material. The diagram uses the declared port names and flow type.

`glucoseResult` describes a measurement record, including its unit and timestamp requirement. Its `codes` reference points to `loincGlucose`, which supplies the terminology system and code. This record is not the specimen flowing through the tubing.

Follow the exact flow endpoints in the excerpt, then compare the result's coded meaning. The example distinguishes physical specimen transfer from the representation of a laboratory result; it does not claim to model every analyzer operation.

[![Connected elements in this example](../assets/ontology/example-ivd-laboratory-system.svg){ .memo-presentation-graphic }](../assets/ontology/example-ivd-laboratory-system.svg)

### Read the declarations

These excerpts are included from the repository model. They show selected declarations, not a standalone file; the source link above opens the full model.

```sysml
--8<-- "docs/_snippets/examples/ivd-laboratory-system.sysml"
```

<a id="where-this-sits-in-memo"></a>

## Model coverage

| Part of the ontology | Definitions it uses | Reference |
| --- | --- | --- |
| Operational | `OperativeAction` | [Operational](../ontology/operational.md) |
| Logical | `LogicalExchangeItem`, `System` | [Logical](../ontology/logical.md) |
| Implementation | `FluidicComponent`, `OpticalComponent`, `PhysicalAssembly` | [Implementation](../ontology/implementation.md) |
| Realization | `PhysicalPort` | [Realization](../ontology/realization.md) |
| Verification and validation | `ValidationCase` | [Verification and validation](../ontology/verification-validation.md) |
| Views and methodology | `MemoInternalBlockView`, `ModelMethodBinding` | [Views and methodology](../reference/areas/viewpoints.md) |

**MEMO relationships it uses:** `LogicalTransfer`, `Validates`. See [Relationships](../reference/building-blocks.md#relationships) for what each one claims and which ends are legal.

**Native SysML relationships it uses:** `flow`, `expose`.

**Architecture layers it does not populate:** functional.
