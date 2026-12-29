# @memoarchitect/ontology

[Product website](https://memoarchitect.com/) ·
[Documentation](https://memoarchitect.com/memo/) ·
[npm package](https://www.npmjs.com/package/@memoarchitect/ontology) ·
[Releases](https://github.com/memoarchitect/memo/releases) ·
[Blog](https://memoarchitect.com/blog/) ·
[Community & Discussions](https://memoarchitect.com/community/) ·
[Announcements](https://github.com/memoarchitect/community/discussions/categories/announcements)

**The open System-as-Code engineering ontology for regulated medical devices.**

MEMO (Medical Engineering Modeling Ontology) puts system architecture at the center of safety and Design History File (DHF) assurance — giving clinical, human factors, systems, software, hardware, cybersecurity, and RA/QA teams one typed, computable vocabulary across **ISO 14971**, **IEC 62304**, **IEC 62366**, **IEC 81001-5-1 / FDA cybersecurity**, and **ISO/IEC/IEEE 42010**.

Built on open **SysML v2** under the hood, every rule is a native `constraint def` or `requirement def` body — portable across conformant SysML v2 tools, distributed on both npm and Sysand (`.kpar`), and ready to act as **a compiler for your assurance stack**.

## What this repository contains

| Part | Location | npm package |
| --- | --- | --- |
| Ontology, rules, viewpoints, templates and examples | `src/`, `templates/`, `examples/` | `@memoarchitect/ontology` |
| Default methodology | `methodologies/default/` | `@memoarchitect/methodology-default` |
| All of human anatomy (FMA) | `extensions/anatomy/` | `@memoarchitect/extension-anatomy` |
| Shared anatomy types | `extensions/anatomy_general/` | `@memoarchitect/extension-anatomy-general` |
| Cardiovascular anatomy | `extensions/anatomy_cardiovascular/` | `@memoarchitect/extension-anatomy-cardiovascular` |
| Nervous system anatomy | `extensions/anatomy_nervous/` | `@memoarchitect/extension-anatomy-nervous` |
| Musculoskeletal anatomy | `extensions/anatomy_musculoskeletal/` | `@memoarchitect/extension-anatomy-musculoskeletal` |
| Skin and integument | `extensions/anatomy_integumentary/` | `@memoarchitect/extension-anatomy-integumentary` |
| Endocrine anatomy | `extensions/anatomy_endocrine/` | `@memoarchitect/extension-anatomy-endocrine` |
| Digestive anatomy | `extensions/anatomy_digestive/` | `@memoarchitect/extension-anatomy-digestive` |
| Respiratory anatomy | `extensions/anatomy_respiratory/` | `@memoarchitect/extension-anatomy-respiratory` |
| Urinary anatomy | `extensions/anatomy_urinary/` | `@memoarchitect/extension-anatomy-urinary` |
| Reproductive anatomy | `extensions/anatomy_reproductive/` | `@memoarchitect/extension-anatomy-reproductive` |
| Body regions | `extensions/anatomy_body_regions/` | `@memoarchitect/extension-anatomy-body-regions` |
| Clinical procedures | `extensions/clinical/` | `@memoarchitect/extension-clinical` |
| Risk analysis | `extensions/risk_analysis/` | `@memoarchitect/extension-risk-analysis` |
| Compiler integration, rule validator, and `memo` CLI | [`packages/tools/`](packages/tools/) | `@memoarchitect/tools` |

The ontology package contains only SysML content. It contains no JavaScript or TypeScript.
The visual workbench is in a different repository: [memo-architect](https://github.com/memoarchitect/memo-architect).

## Install

```bash
npm install --save-exact @memoarchitect/ontology@1.2.1
```

**MEMO 1.0.0** follows [Semantic Versioning](https://semver.org/): models written against `1.0.0` remain compatible across `1.x`. Read the [1.0.0 release notes](https://memoarchitect.com/memo/release-notes/1.0.0/) and [stability guarantee](https://memoarchitect.com/memo/reference/stability/).

## Documentation

The documentation site has the full information. This README does not repeat it.

| To do this | Read this page |
| --- | --- |
| Learn why MEMO exists and what it is | [Why MEMO](https://memoarchitect.com/memo/why/) · [What is MEMO](https://memoarchitect.com/memo/what/) |
| Make your first model | [Getting started](https://memoarchitect.com/memo/getting-started/) |
| Choose elements and relationships | [The ontology](https://memoarchitect.com/memo/ontology/) |
| Add domain or technology vocabulary | [Extensions](https://memoarchitect.com/memo/ontology/extensions/) |
| Find a package in `src/` | [Source layout](https://memoarchitect.com/memo/reference/) |
| Write the project files | [Native model format](https://memoarchitect.com/memo/reference/native-model-format/) |
| See one concept in a small model, and read its book in Architect | [Examples](https://memoarchitect.com/memo/examples/) |
| Change the ontology | [Contribute SysML content](https://memoarchitect.com/memo/contributing/) |

The site source is in [`docs/`](docs/). GitHub Pages publishes it from `main`.

Two repositories contain complete models:

- [memo-gpca-example](https://github.com/memoarchitect/memo-gpca-example): the GPCA infusion pump reference model.
- [memo-surgical-robotics-example](https://github.com/memoarchitect/memo-surgical-robotics-example): a surgical robotic system and the robot cell product family.

Related documentation: [MEMO Architect](https://memoarchitect.com/memo-architect/) · [CLI Reference](https://memoarchitect.com/memo-architect/cli/commands/) · [Features & Capabilities](https://memoarchitect.com/memo-architect/features-capabilities/).

## Build and test

You need Node.js 26 or later, pnpm, and [`sysand`](https://docs.sysand.org/) on `PATH`.

1. Install the dependencies:

   ```bash
   pnpm install
   ```

2. Build MEMO Tools. The build script uses its `memo` CLI:

   ```bash
   pnpm run tools:build
   ```

3. Build the `.kpar` archives and run the portability gate:

   ```bash
   pnpm run build
   ```

4. Run the package tests:

   ```bash
   pnpm test
   ```

Step 3 builds one archive for each package: the ontology, the default methodology, and each extension.
Then it runs `memo toolchain check` on `src/`, `extensions/`, and `examples/`.
The build fails on a compiler error. It also fails on a validator finding that `validator-exceptions.json` does not cover.
To select the compiler for the tests and match CI, read [Contribute SysML content](https://memoarchitect.com/memo/contributing/).
To select the compiler for `memo`, read [Choose a compiler](docs/how-to/install/compilers.md).

To build the documentation site, install Zensical and then run the docs build:

```bash
python3 -m pip install "zensical==0.1.8"
pnpm run docs:build
```

## Third-party content

MEMO includes the [SysML v2 Library for AADL](https://github.com/Systems-Modeling/SysML-v2-AADL-Release) in `externals/sysmlv2-aadl/`, by Jerome Hugues (Galois Inc.), Joe Seibel and Lutz Wrage (CMU/SEI) and Pierre Dissaux (Ellidiss), of the OMG Real-Time, Embedded, and Safety-Critical Systems Working Group.
Its SysML files are unmodified copies, licensed under [CC BY-ND 4.0](https://creativecommons.org/licenses/by-nd/4.0/). The [notice](https://github.com/memoarchitect/memo/blob/main/externals/sysmlv2-aadl/NOTICE.md) names the exact version.

MEMO's `MemoConstrainedOccurrence` is adapted from `ConstrainedOccurrence` in the [SYSMOD library for SysML v2](https://github.com/MBSE4U/sysmod-sysmlv2) by Tim Weilkiens, MBSE4U, licensed under the [Apache License 2.0](https://www.apache.org/licenses/LICENSE-2.0) (`LICENSES/Apache-2.0.txt`).
MEMO changed it: it was renamed and made abstract, and its documentation was replaced.

The authors do not endorse MEMO.

## Versions and releases

The `VERSION` file sets the version of all the packages.
After you change `VERSION`, run `pnpm version:sync`.

CI examines each pull request with `sysml-toolkit`.
When a new version arrives on `main`, CI publishes the packages to npm and Sysand and creates the Git tag and the GitHub release.

## License

MIT. Refer to [LICENSE](LICENSE).

See [documentation development and rollback](PUBLISHING.md).
