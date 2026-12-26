# Install with npm

MEMO ships as one npm package, `@memoarchitect/ontology`.
It contains SysML v2 source, a manifest, and the starter template.
It contains no JavaScript to run.

Use this route if your project has a Node toolchain.
You can also use it when you need a dependency pinned to a version.

The command below pins the verified npm release. For changes marked as development in the [release notes](../../release-notes/index.md), use a [source checkout](source.md) of the corresponding branch.

## 1. Add the dependency

```bash
npm install --save-exact @memoarchitect/ontology@1.0.0
```

For pnpm, use `pnpm add`.
For Yarn, use `yarn add`.
The package manager installs the package in `node_modules/@memoarchitect/ontology/`.
That directory contains the SysML source in `src/` and the packaging contract in `memo.manifest.yaml`.

## 2. Point the modeling environment at it

Configure the modeling environment to load this library directory:

```text
node_modules/@memoarchitect/ontology/src/
```

The npm package also includes `memo.manifest.yaml`. Node-based consumers can
use it to locate the ontology, profile, methodology, templates, and examples:

| Logical package | Contains |
| --- | --- |
| `@memoarchitect/ontology` | The core reusable element, relationship, rule, and viewpoint definitions |
| `@memoarchitect/medical-modeling-profile` | The default modeling profile — the package a medical project usually imports |
| `@memoarchitect/methodology-default` | The default methodology |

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

From 1.0 onward, minor and patch 1.x releases stay backward-compatible; see [What stays the same in 1.x](../../reference/stability.md).

## Next

- [Temperature Alarm tutorial](../../tutorials/first-model.md) — build a first model
- [Repository and packaging](../../architecture/repository.md) — the manifest contract in full
- [MEMO Tools (`packages/tools`)](https://github.com/memoarchitect/memo/tree/main/packages/tools) — optional headless CLI validation (automatically included with `@memoarchitect/architect`)
