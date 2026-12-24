# Query a model from Python

A MEMO model is SysML v2 text, so several tools can load it and answer questions about it. This page says what each one needs, how to load a model and how to ask a first question. The [starter scripts](#starter-scripts) are ready to run.

## Choose a route

| Route | Use it to | Python | REPL or command line | License |
| --- | --- | --- | --- | --- |
| [MEMO's `memo_model.py`](#memo_modelpy) | Ask about MEMO elements in a MEMO project: hazards, requirements, ports, traces | 3.9 or later, no packages | `python3 -i` | Open source |
| [OpenSysML](#opensysml) | Explore any SysML v2 file and evaluate expressions, from Python or a REPL | 3.10 or later | REPL and `sysml -e` | Open source |
| [SysML Toolkit](#sysml-toolkit) | Run one query from the command line without Python, or use a Python module you build yourself | 3.9 or later, built with Rust | `sysmlv2 query`, no REPL | Open source |
| [SysIDE](#syside) | Use a supported commercial Python library with its own query API | 3.12.4 or later | Interactive mode | Commercial, license key required |

Start with `memo_model.py` for a MEMO project. It knows MEMO's kinds and relations, and its answers do not depend on the compiler you selected. The other three read SysML and know nothing about MEMO.

[External references](../reference/external-references.md#compilers-and-packaging) lists the same tools as compilers. A tool can compile your project without its Python library being installed.

## `memo_model.py`

### Install

You need Python 3.9 or later, Node, and a project that `memo compile` can compile.

1. Install the tools in your project:

    ```bash
    npm install @memoarchitect/ontology @memoarchitect/tools
    ```

2. [Choose a compiler](install/compilers.md), and check that the project compiles:

    ```bash
    npx memo compile
    ```

3. Copy the module next to your scripts. A project created by `memo-architect init` already has it in `analysis/`.

    ```bash
    mkdir -p analysis
    cp node_modules/@memoarchitect/tools/python/memo_model.py analysis/
    ```

4. Tell the module how to run `memo`, unless `memo` is on your `PATH`:

    ```bash
    export MEMO_CLI="npx memo"
    ```

The queries by MEMO kind and the patient warmer example need a release later than 0.30.2. Until one is published, use a [source checkout](install/source.md).

### Load a model

`load()` finds the project around the current directory, compiles it with the selected compiler and reads the result.

```python
import memo_model

model = memo_model.load()                    # the project around the current directory
model = memo_model.load("path/to/project")   # or another one
```

### Ask a question

```python
for hazard in model.of_kind("Hazard"):
    print(hazard.label, [control.label for control in hazard.linked("Mitigates")])
```

| Query | Answer |
| --- | --- |
| `model.of_kind("DigitalPort")` | Every usage typed by `DigitalPort` or by a type under it |
| `model.elements("PartUsage")` | Every element of one SysML metaclass |
| `element.linked("Mitigates")` | What a relation joins the element to, at either end |
| `element.contents("PhysicalPort")` | Everything of that kind inside the element, at any depth |
| `element.value("signalingKind")` | An attribute, its own or inherited from its type |
| `element.ends` | What a relation joins, in the order it is written |
| `element.label`, `element.doc` | The MEMO label and the documentation text |
| `element.file`, `element.line` | Where the element is declared |

`value` does not calculate. It returns a number, text, an enumeration value's name or the element that is referred to. A quantity with a unit comes back as its expression. `contents` lists each declared part once and does not multiply by a multiplicity.

To type questions one at a time, start Python with the model loaded:

```bash
python3 -i -c "import sys; sys.path.insert(0, 'analysis'); import memo_model; model = memo_model.load()"
```

## Starter scripts

The [patient warmer](https://github.com/memoarchitect/memo/tree/main/examples/patient-warmer) is a small sample model with four scripts. Copy it into the project where you installed the tools, and run a script from its folder:

```bash
cp -R node_modules/@memoarchitect/ontology/examples/patient-warmer .
cp node_modules/@memoarchitect/tools/python/memo_model.py patient-warmer/analysis/
cd patient-warmer
python3 analysis/list_elements.py
```

Each output below is from that model. All four scripts were run with SysML Toolkit, SysIDE and OpenSysML as the compiler, and each compiler gave the same output.

### List the elements of one kind

```python
--8<-- "examples/patient-warmer/analysis/list_elements.py"
```

```text
--8<-- "examples/patient-warmer/analysis/expected/list_elements.txt"
```

Pass another kind to list that instead, for example `python3 analysis/list_elements.py Hazard`.

### Follow a trace from a requirement

```python
--8<-- "examples/patient-warmer/analysis/follow_trace.py"
```

```text
--8<-- "examples/patient-warmer/analysis/expected/follow_trace.txt"
```

### Count ports by type

[Port types](../modeling/hardware.md#choose-a-port-type) are grouped by technology, so one question about `DigitalPort` finds the USB and SPI ports too. The two sensor boards share one definition, and the ports of each are counted.

```python
--8<-- "examples/patient-warmer/analysis/count_ports.py"
```

```text
--8<-- "examples/patient-warmer/analysis/expected/count_ports.txt"
```

### Find what is missing

```python
--8<-- "examples/patient-warmer/analysis/find_gaps.py"
```

```text
--8<-- "examples/patient-warmer/analysis/expected/find_gaps.txt"
```

The sample leaves these two gaps in on purpose. `memo validate` reports them as well.

## A file for the other tools

The first queries below all use this file. Save it as `board.sysml`.

```sysml
package Demo {
    port def UsbPort;
    port def PowerPort;
    part def Board {
        attribute mass = 0.25;
        port service : UsbPort;
        port debug : UsbPort;
        port supply : PowerPort;
    }
    part pump {
        part board : Board;
    }
}
```

To ask one of these tools about a MEMO project, load the MEMO library files with your model files. Otherwise the names your model takes from MEMO stay unresolved.

## OpenSysML

[OpenSysML](https://github.com/Open-MBEE/OpenSysML) has both a Python library and a REPL. They are installed separately.

### Python library

You need Python 3.10 or later. No license is needed. The first load downloads OpenSysML's local service to `~/.opensysml/bin`, so it needs a network connection.

```bash
python3 -m venv .venv
.venv/bin/pip install opensysml
```

```python
import opensysml

model = opensysml.load("board.sysml")
print(model.ok, model.diagnostics)

board = model["Demo::Board"]
for port in board.ports():
    print(port.name, port.type_facts.declared)

print(model.eval("Demo::Board::mass * 2"))
```

```text
True []
service UsbPort
debug UsbPort
supply PowerPort
0.5
```

`load` reads one file. `opensysml.parse_sources` reads several together. The [Python guide](https://runtime.opensysml.org/clients/python/) describes both.

### REPL

[Install the `sysml` command](https://runtime.opensysml.org/guide/01-install/), then start it with a file:

```bash
sysml board.sysml
```

It loads the file and waits for input. You can type an expression, new SysML text or a command that starts with `%`:

```text
Demo::Board::mass * 2
✓ Demo::Board::mass * 2
  = 0.5

%print Demo::pump
part pump {
    part board : Board;
}

part def Case { attribute mass = 1.5; }
✓ part def Case

Case::mass + Demo::Board::mass
✓ Case::mass + Demo::Board::mass
  = 1.75

%quit
goodbye
```

`%list` prints everything loaded, and `%help` lists the commands. For one expression without a session, use `sysml -e "Demo::Board::mass * 2" board.sysml`. The [REPL guide](https://runtime.opensysml.org/guide/04-repl/) has more.

## SysML Toolkit

[SysML Toolkit](https://github.com/Open-MBEE/sysml-toolkit) has a query command and a Python module. It has no REPL. No license is needed.

### Query command

Download the `sysmlv2` program from the [releases page](https://github.com/Open-MBEE/sysml-toolkit/releases). It needs no Python.

```bash
sysmlv2 query board.sysml 'ownedFeature(Demo::Board)->select { in p; p istype Demo::UsbPort }'
```

```text
Demo::Board::service (PortUsage)
Demo::Board::debug (PortUsage)
```

The [command-line guide](https://github.com/Open-MBEE/sysml-toolkit/blob/main/CLI.md) describes the query language.

### Python module

The module is called `sysmlv2`. You build it from the SysML Toolkit source with Rust and maturin, for Python 3.9 or later:

```bash
git clone https://github.com/Open-MBEE/sysml-toolkit.git
cd sysml-toolkit/crates/sysmlv2-py
pip install maturin
maturin develop --release
```

Run these in an active virtual environment.

!!! warning "Do not use `pip install sysmlv2`"
    The package with that name on PyPI is not SysML Toolkit.

```python
import sysmlv2

session = sysmlv2.Session.from_files(["board.sysml"])
print(session.query("ownedFeature(Demo::Board)->select { in p; p istype Demo::UsbPort }"))
```

This Python example follows the [SDK guide](https://github.com/Open-MBEE/sysml-toolkit/blob/main/SDK.md) and was not run for this page. The query itself was run with the command above.

## SysIDE

SysIDE is the commercial option, from Sensmetry. Its [Python Library & CLI](https://docs.sensmetry.com/python-lib/) needs Python 3.12.4 or later and a license key. The key opens Sensmetry's package index, and the library checks the license each time it is imported. See [SysIDE](https://sensmetry.com/syside/) for the product and [Licensing](https://docs.sensmetry.com/resources/licensing/) for how the key works, offline use included.

```bash
pip install syside --index-url https://pypi.pkg.keygen.sh/sensmetry-com/simple
```

`pip` asks for a user name and a password. Enter `license`, then your license key. Then store the key for the library as the [installation guide](https://docs.sensmetry.com/python-lib/install/) describes. Keep the key out of your repository.

```python
import syside

model, diagnostics = syside.load_model(["board.sysml"])
for port in model.elements(syside.PortUsage):
    print(port.qualified_name)
```

```text
Demo::Board::service
Demo::Board::debug
Demo::Board::supply
```

For one question at a time, [interactive mode](https://docs.sensmetry.com/python-lib/interactive/) opens a Python shell with the model loaded:

```bash
python -m syside interactive board.sysml
```

SysIDE also has a [query API](https://docs.sensmetry.com/python-lib/query/) for common questions.

## What was run

| Tool | Version | What was run |
| --- | --- | --- |
| `memo_model.py` | Source checkout | The four starter scripts, with each of the three compilers |
| OpenSysML | Python library 0.14.1, and a development build of the REPL | The Python example and the REPL session |
| SysML Toolkit | 0.13.1 | The query, with the WebAssembly build of the command line and not the downloaded program. The Python module was not built or run |
| SysIDE | 1.0.0 | The Python example and interactive mode |
