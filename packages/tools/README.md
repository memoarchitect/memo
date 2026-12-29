<p align="center">
  <strong>MEMO Tools</strong><br>
  <em>A compiler for your medical-device assurance stack</em>
</p>

<p align="center">
  Compile your Git-versioned medical-device architecture model (SysML v2 under the hood),
  compute typed traceability, and enforce ISO 14971, IEC 62304, IEC 62366, and FDA cybersecurity
  closure rules locally or in CI with <code>memo validate</code>.
</p>

<p align="center">
  <code>@memoarchitect/tools 1.2.0</code> &middot; MIT &middot; System-as-Code MBSE &middot; ISO 14971 &middot; IEC 62304 &middot; IEC 62366 &middot; ISO/IEC/IEEE 42010
</p>

<p align="center">
  <a href="https://memoarchitect.com/memo/">Documentation</a> &middot;
  <a href="https://memoarchitect.com/memo-architect/cli/commands/">CLI Reference</a> &middot;
  <a href="https://github.com/memoarchitect/memo/tree/main/packages/tools">GitHub repository</a> &middot;
  <a href="https://www.npmjs.com/package/@memoarchitect/tools">npm package</a> &middot;
  <a href="https://memoarchitect.com/community/">Community</a>
</p>

---

> **1.0.0 Stable Release (SemVer).** CLI commands, compiled JSON schemas, and validation rules remain backwards-compatible across `1.x`. Pin an exact version for reproducible regulatory CI builds.

## What this package is

`@memoarchitect/tools` checks a model, and does nothing else:

- **Is it valid SysML v2?** `memo compile` runs the selected SysML compiler.
- **Does it follow MEMO's rules?** `memo validate` builds MEMO's semantic model
  from the compiled model and evaluates the ontology's rules over it, with
  completeness and the standards clauses the model claims.

It is a CLI for CI and scripts, and the library behind it: the compiler
integration, the semantic model, rule evaluation and the standards report.

Everything else a person does with a model is
[MEMO Architect](https://www.npmjs.com/package/@memoarchitect/architect),
which adds its commands to `memo` when it is installed beside this package: creating a project, the workbench and the viewer, authoring,
import and export, packaging (`pack`, `publish`), evaluating calculations, the
design history file and its documents, and the AI tools.

| Package | What it is |
|---|---|
| [`@memoarchitect/ontology`](https://www.npmjs.com/package/@memoarchitect/ontology) | The ontology, as SysML v2 libraries. The methodology and each extension are packages beside it |
| **`@memoarchitect/tools`** | **Compile and validate, and the `memo` CLI: this package** |
| [`@memoarchitect/architect`](https://www.npmjs.com/package/@memoarchitect/architect) | The workbench, the viewer and the other `memo` commands |

The three share a `MAJOR.MINOR` line, and each pins the one before it at an
exact version.

## Install

Requires Node.js 26 or later.

```bash
npm install --save-dev --save-exact @memoarchitect/tools@1.2.0
```

`memo` needs a SysML v2 compiler. Which ones are supported, and how to install
each, is in [Compilers](https://memoarchitect.com/memo/how-to/install/compilers/).

## The `memo` CLI

```bash
memo compile .                    # is the model valid SysML? (no MEMO rules)
memo validate .                   # MEMO's rules, and how complete the model is
memo validate . --format junit --output validation.xml
memo validate --rules             # the rules in effect
memo validate --standards         # clause coverage of the standards the model claims
memo toolchain check model/       # the compiler over files that are not a project
memo compile --probe              # which compiler is used, and its version
```

`memo --help` and `memo <command> --help` list every option. Any setting under
`toolchain` can also be given as a flag for one run, without editing the
project, for example `--toolchain.compiler <name>`.

## View identity and workspaces

`deriveModelViews` returns the view IDs and viewpoint bindings that Architect can select for a book. `computeWorkspaceMembership` resolves project classifiers against model definitions and recognizes ontology view definitions separately from element kinds. Book selections belong to Architect and have no effect on validation scope.

## Library

```ts
import { loadProjectModel, validateModel } from '@memoarchitect/tools';
```

`@memoarchitect/tools/browser` is the part that runs in a browser (the semantic
model's types and the readings of it that need no file system), and
`@memoarchitect/tools/testing` compiles SysML text in a test. The exported API
is pre-stable; pin an exact version when you build on it.
The [documentation](https://memoarchitect.com/memo-tools/) covers
configuration, CI and the library.

## Develop

Tools lives in `packages/tools/` in the ontology repository. From its root, run

```bash
pnpm install
pnpm tools:build
pnpm tools:test
```

Local tests use `MEMO_TEST_COMPILER`, then `MEMO_TOOLCHAIN_COMPILER`, then SysIDE. To match CI, set `MEMO_TEST_COMPILER=sysml-toolkit` and
point `MEMO_SYSML_TOOLKIT_WASM` at the extracted WASM package directory.
Shared tests run with the selected compiler.
The suite stops during setup if the selected compiler is unavailable.

## Third-party content

MEMO Tools includes the quantity and unit libraries (ISQ and SI) and the graphical grammar of the [SysML v2 Release](https://github.com/Systems-Modeling/SysML-v2-Release).
They are unmodified copies, licensed under the [Eclipse Public License 2.0](https://www.eclipse.org/legal/epl-2.0/). `NOTICE.md` names the exact version.
The authors do not endorse MEMO.

## License

MIT © 2026 memoarchitect
