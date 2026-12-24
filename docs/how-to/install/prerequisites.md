# Prerequisites

MEMO is SysML v2 source. What you need depends on how you use it.

## Use MEMO in a model

| Installation route | Required |
| --- | --- |
| npm package | Node.js 26 or later and npm, pnpm, or Yarn |
| `.kpar` archive | A SysML v2 environment that can load KerML package archives |
| Source checkout | Git and a SysML v2 environment configured to read `src/` |

SysIDE, OpenSysML, SysML Toolkit, SysON, and `sysand` are examples of SysML v2
tools. MEMO does not require one specific modeling environment.

MEMO Tools and MEMO Architect compile a model with one of three supported compilers:

| Compiler | Setting | Installation |
| --- | --- | --- |
| [SysIDE Pro](compilers.md#install-syside-pro) | `syside` | Commercial; installed separately |
| [OpenSysML](compilers.md#install-opensysml) | `opensysml` | Open source; installed with MEMO Tools |
| [SysML Toolkit](compilers.md#install-sysml-toolkit) | `sysml-toolkit` | Open source; installed separately |

[Choose a compiler](compilers.md) gives the default order, the settings and the installation steps.

After installation, the environment must resolve this import:

```sysml
private import memo::*;
```

## Build or contribute to MEMO

Building the ontology repository has additional requirements.

| Task | Required |
| --- | --- |
| Install repository dependencies | Node.js 26 or later and pnpm 9.15 |
| Build and validate `.kpar` archives | [`sysand`](https://docs.sysand.org/) available on `PATH` |
| Build this documentation | Python 3.12 and PDM; dependencies are declared in `pyproject.toml` and pinned in `pdm.lock` |

From the ontology repository, install the pinned documentation environment and build the site:

```bash
pdm install
pdm run docs-build
```

Use `pdm run docs-serve` for a local preview. These commands use the repository's Python selection and documentation dependencies.

`sysand` is a repository build dependency. It is not required when a project
uses the npm package, a prebuilt `.kpar`, or the source through another
conformant SysML v2 environment.

Continue with the installation route that matches your project:

- [npm package](npm.md)
- [`.kpar` archive](kpar.md)
- [Source checkout](source.md)
