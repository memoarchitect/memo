# @memoarchitect/ontology

[Product website](https://memoarchitect.com/memo.html) ·
[Documentation](https://memoarchitect.com/memo/) ·
[npm package](https://www.npmjs.com/package/@memoarchitect/ontology) ·
[Releases](https://github.com/memoarchitect/memo/releases)

MEMO (Medical Engineering Modelling Ontology) is a SysML v2 and KerML library for medical-device systems engineering.
It supports work to ISO 14971, IEC 62304, and ISO/IEC/IEEE 42010.

The rules are native `constraint def` and `requirement def` bodies.
Thus, any conformant SysML v2 tool can read the ontology, and no plug-in is necessary.

## What this repository contains

| Part | Location | npm package |
| --- | --- | --- |
| Ontology, rules, viewpoints, methodology, templates, extensions, and examples | `src/`, `extensions/`, `templates/`, `examples/` | `@memoarchitect/ontology` |
| Compiler integration, rule validator, and `memo` CLI | [`packages/tools/`](packages/tools/) | `@memoarchitect/tools` |

The ontology package contains only SysML content. It contains no JavaScript or TypeScript.
The visual workbench is in a different repository: [memo-architect](https://github.com/memoarchitect/memo-architect).

## Install

```bash
pnpm add --save-exact @memoarchitect/ontology@0.30.1
```

Use an exact version. Names, relationships, and the package layout can change before version 1.0.
Read the [release notes](https://memoarchitect.com/memo/release-notes/) before you change the version.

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

Related documentation: [MEMO Tools](https://memoarchitect.com/memo-tools/) · [MEMO Architect](https://memoarchitect.com/memo-architect/).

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

Step 3 builds the ontology, the default methodology, each extension, and the external AADL library as separate archives.
Then it runs `memo toolchain check` on `src/`, `extensions/`, and `examples/`.
The build fails on a compiler error. It also fails on a validator finding that `validator-exceptions.json` does not cover.
To select the compiler for the tests and match CI, read [Contribute SysML content](https://memoarchitect.com/memo/contributing/).
To select the compiler for `memo`, read the [configuration guide of MEMO Tools](https://memoarchitect.com/memo-tools/reference/configuration/).

To build the documentation site, install MkDocs and then run the docs build:

```bash
python3 -m pip install "zensical==0.1.8"
pnpm run docs:build
```

## Versions and releases

The `VERSION` file sets the version of `@memoarchitect/ontology` and `@memoarchitect/tools`.
After you change `VERSION`, run `pnpm version:sync`.

CI examines each pull request with `sysml-toolkit`.
When a new version arrives on `main`, CI publishes the two packages to npm and creates the Git tag and the GitHub release.

## License

MIT. Refer to [LICENSE](LICENSE).

See [documentation development and rollback](PUBLISHING.md).
