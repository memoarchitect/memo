# Installing MEMO

MEMO is content — SysML v2 source — so "installing" it means making that source
resolvable from your model. There are three ways to do that, and they suit
different situations.

[Check the prerequisites](prerequisites.md) before choosing an installation
route. The requirements differ for using MEMO and building the repository.

| Route | Use it when | Guide |
| --- | --- | --- |
| **npm package** | A Node-based project or modeling tool can resolve library source from `node_modules` | [Install with npm](npm.md) |
| **Sysand package** | Your project uses Sysand, or has no Node toolchain | [Install with Sysand](kpar.md) |
| **Source checkout** | You are contributing to MEMO, or you want to read and modify the library alongside your model | [Use a source checkout](source.md) |

After the library is registered with the modeling environment, use the same public import for each route:

```sysml
private import memo::*;
```

The default methodology and each extension are packages of their own. Install and import the ones your model uses.

## Which should I choose?

- **Using a Node-based project?** Use npm and configure the modeling
  environment to load `node_modules/@memoarchitect/ontology/src/`.
- **Using Sysand?** Add the packages with `sysand add`. MEMO Tools and MEMO
  Architect read them where Sysand installs them.
- **Evaluating or contributing?** Use a source checkout so you can read the
  definitions while you model against them.

## Confirm it worked

Whichever route you took, the check is the same. Create a scratch file:

```sysml
package import_check {
    private import memo::*;

    part reviewer : User;
}
```

If `User` resolves without an error, your model can use MEMO. Continue to the
[First-model setup](../../tutorials/first-model-setup.md), which assumes the
library resolves.

## Versioning

From 1.0 onward, minor and patch 1.x releases stay backward-compatible; see
[What stays the same in 1.x](../../reference/stability.md). Pin the version used for the build.
With npm, retain the package version in the package-manager lock file.
With Sysand, retain `sysand-lock.toml`.
With a source checkout, record the commit. See
[Repository and packaging](../../architecture/repository.md).
