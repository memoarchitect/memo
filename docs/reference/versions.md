# Versions and releases

MEMO is a set of packages. Each package has its own version, and a release publishes only the packages that changed. The version of `ontology` is the MEMO version.

## The packages of this release

<!-- versions:start -->

MEMO 1.2.2 is this set of packages. Each is `@memoarchitect/<package>` on npm and `memoarchitect/memo-<package>` on Sysand.

| Package | Version |
| --- | --- |
| `ontology` | 1.2.2 |
| `architecture` | New, comes with the next release |
| `assurance` | New, comes with the next release |
| `core` | New, comes with the next release |
| `cybersecurity` | New, comes with the next release |
| `diagrams` | New, comes with the next release |
| `documents` | New, comes with the next release |
| `extension-anatomy` | 1.2.2 |
| `extension-anatomy-base` | New, comes with the next release |
| `extension-anatomy-body-regions` | 1.2.2 |
| `extension-anatomy-cardiovascular` | 1.2.2 |
| `extension-anatomy-digestive` | 1.2.2 |
| `extension-anatomy-endocrine` | 1.2.2 |
| `extension-anatomy-general` | 1.2.2 |
| `extension-anatomy-integumentary` | 1.2.2 |
| `extension-anatomy-musculoskeletal` | 1.2.2 |
| `extension-anatomy-nervous` | 1.2.2 |
| `extension-anatomy-reproductive` | 1.2.2 |
| `extension-anatomy-respiratory` | 1.2.2 |
| `extension-anatomy-urinary` | 1.2.2 |
| `extension-clinical` | 1.2.2 |
| `functional` | New, comes with the next release |
| `human-factors` | New, comes with the next release |
| `implementation` | New, comes with the next release |
| `logical` | New, comes with the next release |
| `methodology-default` | 1.2.2 |
| `operational` | New, comes with the next release |
| `realization` | New, comes with the next release |
| `requirements` | New, comes with the next release |
| `risk` | New, comes with the next release |
| `standards` | New, comes with the next release |
| `tools` | 1.2.2 |
| `verification` | New, comes with the next release |

<!-- versions:end -->

This table is generated from [`versions.yaml`](https://github.com/memoarchitect/memo/blob/main/versions.yaml), the one file that holds every version.

## What a number means

Take `2.3.1` as an example.

| Number | Raised when | What your project notices |
| --- | --- | --- |
| First, `2` | A valid model can fail: a type was removed or renamed, a warning became an error, or an attribute became required | You run `memo upgrade`, which changes your project to fit |
| Second, `3` | Findings or documents can differ: a new type, a new rule at the severity of a warning, a corrected rule, a changed template or a new edition of a standard. Packages can also be added or divided | You review the new findings and documents |
| Third, `1` | A correction that changes neither, such as a description | Nothing |

**A third-number release holds corrections only.** Three changes wait for the next second number: a new package, a package that is divided, and a definition that moves from one package to another. CI compares each package with its published version and refuses a smaller change note. MEMO 1.2.1 did not follow this rule: it divided the anatomy into packages.

**The first number is the same for every package.** A breaking change in one package moves all of them to the next first number together, so packages with the same first number work together. The second and third numbers count for each package on its own.

A release is tested as one set. The table above is that set. For an earlier release, `versions.yaml` at its tag, for example `v2.0.0`, has the set, and the [release notes](../release-notes/index.md) list what changed. A project under design control uses the versions of one set.

MEMO Architect has versions of its own. Its release notes name the MEMO versions it works with.

## Install and update

Install the MEMO version you want and the packages your model uses:

```bash
npm install @memoarchitect/ontology @memoarchitect/methodology-default
```

npm and Sysand choose versions that fit together. [Install with npm](../how-to/install/npm.md) and [install with Sysand](../how-to/install/kpar.md) have the details. Commit the lock file of your package manager, because it records every version you built with.

To update, install the newer versions, then run `memo validate` and compare the findings and the generated documents before you commit.

### Every version brings its script

A MEMO version that needs a change in existing projects brings a script that makes the change. One command moves a project and runs the scripts:

```bash
memo upgrade
```

It runs the scripts of all versions in between, oldest first, so a project can skip versions. It names every change it makes. Commit your work before you run it, then review the changes and run `memo validate`. `memo upgrade` is a command of MEMO Architect. Without Architect, install the newer packages and run `memo migrate`. `memo migrate --dry-run` lists the changes and makes none.

MEMO Architect always uses the ontology it comes with, because its pages build on it. When a project lists another version, Architect says so and names `memo upgrade --sync-only`, which moves the project to the versions that this Architect uses. `memo` of MEMO Tools on its own uses the version that the project lists.

## How a release is made

1. A pull request that changes a package adds a change note in [`changes`](https://github.com/memoarchitect/memo/tree/main/changes). The note names the package, says how large the change is, and says what a project notices.
2. CI compares each package with its published version. It fails when a changed package has no note, or when the note says less than the change is. A breaking change also needs its script.
3. After each merge, a workflow updates one draft pull request, the release. It raises the versions in `versions.yaml`, moves new packages there from `new` to `packages`, and writes the release notes.
4. The release pull request lists every package that changes and marks the new ones. The release owner marks it as ready, which starts the tests, and merges it. That is the approval of the release.
5. CI publishes the changed packages to npm and Sysand, each after the ones it depends on. It tags each one, for example `extension-clinical@1.3.0`, and the MEMO version, for example `v1.3.0`.

There is no schedule. A correction or an addition is released when it is ready. A breaking change waits for the next first number.

## Older versions

A published version is never changed or removed. A version with a fault is marked as deprecated on npm, with the reason, and a new version replaces it.

Corrections go to the newest version. After a new first number, the one before it still gets corrections for wrong findings, wrong documents and security, because its users cannot take them without the breaking change. That ends when the next first number comes out.

[What stays the same in 2.x](stability.md) lists what the promise covers.
