# Use a source checkout

Use a source checkout when you contribute to MEMO or need to read its definitions alongside your model.
Register the repository's `src/` directory as a library source in your SysML v2 editor.

## 1. Obtain the library source

1. Obtain a local checkout of the [`memo`](https://github.com/memoarchitect/memo) repository.
2. Keep its `src/` directory intact. That directory is the MEMO
source library; `src/ontology/memo_namespaces.sysml` declares its public entry point.

```text
memo/
├── src/
│   └── ontology/memo_namespaces.sysml
└── syside.toml
```

## 2. Include it in your SysML project

Register `src/` as a library source in your editor or project. In SysIDE, the
repository's own `syside.toml` demonstrates the library-side setting:

```toml
include = ["src"]
```

`syside.toml` is specific to SysIDE. To compile with SysML Toolkit
through MEMO Tools, see [Choose a compiler](compilers.md).

For a product model, keep your product source separate and configure the
project so it can resolve the MEMO source directory as a library.

!!! warning "Do not copy MEMO definitions into your device model"

    Reference the library instead of copying its definitions into your packages.
    Copies make upgrades and traceability harder and create duplicate elements.

## 3. Confirm one import

1. Create a scratch file in your model.
2. Add the public import:

```sysml
package import_check {
    private import memo::*;

    part reviewer : User;
}
```

If `User` resolves without an error, your model can use MEMO.

## Pinning

A checkout is pinned by its commit. If several people use the same model, agree on a commit or tag.
Record that revision.
`main` changes between releases, and work on it is not covered by [the 1.x promise](../../reference/stability.md).

For a pinned dependency with a lock file instead, use
[the npm route](npm.md).

## Next

- [Temperature Alarm tutorial](../../tutorials/first-model.md) — build a first model
- [Contributing](../../contributing.md) — if you are changing the library itself
