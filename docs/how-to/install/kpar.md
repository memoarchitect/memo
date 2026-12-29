# Install with Sysand

[Sysand](https://docs.sysand.org/) is a package manager for SysML v2 libraries. MEMO publishes its packages on [sysand.com](https://sysand.com), and a Sysand project can use them with any other package there. It needs no Node toolchain.

| Package | Import | Contains |
| --- | --- | --- |
| `memoarchitect/memo-ontology` | `memo::*` | Elements, relationships, rules and viewpoints. It includes the AADL library, unmodified |
| `memoarchitect/memo-methodology-default` | `memo_methodology::*` | The default methodology |
| `memoarchitect/memo-extension-clinical` | `memo_extension_clinical::*` | Clinical procedures |
| `memoarchitect/memo-extension-anatomy` | `memo_extension_anatomy_fma::*` | Human anatomy, from the Foundational Model of Anatomy |
| `memoarchitect/memo-extension-risk-analysis` | `memo_extension_risk_analysis::*` | Risk analysis |

Every package depends on the ontology, and Clinical also depends on Anatomy. Anatomy brings in five packages, one for each body system and one for the types they share. You can add a single one instead: see [Anatomy](../../ontology/extensions/anatomy.md#use-one-body-system). Sysand installs what a package depends on.

## 1. Add the packages

In the folder of your model:

```bash
sysand init
sysand add memoarchitect/memo-ontology
sysand add memoarchitect/memo-methodology-default
```

Sysand lists them in `.project.json`, records the exact versions in `sysand-lock.toml` and installs them in `.sysand/`:

```json
{
  "name": "my-device",
  "version": "0.1.0",
  "usage": [
    { "resource": "pkg:sysand/memoarchitect/memo-ontology", "versionConstraint": "^1.2.0" },
    { "resource": "pkg:sysand/memoarchitect/memo-methodology-default", "versionConstraint": "^1.2.0" }
  ]
}
```

Commit `.project.json` and `sysand-lock.toml`, not `.sysand/`. Another person runs `sysand sync` to install the same versions.

## 2. Use them

From version 1.2.0, MEMO Tools and MEMO Architect read the packages in `.sysand/`: MEMO's, and those of any other publisher. You do not copy them. If a package is also installed from npm, the Sysand copy is used, and a warning names both versions if they differ.

For another modeling environment, follow its instructions for Sysand projects.

```sysml
package import_check {
    private import memo::*;
    private import memo_methodology::*;

    part reviewer : User;
}
```

If `User` resolves, MEMO is available.

## Work offline, or without an index

Each [GitHub release](https://github.com/memoarchitect/memo/releases) has the archives (`.kpar`) attached. A SysML v2 environment that loads archives can read them directly. To build them from a source checkout, with `sysand` on your `PATH`, run:

```bash
node scripts/build-kpar.mjs
```

The script writes each archive below `output/kpar/`. It also checks that every archive resolves with only the archives it depends on.

## Next

- [Temperature Alarm tutorial](../../tutorials/first-model.md) — build a first model
- [SysML source reference](../../reference/index.md) — what the library defines
