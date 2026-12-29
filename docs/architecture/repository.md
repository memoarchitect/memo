# Repository and Packaging

The repository holds several packages. Each one is a SysML library of its own, and depends only on the packages it uses. [The packages of MEMO](packages.md) explains how the ontology is divided.

| Package on npm | Package on Sysand | Source | Depends on |
| --- | --- | --- | --- |
| `@memoarchitect/ontology` | `memoarchitect/memo-ontology` | `src/` | The 18 packages it brings in |
| `@memoarchitect/core` | `memoarchitect/memo-core` | `packages/core/` | Nothing |
| `@memoarchitect/diagrams` | `memoarchitect/memo-diagrams` | `packages/diagrams/` | core |
| `@memoarchitect/documents` | `memoarchitect/memo-documents` | `packages/documents/` | core |
| `@memoarchitect/standards` | `memoarchitect/memo-standards` | `packages/standards/` | documents |
| `@memoarchitect/operational` | `memoarchitect/memo-operational` | `packages/operational/` | diagrams, documents, standards |
| `@memoarchitect/functional` | `memoarchitect/memo-functional` | `packages/functional/` | operational |
| `@memoarchitect/logical` | `memoarchitect/memo-logical` | `packages/logical/` | functional |
| `@memoarchitect/implementation` | `memoarchitect/memo-implementation` | `packages/implementation/` | logical |
| `@memoarchitect/realization` | `memoarchitect/memo-realization` | `packages/realization/` | implementation |
| `@memoarchitect/architecture` | `memoarchitect/memo-architecture` | `packages/architecture/` | realization |
| `@memoarchitect/requirements` | `memoarchitect/memo-requirements` | `packages/requirements/` | operational |
| `@memoarchitect/risk` | `memoarchitect/memo-risk` | `packages/risk/` | diagrams, documents, standards |
| `@memoarchitect/cybersecurity` | `memoarchitect/memo-cybersecurity` | `packages/cybersecurity/` | implementation, requirements, risk, verification |
| `@memoarchitect/human-factors` | `memoarchitect/memo-human-factors` | `packages/human-factors/` | operational |
| `@memoarchitect/verification` | `memoarchitect/memo-verification` | `packages/verification/` | functional, requirements |
| `@memoarchitect/assurance` | `memoarchitect/memo-assurance` | `packages/assurance/` | architecture, cybersecurity, human-factors |
| `@memoarchitect/extension-anatomy-base` | `memoarchitect/memo-extension-anatomy-base` | `extensions/anatomy_base/` | core |
| `@memoarchitect/methodology-default` | `memoarchitect/memo-methodology-default` | `methodologies/default/` | Ontology |
| `@memoarchitect/extension-anatomy-general` | `memoarchitect/memo-extension-anatomy-general` | `extensions/anatomy_general/` | Anatomy: base |
| `@memoarchitect/extension-anatomy-cardiovascular` | `memoarchitect/memo-extension-anatomy-cardiovascular` | `extensions/anatomy_cardiovascular/` | Anatomy: base, general |
| `@memoarchitect/extension-anatomy-nervous` | `memoarchitect/memo-extension-anatomy-nervous` | `extensions/anatomy_nervous/` | Anatomy: base, general, cardiovascular |
| `@memoarchitect/extension-anatomy-musculoskeletal` | `memoarchitect/memo-extension-anatomy-musculoskeletal` | `extensions/anatomy_musculoskeletal/` | Anatomy: base, general, cardiovascular, nervous |
| `@memoarchitect/extension-anatomy-integumentary` | `memoarchitect/memo-extension-anatomy-integumentary` | `extensions/anatomy_integumentary/` | Anatomy: base, general, cardiovascular, nervous, musculoskeletal |
| `@memoarchitect/extension-anatomy-endocrine` | `memoarchitect/memo-extension-anatomy-endocrine` | `extensions/anatomy_endocrine/` | Anatomy: base, general, cardiovascular, nervous, musculoskeletal |
| `@memoarchitect/extension-anatomy-digestive` | `memoarchitect/memo-extension-anatomy-digestive` | `extensions/anatomy_digestive/` | Anatomy: base, general, cardiovascular, nervous, musculoskeletal, integumentary, endocrine |
| `@memoarchitect/extension-anatomy-respiratory` | `memoarchitect/memo-extension-anatomy-respiratory` | `extensions/anatomy_respiratory/` | Anatomy: base, general, cardiovascular, nervous, musculoskeletal, digestive |
| `@memoarchitect/extension-anatomy-urinary` | `memoarchitect/memo-extension-anatomy-urinary` | `extensions/anatomy_urinary/` | Anatomy: base, general, cardiovascular, nervous, musculoskeletal, endocrine, digestive |
| `@memoarchitect/extension-anatomy-reproductive` | `memoarchitect/memo-extension-anatomy-reproductive` | `extensions/anatomy_reproductive/` | Anatomy: base, general, cardiovascular, nervous, musculoskeletal, integumentary, digestive, urinary |
| `@memoarchitect/extension-anatomy-body-regions` | `memoarchitect/memo-extension-anatomy-body-regions` | `extensions/anatomy_body_regions/` | Anatomy: base, general, cardiovascular, nervous, musculoskeletal, integumentary, endocrine, digestive, respiratory, urinary, reproductive |
| `@memoarchitect/extension-anatomy` | `memoarchitect/memo-extension-anatomy` | `extensions/anatomy/` | All other anatomy packages |
| `@memoarchitect/extension-clinical` | `memoarchitect/memo-extension-clinical` | `extensions/clinical/` | operational, Anatomy: base |
| `@memoarchitect/extension-risk-analysis` | `memoarchitect/memo-extension-risk-analysis` | `extensions/risk_analysis/` | risk |
| `@memoarchitect/tools` | | `packages/tools/` | All of them |

A project lists the packages it uses as dependencies, in `package.json` or in Sysand's `.project.json`. The package manager installs them. MEMO Tools and MEMO Architect read them where they are installed, and copy nothing into the project. If a project has a package from both, the Sysand copy is used, and a warning names both versions if they differ.

A package's `package.json` states its dependencies once. The Sysand archive is built from it.

## Source and packaging

[Source layout](../reference/index.md) owns the source-directory map. The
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
- Generated documents are build outputs and are never scaffolded into `src/`.
