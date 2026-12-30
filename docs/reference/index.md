# Source layout

Use this section to find source files and check the SysML declarations behind the ontology guides. All SysML source is in `src/`. The folders in `packages/` only say which part of it is published as which package. [The packages of MEMO](../architecture/packages.md) lists what each one contains.

Product models import the public ontology package:

```sysml
private import memo::*;
```

```text
src/
├── ontology/      the public memo package, which brings the others together
├── core/          base elements, relationships and shared types
├── diagrams/      diagram types and viewpoints
├── documents/     document types
├── standards/     clauses of the standards
├── architecture/  common · operational · functional · logical · implementation · realization
├── assurance/     common · requirements · risk · cybersecurity · human_factors · verification
├── clinical/      clinical procedures
├── anatomy/       base · general · one folder for each body system
├── methodology/   the default methodology
└── deprecated/    kept for 1.2 models, removed in 2.0
```

Each folder is one package. In `architecture/`, `assurance/` and `anatomy/`, each folder below is one. In `architecture/` and `assurance/`, `common/` holds what spans the layers or the disciplines.

A package keeps everything about its subject together: its elements, and in folders of their own its `enumerations/`, `relationships/`, `viewpoints/` and `rules/`. The `memo::` namespace groups these across the packages:

| Namespace | Source | Responsibility | Reference |
| --- | --- | --- | --- |
| `memo::core` | `src/foundation/core/`, and `enumerations/` and `relationships/` in a package | Shared base types, relationships, dimensions, enumerations, semantics, and terminology | [Core](areas/core.md) |
| `memo::architecture` | `src/architecture/` | Operational, functional, logical, implementation, and realization descriptions of the system | [Architecture](areas/architecture.md) |
| `memo::assurance` | `src/assurance/` | Requirements, safety and risk, cybersecurity, human factors, and verification and validation | [Assurance](areas/assurance.md) |
| `memo::artifacts` | `src/foundation/documents/`, `src/foundation/standards/`, and `configuration_management/` or `documents/` in a package | Controlled artifacts, ADRs, configuration-management records, and risk-management documents | [Artifacts](areas/artifacts.md) |
| `memo::viewpoints` | `src/foundation/diagrams/`, and `viewpoints/` in a package | Viewpoint contracts and views over existing model content | [Viewpoints](areas/viewpoints.md) |
| `memo::rules` | `rules/` in a package | Constraint packages selected by a methodology | [Rules](areas/rules.md) |
| `memo_methodology` | `src/methodology/` | Definitions that select and govern ontology use on a project. Not part of `memo::` | [Methodology](areas/methodology.md) |

For example, `memo::architecture::logical::structure` is in
`src/architecture/logical/structure/`, and the rules for risk are in
`src/assurance/risk/rules/`.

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
