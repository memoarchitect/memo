# Contribute SysML content

This repository is a SysML v2 and KerML library. It contains the ontology,
methodology, rules, viewpoints, templates, and examples. Open it directly in any
conformant SysML v2 editor; `src/` is the library source tree.

For a contribution, begin by identifying the engineering question the change
should make clearer — the reasoning comes before the SysML. Then locate the
smallest existing package that owns that meaning. Reuse an existing MEMO term
when it already expresses the distinction you need; do not introduce a
parallel name for the same concept.

## Where a change belongs

| You want to… | Put it in… |
|---|---|
| Fix or clarify an existing element, relationship, or rule | `src/` in the owning package |
| Extend the operational world (actors, use cases, workflows, scenarios, tasks) | `src/architecture/operational/` |
| Extend needs, requirements, risk, cybersecurity, human factors, or V&V | `src/assurance/<discipline>/` |
| Extend architecture semantics (functional, logical, software, deployment, physical) | `src/architecture/<layer>` |
| Add technology or domain vocabulary that is not true of every project | `extensions/<extension>/src`, publicly imported by its facade package `memo_extension_<extension>` |
| Demonstrate using an extension | a focused example under `examples/` whose binding package publicly imports the extension facade |
| Extend UI or interaction definitions | `src/architecture/implementation/ui` |
| Add a device-specific mode, interface, control, or kind | `profile/` or a project package — **not** the core |
| Add or adjust a workflow, gate, or viewpoint binding | `src/methodology/`, `src/viewpoints/`, or `methodologies/` |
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
   and no examples under `src/`.**

## Validate before you open a pull request

Check the SysML with any supported compiler (`<compiler>` below; the
[toolchain reference](https://memoarchitect.com/memo-tools/reference/configuration/)
lists them and what each needs installed):

```bash
node ../memo-tools/packages/tools/lib/bin/memo.js toolchain check --toolchain.validator=<compiler> src
node ../memo-tools/packages/tools/lib/bin/memo.js toolchain check --toolchain.validator=<compiler> examples
node --test test/package.test.mjs
node scripts/build-kpar.mjs          # external portability gate
pdm run docs-build                # if you touched docs
```

A new concept additionally needs: a row in the
registration in `src/memo_namespaces.sysml`, an update to the
[SysML source reference](reference/index.md), and an example that exercises
it.

### Compiler-specific setup

Nothing here is required: use it only with the compiler you chose.

- **SysIDE:** the included
  [`syside.toml`](https://github.com/memoarchitect/memo/blob/main/syside.toml)
  tells it that `src/` is the library source tree, so its editor and
  `syside check` resolve the ontology without further setup.

## Documentation rule

Explain the reasoning before the code — in package header comments and in the
docs. Every public element or relationship must be documented with:

1. the engineering question it answers;
2. a minimal valid usage;
3. source and target direction (for relationships);
4. a worked scenario where practical;
5. its owning package and validation coverage.

## Keep release labels accurate

`VERSION` identifies the source and documentation version. `docs/release-status.json` records the npm release last verified as published, with the verification date and registry URL. Update that record only after checking publication. Run `node scripts/sync-version.mjs` to update Home, the release index and the pinned npm install command together. Development documentation must not present an unavailable version as the published npm release.
