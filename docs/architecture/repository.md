# Repository and Packaging

The repository holds several packages. Each one is a SysML library of its own, and depends only on the packages it uses. [The packages of MEMO](packages.md) explains how the ontology is divided.

| Package on npm | Package on Sysand | Source | Depends on |
| --- | --- | --- | --- |
| `@memoarchitect/ontology` | `memoarchitect/memo-ontology` | `src/memo.sysml` | The 18 packages it brings in |
| `@memoarchitect/core` | `memoarchitect/memo-core` | `src/foundation/core/` | Nothing |
| `@memoarchitect/diagrams` | `memoarchitect/memo-diagrams` | `src/foundation/diagrams/` | core |
| `@memoarchitect/documents` | `memoarchitect/memo-documents` | `src/foundation/documents/` | core |
| `@memoarchitect/standards` | `memoarchitect/memo-standards` | `src/foundation/standards/` | documents |
| `@memoarchitect/operational` | `memoarchitect/memo-operational` | `src/architecture/operational/` | diagrams, documents, standards |
| `@memoarchitect/functional` | `memoarchitect/memo-functional` | `src/architecture/functional/` | operational |
| `@memoarchitect/logical` | `memoarchitect/memo-logical` | `src/architecture/logical/` | functional |
| `@memoarchitect/implementation` | `memoarchitect/memo-implementation` | `src/architecture/implementation/` | logical |
| `@memoarchitect/realization` | `memoarchitect/memo-realization` | `src/architecture/realization/` | implementation |
| `@memoarchitect/architecture` | `memoarchitect/memo-architecture` | `src/architecture/common/` | realization |
| `@memoarchitect/requirements` | `memoarchitect/memo-requirements` | `src/assurance/requirements/` | operational |
| `@memoarchitect/risk` | `memoarchitect/memo-risk` | `src/assurance/risk/` | diagrams, documents, standards |
| `@memoarchitect/cybersecurity` | `memoarchitect/memo-cybersecurity` | `src/assurance/cybersecurity/` | implementation, requirements, risk, verification |
| `@memoarchitect/human-factors` | `memoarchitect/memo-human-factors` | `src/assurance/human_factors/` | operational |
| `@memoarchitect/verification` | `memoarchitect/memo-verification` | `src/assurance/verification/` | functional, requirements |
| `@memoarchitect/assurance` | `memoarchitect/memo-assurance` | `src/assurance/traceability/` | architecture, cybersecurity, human-factors |
| `@memoarchitect/extension-anatomy-base` | `memoarchitect/memo-extension-anatomy-base` | `src/anatomy/base/` | core |
| `@memoarchitect/methodology-default` | `memoarchitect/memo-methodology-default` | `src/methodology/` | Ontology |
| `@memoarchitect/extension-anatomy-general` | `memoarchitect/memo-extension-anatomy-general` | `src/anatomy/general/` | Anatomy: base |
| `@memoarchitect/extension-anatomy-cardiovascular` | `memoarchitect/memo-extension-anatomy-cardiovascular` | `src/anatomy/cardiovascular/` | Anatomy: base, general |
| `@memoarchitect/extension-anatomy-nervous` | `memoarchitect/memo-extension-anatomy-nervous` | `src/anatomy/nervous/` | Anatomy: base, general, cardiovascular |
| `@memoarchitect/extension-anatomy-musculoskeletal` | `memoarchitect/memo-extension-anatomy-musculoskeletal` | `src/anatomy/musculoskeletal/` | Anatomy: base, general, cardiovascular, nervous |
| `@memoarchitect/extension-anatomy-integumentary` | `memoarchitect/memo-extension-anatomy-integumentary` | `src/anatomy/integumentary/` | Anatomy: base, general, cardiovascular, nervous, musculoskeletal |
| `@memoarchitect/extension-anatomy-endocrine` | `memoarchitect/memo-extension-anatomy-endocrine` | `src/anatomy/endocrine/` | Anatomy: base, general, cardiovascular, nervous, musculoskeletal |
| `@memoarchitect/extension-anatomy-digestive` | `memoarchitect/memo-extension-anatomy-digestive` | `src/anatomy/digestive/` | Anatomy: base, general, cardiovascular, nervous, musculoskeletal, integumentary, endocrine |
| `@memoarchitect/extension-anatomy-respiratory` | `memoarchitect/memo-extension-anatomy-respiratory` | `src/anatomy/respiratory/` | Anatomy: base, general, cardiovascular, nervous, musculoskeletal, digestive |
| `@memoarchitect/extension-anatomy-urinary` | `memoarchitect/memo-extension-anatomy-urinary` | `src/anatomy/urinary/` | Anatomy: base, general, cardiovascular, nervous, musculoskeletal, endocrine, digestive |
| `@memoarchitect/extension-anatomy-reproductive` | `memoarchitect/memo-extension-anatomy-reproductive` | `src/anatomy/reproductive/` | Anatomy: base, general, cardiovascular, nervous, musculoskeletal, integumentary, digestive, urinary |
| `@memoarchitect/extension-anatomy-body-regions` | `memoarchitect/memo-extension-anatomy-body-regions` | `src/anatomy/body_regions/` | Anatomy: base, general, cardiovascular, nervous, musculoskeletal, integumentary, endocrine, digestive, respiratory, urinary, reproductive |
| `@memoarchitect/extension-anatomy` | `memoarchitect/memo-extension-anatomy` | `src/anatomy/all/` | All other anatomy packages |
| `@memoarchitect/extension-clinical` | `memoarchitect/memo-extension-clinical` | `src/clinical/` | operational, Anatomy: base |
| `@memoarchitect/tools` | | `packages/tools/` | All of them |

