# Repository and Packaging

One npm package — `@memoarchitect/ontology` — carries all MEMO content. The root manifest declares four *logical* packages as subpaths.
These package names remain stable for projects even if the directories change.

## Source and packaging

[Source layout](../reference/index.md) owns the source-directory map. The
manifest locates the logical packages, initialization template, examples and
optional extensions carried by the npm package.

## The manifest

`memo.manifest.yaml` records the library subpaths, templates, examples and extensions consumed by the tools:

```yaml
--8<-- "memo.manifest.yaml"
```

The manifest maps each logical package name to its subpath. Native imports and the model's `ModelMethodBinding` select the definitions and methodology used by the model. See [Native model format](../reference/native-model-format.md) for the source structure and binding.

## Using the package

Install the ontology through one of the [supported package formats](../how-to/install/index.md). For project creation and command-line operations, use the [MEMO Tools documentation](https://memoarchitect.com/memo-tools/). For the modeling application, use the [MEMO Architect documentation](https://memoarchitect.com/memo-architect/).

## Repository checks

- Templates and bundled examples are checked for valid declarations and applicable model rules.
- The packed tarball contains content and the manifest only — no executable
  code (see `files:` in `package.json`).
- Generated documents are build outputs and are never scaffolded into `src/`.
