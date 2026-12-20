# Multidimensional Layers

The example uses one dose-limit checker in software, safety and cybersecurity views. The views select the same implementation element, so its requirements and verification links retain the same target in each presentation.

Its architecture classification identifies where it belongs in the design. Safety and cybersecurity concerns describe additional reasons to examine it. They do not require separate copies of the component.

[Open the source model](https://github.com/memoarchitect/memo/tree/main/examples/multidimensional-layers).

## Keep one record for each design element

`doseLimitChecker` is the software module that rejects parameters outside hard limits. The requirement is satisfied by that module, and the verification case names the same module as its subject. Showing the module in a requirements or verification view does not create another software-module record.

`doseLimitCheckerRuntime` is a different kind of record: a runtime component with period, deadline, execution-time and memory budgets. Its refinement link relates that running implementation to the code structure. Sharing a responsibility does not make the two records interchangeable.

`ProducesEvidence` connects the verification case to an illustrative evidence record. Its result summary must not be read as a measured result for a real device. Follow the repeated module name in the requirement and verification statements to see how the same design record is reused.

[![Connected elements in this example](../assets/ontology/example-multidimensional-layers.svg){ .memo-presentation-graphic }](../assets/ontology/example-multidimensional-layers.svg)

### Read the declarations

These excerpts are included from the repository model. They show selected declarations, not a standalone file; the source link above opens the full model.

```sysml
--8<-- "docs/_snippets/examples/multidimensional-layers.sysml"
```

<a id="where-this-sits-in-memo"></a>

## Model coverage

| Part of the ontology | Definitions it uses | Reference |
| --- | --- | --- |
| Logical | `System` | [Logical](../ontology/logical.md) |
| Implementation | `SoftwareComponent`, `SoftwareModule` | [Implementation](../ontology/implementation.md) |
| Requirements | `Need`, `Requirement` | [Requirements](../ontology/requirements.md) |
| Verification and validation | `VerificationCase` | [Verification and validation](../ontology/verification-validation.md) |
| Core | `MemoEvidence` | [Core](../reference/areas/core.md) |
| Views and methodology | `MemoBlockDefinitionView`, `ModelMethodBinding` | [Views and methodology](../reference/areas/viewpoints.md) |

**MEMO relationships it uses:** `DerivesFrom`, `ProducesEvidence`. See [Relationships](../reference/building-blocks.md#relationships) for what each one claims and which ends are legal.

**Native SysML relationships it uses:** `subject`, `satisfy`, `dependency`, `#refinement`, `expose`.

**Architecture layers it does not populate:** operational, functional, realization.
