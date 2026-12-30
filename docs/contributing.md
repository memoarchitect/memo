# Contribute SysML content

This repository is a SysML v2 and KerML library. It contains the ontology,
methodology, rules, viewpoints, templates, and examples. Open it directly in any
conformant SysML v2 editor; `src/` is the library source tree.

For a contribution, begin by identifying the engineering question the change
should make clearer — the reasoning comes before the SysML. Then locate the
smallest existing package that owns that meaning. Reuse an existing MEMO term
when it already expresses the distinction you need; do not introduce a
parallel name for the same concept.

## Test the examples

Keep each example's book in its `dashboards/` folder. When changing a system,
viewpoint or view ID, update the corresponding book links. Run `pnpm test` to
check the packaged examples, then `pnpm tools:build` and `pnpm tools:test` for
the compiler and validation tests.

Local tests use `MEMO_TEST_COMPILER`, then `MEMO_TOOLCHAIN_COMPILER`, then SysIDE. To match CI, set `MEMO_TEST_COMPILER=sysml-toolkit` and
point `MEMO_SYSML_TOOLKIT_WASM` at the extracted WASM package directory.
Shared tests run with the selected compiler.

## Where a change belongs

| You want to… | Put it in… |
|---|---|
| Fix or clarify an existing element, relationship, or rule | `src/`, in the folder of the package that owns it |
| Extend the operational world (actors, use cases, workflows, scenarios, tasks) | `src/architecture/operational/` |
| Extend needs, requirements, risk, cybersecurity, human factors, or V&V | `src/assurance/<discipline>/` |
| Extend architecture semantics (functional, logical, software, deployment, physical) | `src/architecture/<layer>/` |
| Add technology or domain vocabulary that is not true of every project | `src/<extension>/`, with a package folder `packages/extension-<extension>/` and a facade `memo_extension_<extension>` that publicly imports it ([create an extension](ontology/extensions/authoring.md)) |
| Demonstrate using an extension | a focused example under `examples/` whose binding package publicly imports the extension facade |
| Extend UI or interaction definitions | `src/architecture/implementation/ui/` |
| Add a device-specific mode, interface, control, or kind | a project package, **not** the core |
| Add or adjust a workflow, gate, or viewpoint binding | `src/methodology/`, or the `viewpoints/` folder of the package |
| Change or add a starter project | `templates/<template-id>/` and the `templates` map in `memo.manifest.yaml` |
| Demonstrate a modeling pattern | a focused example under `examples/` (see [the examples guide](examples/index.md)) |

Add project-specific vocabulary in project or extension packages. Change the core when the concept is shared across domains and its relationships need common semantics. A change to a public definition must be reviewed for its effect on existing models.

## Design rules that reviews enforce

These are the decisions recorded in the ADRs; changes that contradict one need
a documented modeling rule, not a quiet exception:

1. **Dimensions, not duplicates**:
   never add a per-layer or per-discipline copy of an element, and never add a
   scalar "layer" string.
2. **Construct-specific bases**:
   behaviors are `action def`s, flowing content is an `item def`, domain relationships use the appropriate native `connection def`, `allocation def`, `interface def` or `flow def` — do not force everything into
   `part def`.
3. **Workflow ≠ scenario ≠ occurrence**:
   scenarios select paths; they never restate workflows.
4. **Typed references, never name strings**:
   a reference is a typed `ref`; strings are labels at most.
5. **Namespace-aligned directories, stable public package names, one
   content-bearing leaf package per file, no qualified package declarations,
   one folder of `src/` per published package, and only SysML files
   under `src/`.**

## Validate before you open a pull request

Check the base ontology, extensions and changed examples with a SysML v2 compiler. If you use MEMO Tools for this check, see [Choose a compiler](how-to/install/compilers.md). Run the repository checks from this checkout:

```bash
node --test test/package.test.mjs
node scripts/build-kpar.mjs          # external portability gate
pdm run docs-build                # if you touched docs
```

A new concept additionally needs registration in `src/ontology/memo_namespaces.sysml`, an update to the
[SysML source reference](reference/index.md), and an example that exercises
it.

### Compiler-specific setup

Nothing here is required: use it only with the compiler you chose.

- **SysIDE:** the included
  [`syside.toml`](https://github.com/memoarchitect/memo/blob/main/syside.toml)
  tells it that `src/` is the library source tree, so its editor and
  `syside check` resolve the ontology without further setup.
- **SysML Toolkit:** install its WASM package and set `MEMO_SYSML_TOOLKIT_WASM`
  to the extracted directory. Select it with `MEMO_TOOLCHAIN_COMPILER=sysml-toolkit`.
  CI uses this compiler. See the [SysML Toolkit guide](how-to/install/compilers.md#install-sysml-toolkit).

## Documentation rule

Explain the reasoning before the code — in package header comments and in the
docs. Every public element or relationship must be documented with:

1. the engineering question it answers;
2. a minimal valid usage;
3. source and target direction (for relationships);
4. a worked scenario where practical;
5. its owning package and validation coverage.

## Keep release labels accurate

`versions.yaml` holds the version of every package, and `memo` in it is also the documentation version. See [Versions and releases](reference/versions.md). `docs/release-status.json` records the npm release last verified as published, with the verification date and registry URL. Update that record only after checking publication. Run `node scripts/sync-version.mjs` to update Home, the release index and the pinned npm install command together. `README.md` ships in the npm package, so its install command names `VERSION`. Development documentation must not present an unavailable version as the published npm release.
