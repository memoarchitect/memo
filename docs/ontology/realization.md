# Realization layer

> **Realization is the product as made and run:** what is built from what, and where it runs, authored as allocation links between package-level elements (nothing nests across layers).
>
> **Three placement questions** (see [Implementation or Realization?](implementation-vs-realization.md)):
> 1. *Is it part of the design you build or buy (code, runtime processes/threads, boards, sensors, cables, ports, interfaces)?* → **Implementation**.
> 2. *Is it a built artifact, execution host, or binding saying what is packaged into what and where it runs (`BuildsInto`, `DeploysTo`, `DeployedOn`, `MemoryBinding`)?* → **Realization**.
> 3. *Does it nest inside a software or hardware tree?* → **Implementation** (Realization places elements by allocation links).

<!-- layer-element-overview:start -->
[![All elements in the realization layer, grouped by purpose, with their SysML kinds and parent types.](../assets/ontology/elements-realization.svg){ .memo-presentation-graphic }](../assets/ontology/elements-realization.svg)

[How to read the diagrams](foundations/index.md#how-to-read-the-figures).

[Open the diagram](../assets/ontology/elements-realization.svg) · [Download the editable diagrams](../assets/ontology/layer-element-overviews.drawio)
<!-- layer-element-overview:end -->

<!-- element-reference:start -->
## Element reference

### Build, deployment and execution resources

| Element | Description | Declaration |
| --- | --- | --- |
| [`SoftwareDeploymentUnit`](#softwaredeploymentunit) | A built, installable software unit with its own version and integrity information. | [API](../sysml-api/architecture/realization/deployment/memo_deployment.md#softwaredeploymentunit) |
| [`ContainerImage`](#containerimage) | An OCI container image identified by its image reference, registry, digest and base image. | [API](../sysml-api/architecture/realization/deployment/memo_deployment.md#containerimage) |
| [`ProcessingNode`](#processingnode) | An execution target (`AADL::Processor`) representing a CPU, GPU, MCU, FPGA, SoC, or cloud host. | [API](../sysml-api/architecture/realization/physical/memo_physical_architecture.md#processingnode) |
| [`RuntimeEnvironment`](#runtimeenvironment) | An execution environment (`AADL::VirtualProcessor`) stacked recursively via `DeployedOn`. | [API](../sysml-api/architecture/realization/deployment/memo_deployment.md#runtimeenvironment) |
| [`OperatingSystem`](#operatingsystem) | A host or guest operating system (Linux, QNX, VxWorks, FreeRTOS) owning an optional kernel. | [API](../sysml-api/architecture/realization/deployment/memo_deployment.md#operatingsystem) |
| [`OperatingSystemKernel`](#operatingsystemkernel) | A shared or dedicated OS kernel providing scheduling, namespaces, cgroups and drivers. | [API](../sysml-api/architecture/realization/deployment/memo_deployment.md#operatingsystemkernel) |
| [`RTOSPartition`](#rtospartition) | A time- and space-partitioned RTOS execution environment (e.g. ARINC 653 or MPU partition). | [API](../sysml-api/architecture/realization/deployment/memo_deployment.md#rtospartition) |
| [`Hypervisor`](#hypervisor) | A virtualization hypervisor hosting guest operating systems or isolated partitions. | [API](../sysml-api/architecture/realization/deployment/memo_deployment.md#hypervisor) |
| [`ContainerRuntime`](#containerruntime) | A container daemon or orchestrator runtime (Docker, containerd, CRI-O, Kubernetes). | [API](../sysml-api/architecture/realization/deployment/memo_deployment.md#containerruntime) |
| [`Container`](#container) | A running OCI container instance with its isolated user space and image reference. | [API](../sysml-api/architecture/realization/deployment/memo_deployment.md#container) |
| [`MemoryDevice`](#memorydevice) | Physical memory (`AADL::Memory`) identified by its capacity and volatility. | [API](../sysml-api/architecture/realization/physical/memo_physical_architecture.md#memorydevice) |

### End-to-end paths

| Element | Description | Declaration |
| --- | --- | --- |
| [`FlowSpecification`](#flowspecification) | A source, sink or path segment declared at a component boundary. | [API](../sysml-api/architecture/realization/deployment/memo_deployment.md#flowspecification) |
| [`EndToEndFlow`](#endtoendflow) | An ordered route with a latency budget and analysis purpose. | [API](../sysml-api/architecture/realization/deployment/memo_deployment.md#endtoendflow) |

The [SysML reference](../sysml-api/index.md) also lists relationship definitions and enumeration values.
<!-- element-reference:end -->

The realization layer identifies the built software and the resources on which it runs. It records the modules included in a deployment unit, the execution node receiving that unit, and the assembly hosting the node. It also describes memory bindings and physical connections.

For the monitor, this distinguishes the source library from the versioned firmware image installed on a controller. Timing and resource assessments need the deployed configuration, not only the source-code structure.


## Follow the build and deployment chain

<a id="processingnode"></a>

<a id="softwaredeploymentunit"></a>

<a id="containerimage"></a>

`SoftwareDeploymentUnit` represents a built, installable unit (firmware image, installer, or FPGA bitstream), and `ContainerImage` specializes it for OCI container images with `imageReference`, `registry`, `digest`, and `baseImage`. Record version, integrity protection, and installation mechanism. `BuildsInto` connects a contributing `SoftwareElement` to that unit. `DeploysTo` connects the unit to a `ProcessingNode`.

`ProcessingNode` (`:> PhysicalElement, AADL::Processor`) is an execution target (`CPU`, `GPU`, `microcontroller`, `FPGA`, `SoC`, `DSP`, `gateway`, `edgeDevice`, or `cloudServer`). Its role places it in Realization, even though it is also a physical thing through `PhysicalElement`. Operating systems, kernels, hypervisors, RTOS partitions, container runtimes, and containers are modeled as `RuntimeEnvironment` subtypes `DeployedOn` the node, and physical RAM/flash as `MemoryDevice`s rather than string attributes on the node.

A board physically contains its processing node. Nest the node in the board, or, when the two are declared apart, link them with `ContainsPart`, container first. Containment is not deployment: a node on a board and an image deployed to a node are separate facts.

```sysml
package condition_monitor_deployment {
    private import memo::*;

    part evaluationModule : SoftwareModule;
    part controllerImage : SoftwareDeploymentUnit {
        attribute :>> version = "1.0.0";
        attribute :>> installationMechanism = "Controlled service update";
    }
    part executionNode : ProcessingNode;
    part controllerAssembly : HardwareAssembly;

    allocation : BuildsInto
        allocate evaluationModule to controllerImage;
    allocation : DeploysTo
        allocate controllerImage to executionNode;
    connection : ContainsPart
        connect controllerAssembly to executionNode;
}
```

The allocations record composition and placement. They do not establish that the platform has sufficient capacity or that the deployed function meets a deadline.

## Describe execution services and memory

<a id="runtimeenvironment"></a>

<a id="operatingsystem"></a>

<a id="operatingsystemkernel"></a>

<a id="rtospartition"></a>

<a id="hypervisor"></a>

<a id="containerruntime"></a>

<a id="container"></a>

`RuntimeEnvironment` (`:> MemoPart, AADL::VirtualProcessor`) is the base for execution environments, with concrete subtypes for common platform stacks:

- `OperatingSystem` (with optional nested `OperatingSystemKernel` recording scheduling, namespaces, cgroups, and drivers),
- `RTOSPartition` (time- and space-partitioned real-time execution),
- `Hypervisor` (virtualization layer hosting guest OSes or partitions),
- `ContainerRuntime` (Docker, containerd, CRI-O, Kubernetes) and `Container` (running container instance with its `userSpace` and `ref image : ContainerImage`).

`DeployedOn` (`:> Deployment_Properties::Actual_Processor_Binding`) binds any `SoftwareComponent` or `RuntimeEnvironment` recursively onto the `RuntimeEnvironment` or `ProcessingNode` that executes it — for example `SoftwareThread` inside `SoftwareProcess` → `Container` → `ContainerRuntime` → `OperatingSystem` → `ProcessingNode` (CPU/GPU), alongside host daemons (`systemd`, Docker daemon) deployed directly on the host `OperatingSystem`. Record certification evidence where it exists, rather than treating an operating-system name as evidence of suitability.

<a id="memorydevice"></a>

`MemoryDevice` (`:> PhysicalElement, AADL::Memory`) identifies physical memory with a capacity and volatility. `MemoryBinding` (`:> Deployment_Properties::Actual_Memory_Binding`) connects a `SoftwareComponent` to the memory used by its code and data. Without that binding, a memory budget does not identify the device against which it should be assessed.

A component's timing and memory budgets remain in the runtime implementation view. Realization supplies the concrete resources and bindings needed to analyze them. Recording a binding is distinct from proving that all budgets fit.

The assembly, component, port, and physical-interface taxonomy is declared under [Implementation](implementation.md#build-the-physical-product-structure). Use those same elements in the assembled configuration; do not create another copy merely because the review concerns deployment.

## Trace an end-to-end path

<a id="flowspecification"></a>

<a id="endtoendflow"></a>

To assess the delay from sensing to indication, first identify the boundary segments of the route. A `FlowSpecification` describes a source, sink or path segment. `EndToEndFlow` collects the route and its latency budget, and `FlowComprisesSpec` records the segment order. This identifies which processing and communication delays belong in the assessment.

`FlowTraversesBinding` connects an `EndToEndFlow` to a `DeployedOn` binding or a `SoftwareDeploymentUnit` whose latency accrues along the route.

For a monitor alert, the path might start at a sensing output and end at the indication. Review the software processing, traversed media, execution placement and accumulated delay together. A stated end-to-end budget is not a measured result or proof that a latency analysis ran.

<a id="deploymentunit"></a>

The [realization walkthrough](../tutorials/architecture/realization/index.md) provides a larger example, and the [realization API](../sysml-api/index.md#architecture) records exact feature types and relationship ends.
