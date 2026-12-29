# Source layout

Use this section to find source packages and check the SysML declarations behind the ontology guides. The base ontology is in `src/`; optional domain and technology packages are in `extensions/`.

Product models import the public ontology package:

```sysml
private import memo::*;
```

Folder paths and SysML namespaces use the same hierarchy.

```text
src/
├── memo_namespaces.sysml  public memo package and namespace assembly
├── core/                  shared ontology foundations
├── architecture/          system description from operation to deployment
├── assurance/             requirements and assurance disciplines
├── artifacts/             artifact classifications and controlled records
├── viewpoints/            selection and presentation of model content
├── methodology/           project scope, workflow, gates, and bindings
└── rules/                 selectable model constraints
```

| Source area | Namespace | Responsibility | Reference |
| --- | --- | --- | --- |
| `src/core/` | `memo::core` | Shared base types, relationships, dimensions, enumerations, semantics, and terminology | [Core](areas/core.md) |
| `src/architecture/` | `memo::architecture` | Operational, functional, logical, implementation, and realization descriptions of the system | [Architecture](areas/architecture.md) |
| `src/assurance/` | `memo::assurance` | Requirements, safety and risk, cybersecurity, human factors, and verification and validation | [Assurance](areas/assurance.md) |
| `src/artifacts/` | `memo::artifacts` | Controlled artifacts, ADRs, configuration-management records, and risk-management documents | [Artifacts](areas/artifacts.md) |
| `src/viewpoints/` | `memo::viewpoints` | Viewpoint contracts and views over existing model content | [Viewpoints](areas/viewpoints.md) |
| `methodologies/default/src/` | `memo_methodology` | A package of its own: definitions that select and govern ontology use on a project | [Methodology](areas/methodology.md) |
| `src/rules/` | `memo::rules` | Constraint packages selected by a methodology | [Rules](areas/rules.md) |

For example, `memo::architecture::logical::interfaces` is in
`src/architecture/logical/interfaces/`.

## Building blocks

| Building block | Describes |
| --- | --- |
| [Elements](building-blocks.md#elements) | The types used to create model content, grouped by layer and discipline |
| [Relationships](building-blocks.md#relationships) | Typed semantic connections between elements |
| [Enumerations](building-blocks.md#enumerations) | Controlled values used by element and relationship attributes |
| [Rules](areas/rules.md) | Constraints selected to check a model |

## SysML reference

[Browse definitions by layer, discipline and extension.](../sysml-api/index.md)

The [extension guides](../ontology/extensions/index.md) explain the optional packages and their dependencies. Their public packages use names such as `memo_extension_clinical`; they are outside the base `memo::` namespace.
