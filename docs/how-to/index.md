# How-to guides

These guides describe installation, project setup and specific modeling tasks. Use the [tutorials](../tutorials/index.md) for a guided first model, and the [ontology pages](../ontology/index.md) for explanations of the concepts used by the guides.

## Get MEMO into your project

| Goal | Guide |
| --- | --- |
| Add MEMO where a Node toolchain already exists | [Install with npm](install/npm.md) |
| Use MEMO from a conformant SysML v2 tool, without Node | [Install as a KerML archive](install/kpar.md) |
| Read and modify the library alongside your model | [Use a source checkout](install/source.md) |
| Decide which route fits | [Installing MEMO](install/index.md) |

## Run a project with it

| Goal | Guide |
| --- | --- |
| Choose the scope of an initial project model | [Adopt MEMO on a project](adopt.md) |
| Let an assistant ask the questions and write the SysML | [Build a model with an AI assistant](ai-assistant.md) |
| Load a model in Python or a REPL and ask it questions | [Query a model from Python](query-from-python.md) |

## Make modeling decisions

| Goal | Guide |
| --- | --- |
| Decide which element type records what you have | [Choose an element](../modeling/elements.md) |
| Decide which typed link states what you mean | [Write a relationship](../modeling/relationships.md) |
| Present the model to a specific reviewer | [Model views and evidence](../modeling/views-evidence.md) |

## Model a kind of design

| Goal | Guide |
| --- | --- |
| Model boards, connectors with nested pins, cables and what flows over them | [Model hardware](../modeling/hardware.md) |
| Model processes, threads, IPC, and where they run: OS, container runtime, container | [Model software](../modeling/software.md) |
| Model ROS 2 nodes and topics from the data and functions they carry | [Model ROS 2 software](../modeling/ros.md) |

The [reference](../reference/index.md) contains the source layout, native model format and declaration conventions used by these guides.
