# Source layout

Use this section to find source packages and check the SysML declarations behind the ontology guides. The ontology is in `packages/`, one folder for each layer and discipline. Domain packages are in `extensions/`. [The packages of MEMO](../architecture/packages.md) lists what each one contains.

Product models import the public ontology package:

```sysml
private import memo::*;
```

Every package has a `src/` folder, and a file has the same path in it as in the `memo::` namespace. Read together, the `src/` folders are one tree:

```text
src/                       the ontology package, which only brings the others together
├── memo_namespaces.sysml  public memo package and namespace assembly
└── memo_combined.sysml    names that several packages have a part in

packages/<name>/src/
├── core/                  shared ontology foundations
├── architecture/          system description from operation to deployment
├── assurance/             requirements and assurance disciplines
├── artifacts/             artifact classifications and controlled records
├── viewpoints/            selection and presentation of model content
└── rules/                 selectable model constraints
```

| Source area | Namespace | Responsibility | Reference |
| --- | --- | --- | --- |
| `core/` | `memo::core` | Shared base types, relationships, dimensions, enumerations, semantics, and terminology | [Core](areas/core.md) |
| `architecture/` | `memo::architecture` | Operational, functional, logical, implementation, and realization descriptions of the system | [Architecture](areas/architecture.md) |
| `assurance/` | `memo::assurance` | Requirements, safety and risk, cybersecurity, human factors, and verification and validation | [Assurance](areas/assurance.md) |
| `artifacts/` | `memo::artifacts` | Controlled artifacts, ADRs, configuration-management records, and risk-management documents | [Artifacts](areas/artifacts.md) |
| `viewpoints/` | `memo::viewpoints` | Viewpoint contracts and views over existing model content | [Viewpoints](areas/viewpoints.md) |
| `methodologies/default/src/` | `memo_methodology` | A package of its own: definitions that select and govern ontology use on a project | [Methodology](areas/methodology.md) |
| `rules/` | `memo::rules` | Constraint packages selected by a methodology | [Rules](areas/rules.md) |

For example, `memo::architecture::logical::structure` is in
`packages/logical/src/architecture/logical/structure/`, and the rules for risk are in
`packages/risk/src/rules/`.

## Building blocks

| Building block | Describes |
| --- | --- |
| [Elements](building-blocks.md#elements) | The types used to create model content, grouped by layer and discipline |
| [Relationships](building-blocks.md#relationships) | Typed semantic connections between elements |
| [Enumerations](building-blocks.md#enumerations) | Controlled values used by element and relationship attributes |
| [Rules](areas/rules.md) | Constraints selected to check a model |

## SysML reference

[Browse definitions by layer, discipline and extension.](../sysml-api/index.md)

The [extension guides](../ontology/extensions/index.md) explain the domain packages and their dependencies. Their SysML packages use names such as `memo_extension_anatomy`. `memo::*` brings in `memo_extension_clinical` and no other.
