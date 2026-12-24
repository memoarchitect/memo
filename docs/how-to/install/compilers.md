# Choose a compiler

MEMO Tools and MEMO Architect use an external SysML v2 compiler to check a model and to read it. They support three compilers. The model files are the same for each of them.

| Compiler | Setting | Licence | Installation | Runs as |
| --- | --- | --- | --- | --- |
| [SysML Toolkit](https://github.com/Open-MBEE/sysml-toolkit) | `sysml-toolkit` | Open source | Separate | WebAssembly inside Node.js |
| [SysIDE Pro](https://sensmetry.com/syside/) | `syside` | Commercial | Separate | The `syside` command and its Python package |
| [OpenSysML](https://github.com/Open-MBEE/OpenSysML) | `opensysml` | Open source | With MEMO Tools | A local service that MEMO starts |

To write the model in an editor, use any SysML v2 environment. That choice is independent of the compiler named here.

## The default

When no setting names a compiler, MEMO uses the first one that it finds in this order:

1. SysML Toolkit
2. SysIDE Pro
3. OpenSysML

OpenSysML is installed with MEMO Tools, so a new installation can compile a model without more setup.

For a project that several people use, name the compiler in the project. Then every person and every automated check uses the same one.

## Select a compiler

A project states its compiler in its checked-in settings file, `memo.package.yaml` or `memo.tools.yaml`:

```yaml
toolchain:
  compiler: sysml-toolkit
```

The first of these that names a compiler decides:

| Order | Where | Applies to |
| --- | --- | --- |
| 1 | `--toolchain.compiler <name>` on the command | One command |
| 2 | `MEMO_TOOLCHAIN_COMPILER` | One shell or process |
| 3 | The project's settings file | Everyone on the project |
| 4 | Your own settings file, `~/.config/memo/settings.yaml` | Your projects that name no compiler |
| 5 | The default order | Everything else |

MEMO Architect writes the two files:

```bash
memo-architect config set compiler sysml-toolkit --project   # the project's file
memo-architect config set compiler sysml-toolkit             # your own file
memo-architect config get                                    # which layer decided
```

MEMO Tools reads these settings and does not write them. To see the compilers that MEMO finds on your computer, run:

```bash
memo compile --probe
```

## Install SysML Toolkit

SysML Toolkit runs inside Node.js. It needs no Python, no service and no licence key. It is published as a release archive on GitHub and not on the public npm registry. MEMO is tested with version 0.13.1.

To install it in one project:

```bash
npm install --save-dev https://github.com/Open-MBEE/sysml-toolkit/releases/download/v0.13.1/sysml-wasm-0.13.1.tgz
```

MEMO finds it in `node_modules`. No setting is necessary.

To install it once for all projects, extract the archive and give MEMO its `package` directory.

=== "macOS and Linux"

    ```bash
    mkdir -p "$HOME/.local/share/sysml-wasm"
    curl -fsSL https://github.com/Open-MBEE/sysml-toolkit/releases/download/v0.13.1/sysml-wasm-0.13.1.tgz \
      | tar -xz -C "$HOME/.local/share/sysml-wasm"
    memo-architect config set sysml-toolkit.wasm "$HOME/.local/share/sysml-wasm/package"
    ```

=== "Windows (PowerShell)"

    ```powershell
    $dest = Join-Path $env:LOCALAPPDATA "sysml-wasm"
    New-Item -ItemType Directory -Force -Path $dest | Out-Null
    $archive = Join-Path $env:TEMP "sysml-wasm-0.13.1.tgz"
    Invoke-WebRequest -Uri "https://github.com/Open-MBEE/sysml-toolkit/releases/download/v0.13.1/sysml-wasm-0.13.1.tgz" -OutFile $archive
    tar -xzf $archive -C $dest
    memo-architect config set sysml-toolkit.wasm (Join-Path $dest "package")
    ```

Without MEMO Architect, set `MEMO_SYSML_TOOLKIT_WASM` to the same directory.

## Install SysIDE Pro

SysIDE Pro is a commercial product of Sensmetry. MEMO does not install it. SysIDE 1.0 requires 64-bit Python 3.12.4 or later and a licence key. Sensmetry's installation guide gives the address of its package index.

```bash
uv auth login <index-url> --username license
uv tool install syside --index syside=<index-url>
uv tool update-shell
```

SysIDE reads the licence key itself. Keep the key outside the repository, in a file that only you can read, and name that file in `SYSIDE_LICENSE_KEY_FILE`.

MEMO uses the `syside` command to check the model and SysIDE's Python package to read it. It looks for that Python in the active virtual environment, then in `.syside-venv`, `.venv` or `venv` in the project and up to three directories above it, then in `~/.venvs/syside`, then where `uv tool install` puts it, and then on `PATH`. If yours is in another place, name the interpreter:

```bash
memo-architect config set syside.python /path/to/venv/bin/python
```

`MEMO_SYSIDE_PYTHON` does the same for one shell.

Options for the check are in the project's settings file:

```yaml
toolchain:
  compiler: syside
  syside:
    configFile: ./syside.toml
    warningsAsErrors: true
    diagnose: project      # all, project, external or none
```

## Install OpenSysML

OpenSysML is installed with `@memoarchitect/tools`. npm also installs the package that holds the service for your operating system and processor. MEMO starts the service when it needs it.

These settings are for an unusual installation:

| Setting | Variable | Value |
| --- | --- | --- |
| `opensysml.binary` | `OPENSYSML_BINARY` | The service executable to start |
| `opensysml.service` | `OPENSYSML_SERVICE` | The address of a service that is already running |

## If the compiler is not found

| Symptom | Check |
| --- | --- |
| `sysml-toolkit` is unavailable | `@sysml/wasm` is in the project's `node_modules`, or the setting names the extracted `package` directory. |
| `syside` is unavailable | `syside version` runs in the same shell, and MEMO finds a Python that can import `syside`. |
| `opensysml` is unavailable | Run `npm install` again without omitting optional dependencies. The service for your computer is one of them. |
| MEMO uses a compiler you did not expect | `memo-architect config get` shows which layer decided. |
