# Repository and Packaging

The repository holds several packages. Each one is a SysML library of its own, and depends only on the packages it uses.

| Package on npm | Package on Sysand | Source | Depends on |
| --- | --- | --- | --- |
| `@memoarchitect/ontology` | `memoarchitect/memo-ontology` | `src/` | Nothing |
| `@memoarchitect/methodology-default` | `memoarchitect/memo-methodology-default` | `methodologies/default/` | Ontology |
| `@memoarchitect/extension-anatomy` | `memoarchitect/memo-extension-anatomy` | `extensions/anatomy/` | Ontology |
| `@memoarchitect/extension-clinical` | `memoarchitect/memo-extension-clinical` | `extensions/clinical/` | Ontology, Anatomy |
| `@memoarchitect/extension-risk-analysis` | `memoarchitect/memo-extension-risk-analysis` | `extensions/risk_analysis/` | Ontology |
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
