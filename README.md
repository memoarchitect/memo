# @memoarchitect/ontology

[Product website](https://memoarchitect.com/memo.html) ·
[Documentation](https://memoarchitect.com/memo/) ·
[GitHub repository](https://github.com/memoarchitect/memo) ·
[npm package](https://www.npmjs.com/package/@memoarchitect/ontology)

> **0.15.0 is an experimental release.** It adds support for the OpenSysML compiler alongside SysIDE; the OpenSysML path is new and has had less use. The next version will be more stable. Pin an exact version.

**MEMO — Medical Engineering Modelling Ontology** — the pure SysML v2 content layer.

A standalone, tool-portable SysML v2 / KerML ontology for medical-device architecture
per **ISO 14971**, **IEC 62304**, and **ISO/IEC/IEEE 42010**. Consistency rules ship as
native `constraint def` / `requirement def` bodies (no engine plug-ins), so the ontology
is portable *content* consumable by any conformant SysML v2 tool — SysIDE, SysON, or
[`sysand`](https://docs.sysand.org/).

The published package contains **no JavaScript, TypeScript, or engine code**. The MEMO
engine and CLI live in `memo-tools`; the web app lives in `memo-architect`.

## Current package state

`@memoarchitect/ontology` is an independently installable npm package. Consumers
pin an exact release; the package has no repository or runtime dependency on Memo
Tools or Memo Architect.

```bash
pnpm add @memoarchitect/ontology@0.26.2
```

> **Pre-1.0 notice:** ontology names, relationships, and package layout may
> change before 1.0. Use the exact npm version above or a
> [tagged release](https://github.com/memoarchitect/memo/releases) rather than
> tracking `main` for reproducible project work.

For coordinated development, the private `memo-meta` workspace checks out
Ontology, Tools, and Architect as sibling repositories and links this package
into its dependants with meta-only pnpm overrides.

`VERSION` is the sole release-version source for this repository. Run
`pnpm version:sync` after changing it; CI rejects unsynchronized manifests and
automatically creates the matching `v<version>` tag when the change reaches
`main`.

## Documentation

Start with the [published documentation](https://memoarchitect.com/memo/) to learn
MEMO's layer model, choose
elements and relationships, and follow the GPCA pump example. The reference
section describes packages, source layout, and maintenance. Its source starts at
[`docs/index.md`](docs/index.md).

The examples in this repository are focused: each explains one MEMO concept.
Complete, end-to-end models live in their own repositories:

- [memo-gpca-example](https://github.com/memoarchitect/memo-gpca-example):
  the GPCA infusion pump reference model and its methodology.
- [memo-surgical-robotics-example](https://github.com/memoarchitect/memo-surgical-robotics-example):
  a full surgical robotic system and the robot cell product family.

Build the site with:

```bash
python3 -m pip install "mkdocs>=1.6" "mkdocs-material>=9.5" "pymdown-extensions>=10.0"
pnpm run docs:build
```

Related products: [MEMO Tools documentation](https://memoarchitect.com/memo-tools/)
and [repository](https://github.com/memoarchitect/memo-tools) ·
[MEMO Architect documentation](https://memoarchitect.com/memo-architect/)
and [repository](https://github.com/memoarchitect/memo-architect).

## Layout

The package exposes three logical MEMO packages through `memo.manifest.yaml`.
The manifest maps package identifiers to package subpaths.

```
memo.manifest.yaml           logical package, init, and example map
ontology/                    @memoarchitect/ontology descriptor
profile/                     @memoarchitect/medical-modeling-profile
methodologies/default/       @memoarchitect/methodology-default descriptor
templates/                   the empty project skeleton memo-architect init copies
examples/                    focused examples, one MEMO concept each
src/                         all reusable .sysml content (namespace = directory)
  memo_namespaces.sysml          public memo-architect import and nested namespace map
  core/                          common/ enumerations/ relationships/
                                 dimensions/ semantics/ + stdlib/* (KerML wrapper)
  architecture/                  operational/ functional/ logical/ implementation/ realization/
  assurance/                     requirements/ safety_risk/ cybersecurity/ human_factors/ verification_validation/
  compliance/                    artifacts/ change/ document_views/ postmarket/ iso14971/
  viewpoints/                    reusable viewpoint and view definitions
  rules/                         closure/ coverage/ crosslayer/ lifecycle/ quantitative/ (native constraint defs)
  artifacts/                     artifact kinds (memo::artifacts)
  methodology/                   default methodology
extensions/                      reusable ontology packages that specialize the base
                                 (aadl/ clinical/ cloud/ container/ messaging/ ros/ template/),
                                 selected by a methodology or a project binding
```

## Build / verify

Requires [`sysand`](https://docs.sysand.org/) on `PATH`.

```bash
pnpm run build        # or: node scripts/build-kpar.mjs
```

Builds transient SysAnd projects for the core ontology and methodology into `.kpar`
archives and fails on any external-parser error. The transient project descriptors and
build products are not included in the npm package.

```bash
pnpm test             # manifest/layout tests + npm pack content gate
npm pack              # produces the single @memoarchitect/ontology content tarball
```

## License

MIT
