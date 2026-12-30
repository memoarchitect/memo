# Architecture source

**Source:** `src/architecture/` · **Namespace:** `memo::architecture`

For the engineering concepts and elements, use [Architecture](../../ontology/architecture/index.md).
For exact source declarations, use the [generated API](../../sysml-api/index.md#architecture).

## What spans the layers

`src/architecture/common/` holds what belongs to no single layer:

| Element | What it is |
| --- | --- |
| <span id="architecturedescription"></span>[`ArchitectureDescription`](../../sysml-api/architecture/description/memo_architecture_description.md#architecturedescription) | Records what an architecture description covers and who it is for |
| <span id="architecturemodelkind"></span>[`ArchitectureModelKind`](../../sysml-api/architecture/description/memo_architecture_description.md#architecturemodelkind) | A kind of architecture model, such as a structure or a behavior model |
| <span id="correspondencerule"></span>[`CorrespondenceRule`](../../sysml-api/architecture/description/memo_architecture_description.md#correspondencerule) | States what must agree between models or views |

[Design decisions](../../ontology/logical.md) and the features of product variants are there too.
