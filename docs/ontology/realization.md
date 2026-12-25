# Realization layer

The realization layer identifies the built software and the resources on which it runs. It records the modules included in a deployment unit, the execution node receiving that unit, and the assembly hosting the node. It also describes memory bindings and physical connections.

For the monitor, this distinguishes the source library from the versioned firmware image installed on a controller. Timing and resource assessments need the deployed configuration, not only the source-code structure.

[Implementation or Realization?](implementation-vs-realization.md) · [Element reference and diagram](#element-reference)

!!! note "Relationship names changed in 1.0"
    In version 0.30 and earlier, `PackagedIn` is `BuildsInto`,
    `DeployedOn` is `DeploysTo`, and `RunsOn` is `DeployedOn`. See
    [Deployment relations renamed](../release-notes/1.0.0.md#deployment-relations-renamed).

## Follow the build and deployment chain

<a id="processingnode"></a>

<a id="softwaredeploymentunit"></a>

<a id="containerimage"></a>

<a id="buildstep"></a>

`SoftwareDeploymentUnit` represents a built, installable unit (firmware image, installer, or FPGA bitstream), and `ContainerImage` specializes it for OCI container images with `imageReference`, `registry`, `digest`, and `baseImage`. `BuildStep` models a step in assembling, integrating, flashing, or packaging a deliverable unit (`stepOrder`, `workInstruction`, `inspectionRequired`). Record version, integrity protection, and installation mechanism. `PackagedIn` connects a contributing `SoftwareElement` to that unit. `DeployedOn` connects the unit to a `ProcessingNode`.

A `ProcessingNode` represents a processor such as a CPU, microcontroller or FPGA. A board can contain the processor. Use nesting or connect the board to the processor with `ContainsPart`. Model physical RAM and flash as `MemoryDevice` parts.

### Packaging, installation and execution

The monitor uses one processor. Follow the left side of the diagram to see what the installer places on that processor. Follow the right side to see what runs there.

[![The module is packaged in the image installed on executionNode. The evaluation process runs on the operating system, which runs on the same processor.](../assets/modeling/monitor-deployment.svg){ .memo-presentation-graphic }](../assets/modeling/monitor-deployment.svg)

| Question | Allocation | Source | Target |
| --- | --- | --- | --- |
| What does the package include? | `PackagedIn` | `SoftwareElement` | `SoftwareDeploymentUnit` |
| Where is the package installed? | `DeployedOn` | `SoftwareDeploymentUnit` | `ProcessingNode` |
| What executes the software? | `RunsOn` | `SoftwareComponent` or `RuntimeEnvironment` | `RuntimeEnvironment` or `ProcessingNode` |

If the evaluation process stops, the image can remain installed. The two allocations answer different questions about the same processor.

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
    part evaluationProcess : SoftwareProcess;
    part controllerOs : OperatingSystem;

    allocation : PackagedIn
        allocate evaluationModule to controllerImage;
    allocation : DeployedOn
        allocate controllerImage to executionNode;
    allocation : RunsOn
        allocate evaluationProcess to controllerOs;
    allocation : RunsOn
        allocate controllerOs to executionNode;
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

`RunsOn` specializes AADL’s `Actual_Processor_Binding`. Follow one link at a time to trace a process through its container, container runtime and operating system to the processor. A process that runs directly on the operating system omits the container links. See the [two execution paths](../modeling/software.md#read-the-complete-deployment).

<a id="memorydevice"></a>

`MemoryDevice` (`:> PhysicalElement, AADL::Memory`) identifies physical memory with a capacity and volatility. `MemoryBinding` (`:> Deployment_Properties::Actual_Memory_Binding`) connects a `SoftwareComponent` to the memory used by its code and data. Without that binding, a memory budget does not identify the device against which it should be assessed.

A component's timing and memory budgets remain in the runtime implementation view. Realization supplies the concrete resources and bindings needed to analyze them. Recording a binding is distinct from proving that all budgets fit.

The assembly, component, port, and physical-interface taxonomy is declared under [Implementation](implementation.md#build-the-physical-product-structure). Use those same elements in the assembled configuration; do not create another copy merely because the review concerns deployment.

## Trace an end-to-end path

<a id="flowspecification"></a>

<a id="endtoendflow"></a>

To assess the delay from sensing to indication, first identify the boundary segments of the route. A `FlowSpecification` describes a source, sink or path segment. `EndToEndFlow` collects the route and its latency budget, and `FlowComprisesSpec` records the segment order. This identifies which processing and communication delays belong in the assessment.

`FlowTraversesBinding` connects an `EndToEndFlow` to a `RunsOn` binding or a `SoftwareDeploymentUnit` whose latency accrues along the route.

For a monitor alert, the path might start at a sensing output and end at the indication. Review the software processing, traversed media, execution placement and accumulated delay together. A stated end-to-end budget is not a measured result or proof that a latency analysis ran.

<a id="deploymentunit"></a>

The [realization walkthrough](../tutorials/architecture/realization/index.md) provides a larger example, and the [realization API](../sysml-api/index.md#architecture) records exact feature types and relationship ends.

<!-- element-reference:start -->
## Element reference

<!-- layer-element-overview:start -->
[![All elements in the realization layer, grouped by purpose, with their SysML kinds and parent types.](../assets/ontology/elements-realization.svg){ .memo-presentation-graphic }](../assets/ontology/elements-realization.svg)

[How to read the diagrams](foundations/index.md#how-to-read-the-figures).

[Open the diagram](../assets/ontology/elements-realization.svg) · [Download the editable diagrams](../assets/ontology/layer-element-overviews.drawio)
<!-- layer-element-overview:end -->

### Build, deployment and execution resources

| Element | Description | Declaration |
| --- | --- | --- |
| [`SoftwareDeploymentUnit`](#softwaredeploymentunit) | A built, installable software unit with its own version and integrity information. | [API](../sysml-api/architecture/realization/deployment/memo_deployment.md#softwaredeploymentunit) |
| [`ContainerImage`](#containerimage) | An OCI container image identified by its image reference, registry, digest and base image. | [API](../sysml-api/architecture/realization/deployment/memo_deployment.md#containerimage) |
| [`BuildStep`](#buildstep) | A step in assembling, integrating, flashing, or packaging a deliverable unit (`stepOrder`, `workInstruction`, `inspectionRequired`). | [API](../sysml-api/architecture/realization/deployment/memo_deployment.md#buildstep) |
| [`ProcessingNode`](#processingnode) | An execution target (`AADL::Processor`) representing a CPU, GPU, MCU, FPGA, SoC, or cloud host. | [API](../sysml-api/architecture/realization/physical/memo_physical_architecture.md#processingnode) |
| [`RuntimeEnvironment`](#runtimeenvironment) | An execution environment (`AADL::VirtualProcessor`) stacked recursively via `RunsOn`. | [API](../sysml-api/architecture/realization/deployment/memo_deployment.md#runtimeenvironment) |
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