A project lists the packages it uses as dependencies, in `package.json` or in Sysand's `.project.json`. The package manager installs them. MEMO Tools and MEMO Architect read them where they are installed, and copy nothing into the project. If a project has a package from both, the Sysand copy is used, and a warning names both versions if they differ.

A package's `package.json` states its dependencies once. The Sysand archive is built from it.

## Source and packaging

All SysML source is in `src/`, in folders that follow the [V-model](packages.md). `src/memo.sysml` is the one import that brings them together. The folder `packages/<name>/` holds no SysML. It says what is published as the package `@memoarchitect/<name>`:

| File | Says |
| --- | --- |
| `memo.package.yaml` | The name of the package, and in `sysmlDir` the folder of `src/` it contains, or for the ontology the one file |
| `package.json` | Its version, its dependencies and the files that are published |
| `README.md` | What it is for and how to use it. npm and Sysand show it |
| `templates/dhf/` | The document templates of the layer or discipline, where it has any |

The package `@memoarchitect/ontology` is the exception: its `package.json` is the one at the top of the repository, because it also carries the project template, the examples and the manifest.

To add a package, add the folder with its source to `src/`, and the folder with these files to `packages/`. In a published package the source has the same path as in the repository, for example `src/architecture/logical/`.

[Source layout](../reference/index.md) explains the folders in `src/`. The
manifest locates the template and the examples that the ontology's npm package carries.

## The manifest

`memo.manifest.yaml` records the subpaths that the tools read, in the repository and in the npm package:

```yaml
--8<-- "memo.manifest.yaml"
```

The manifest maps each logical package name to its subpath. Native imports and the model's `ModelMethodBinding` select the definitions and methodology used by the model. See [Native model format](../reference/native-model-format.md) for the source structure and binding.

## Using the package

Install the ontology through one of the [supported package formats](../how-to/install/index.md). For project creation, command-line operations, and the modeling workbench, use the [MEMO Architect documentation](https://memoarchitect.com/memo-architect/).

## Repository checks

- Templates and bundled examples are checked for valid declarations and applicable model rules.
- The packed tarball contains content and the manifest only — no executable
  code (see `files:` in `package.json`).
- `src/` holds SysML files only, and each of its folders belongs to one package.
- The one import brings in no body system of the anatomy.
