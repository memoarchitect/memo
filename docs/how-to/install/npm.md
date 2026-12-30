# Install with npm

The ontology is the npm package `@memoarchitect/ontology`.
It brings in a package for each layer and discipline: see [The packages of MEMO](../../architecture/packages.md).
The default methodology and the anatomy of each body system are packages of their own.
They contain SysML v2 source and no JavaScript to run.

Use this route if your project has a Node toolchain.
You can also use it when you need a dependency pinned to a version.

The command below pins the verified npm release. For changes marked as development in the [release notes](../../release-notes/index.md), use a [source checkout](source.md) of the corresponding branch.

## 1. Add the dependency

```bash
npm install --save-exact @memoarchitect/ontology@1.2.0
```

For pnpm, use `pnpm add`.
For Yarn, use `yarn add`.
The package manager installs the package in `node_modules/@memoarchitect/ontology/`.
That directory contains the SysML source in `src/` and the packaging contract in `memo.manifest.yaml`.

From version 1.2.0, add the other packages your model uses in the same way. [Versions and releases](../../reference/versions.md) lists the version of each one:

| Package | Import | Contains |
| --- | --- | --- |
| `@memoarchitect/ontology` | `memo::*` | Elements, relationships, rules and viewpoints of every layer and discipline, and clinical procedures |
| `@memoarchitect/methodology-default` | `memo_methodology::*` | The default methodology |
| `@memoarchitect/extension-anatomy` | `memo_extension_anatomy_fma::*` | Human anatomy, from the Foundational Model of Anatomy |

Anatomy brings in one package per organ system, and you can add a single one instead: see [Anatomy](../../ontology/extensions/anatomy.md#choose-a-package).

`memo init` lists the ontology and the methodology in a new project. For a project made with an earlier version, run `memo migrate-packages`: it adds the imports and dependencies the model needs.

## 2. Point the modeling environment at it

MEMO Tools and MEMO Architect find the installed packages. Configure any other modeling environment to load the `src` directory of each package in `node_modules/@memoarchitect/`, and `node_modules/@memoarchitect/implementation/externals/` for the AADL library. The `syside.toml` that `memo init` writes lists them.

## 3. Confirm the import resolves

```sysml
package import_check {
    private import memo::*;

    part reviewer : User;
}
```

If the environment resolves `User`, the ontology is available.
If resolution fails, inspect the library path.
The path must point to the package's `src/` directory.

## Pinning

1. Pin the ontology version in `package.json`.
2. Commit the package-manager lock file.

Later releases with the same first number stay backward-compatible; see [What stays the same in 1.x](../../reference/stability.md).

## Next

- [Temperature Alarm tutorial](../../tutorials/first-model.md) — build a first model
- [Repository and packaging](../../architecture/repository.md) — the manifest contract in full
- [MEMO Tools (`packages/tools`)](https://github.com/memoarchitect/memo/tree/main/packages/tools) — optional headless CLI validation (automatically included with `@memoarchitect/architect`)
