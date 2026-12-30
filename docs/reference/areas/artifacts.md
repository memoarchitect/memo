# Artifacts

**Source:** `src/foundation/documents/`, and `configuration_management/` or `documents/` in a package that has its own  
**Namespace:** `memo::artifacts`

[Source layout](../index.md#source-layout)

The artifacts package defines classifications for engineering outputs such as specifications, risk-management records and test documents. A classification identifies the kind of output expected. It does not contain the device design or replace the model elements selected into that output.

For example, a risk-management document view can select hazards, risk estimates, controls and evidence from the model. Its artifact classification identifies the intended document kind. The view determines the selected content, while a controlled record identifies a particular output and its lifecycle state.

![Artifact ontology elements](../../assets/reference/artifacts-elements.svg){ .memo-presentation-graphic }

## Namespace structure

```text
artifacts/
└── definitions/
```

## Elements

`ArtifactKindDef` is the reusable artifact classification type. The package
also declares the standard artifact-kind instances used by viewpoints,
document views, and methodology bindings.

## Relationships

Artifacts are connected to model content and views using shared relationships
from `memo::core::relationships`. This source area does not declare a parallel
relationship vocabulary.

## Enumerations

`ArtifactKind` is the controlled value used by controlled artifact and test
artifact definitions. The artifact definitions package provides the richer
model-backed classifications.

## SysML source

[Open the generated artifact definitions page](../../sysml-api/artifacts/definitions/memo_artifact_definitions.md).
