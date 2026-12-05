# Realization layer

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
| [`ProcessingNode`](#processingnode) | An execution target with processor, memory, operating-system and platform descriptors. | [API](../sysml-api/architecture/realization/physical/memo_physical_architecture.md#processingnode) |
| [`RuntimeEnvironment`](#runtimeenvironment) | The runtime or operating-system services available on an execution node. | [API](../sysml-api/architecture/realization/deployment/memo_deployment.md#runtimeenvironment) |
| [`MemoryDevice`](#memorydevice) | Physical memory identified by its capacity and volatility. | [API](../sysml-api/architecture/realization/physical/memo_physical_architecture.md#memorydevice) |

### Physical interfaces and transfers

| Element | Description | Declaration |
| --- | --- | --- |
| [`PhysicalPort`](#physicalport) | A physical boundary feature with native direction and typed content. | [API](../sysml-api/architecture/realization/physical/memo_physical_architecture.md#physicalport) |
| [`PhysicalInterface`](#physicalinterface) | A contract joining physical ports and specifying their signaling and medium. | [API](../sysml-api/architecture/realization/physical/memo_physical_architecture.md#physicalinterface) |
| [`PhysicalFlow`](#physicalflow) | The abstract physical transfer family. | [API](../sysml-api/architecture/realization/physical/memo_physical_architecture.md#physicalflow) |
| [`PhysicalTransfer`](#physicaltransfer) | A concrete named flow between physical producing and consuming features. | [API](../sysml-api/architecture/realization/physical/memo_physical_architecture.md#physicaltransfer) |

### End-to-end paths

| Element | Description | Declaration |
| --- | --- | --- |
| [`FlowSpecification`](#flowspecification) | A source, sink or path segment declared at a component boundary. | [API](../sysml-api/architecture/realization/deployment/memo_deployment.md#flowspecification) |
| [`EndToEndFlow`](#endtoendflow) | An ordered route with a latency budget and analysis purpose. | [API](../sysml-api/architecture/realization/deployment/memo_deployment.md#endtoendflow) |

The [SysML API](../sysml-api/index.md) also lists relationship definitions and enumeration values.
<!-- element-reference:end -->

The realization layer identifies the built software and the resources on which it runs. It records the modules included in a deployment unit, the execution node receiving that unit, and the assembly hosting the node. It also describes memory bindings and physical connections.

For the monitor, this distinguishes the source library from the versioned firmware image installed on a controller. Timing and resource assessments need the deployed configuration, not only the source-code structure.


## Follow the build and deployment chain

<a id="processingnode"></a>

<a id="softwaredeploymentunit"></a>

`SoftwareDeploymentUnit` represents a built, installable unit. Record its kind, version, integrity protection and installation mechanism. `BuildsInto` connects a contributing `SoftwareElement` to that unit. The source may be a module or a runtime component included in the build. `DeploysTo` connects the unit to a `ProcessingNode`.

`ProcessingNode` is an execution target. It records processor architecture, memory, operating-system information and platform capabilities. Its role places it in Realization, even though it is also a physical thing through `PhysicalElement`.

`HostedBy` describes physical hosting of the node by a `PhysicalAssembly`. It is not the software-deployment relation. A node mounted on a board and an image deployed to a node are separate links.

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
    allocation : HostedBy
        allocate executionNode to controllerAssembly;
}
```

The allocations record composition and placement. They do not establish that the platform has sufficient capacity or that the deployed function meets a deadline.

## Describe execution services and memory

<a id="runtimeenvironment"></a>

`RuntimeEnvironment` describes the operating system, runtime and services available on a node. `ProvidesEnvironment` connects the node to that environment. Record certification evidence where it exists, rather than treating an operating-system name as evidence of suitability.

<a id="memorydevice"></a>

`MemoryDevice` identifies physical memory with a capacity and volatility. `MemoryBinding` connects a `SoftwareComponent` to the memory used by its code and data. Without that binding, a memory budget does not identify the device against which it should be assessed.

A component's timing and memory budgets remain in the runtime implementation view. Realization supplies the concrete resources and bindings needed to analyze them. Recording a binding is distinct from proving that all budgets fit.

## Physical connections

<a id="physicalport"></a>

`PhysicalPort` is a physical boundary feature. Its native direction and item features state what it sends or receives. Record `portKind`, `portCategory` and `connectorType` to distinguish the boundary's implementation meaning.

<a id="physicalinterface"></a>

`PhysicalInterface` joins the actual ports and states their physical agreement. `signalingKind` can distinguish analog, digital, discrete, pulse or power transfer. `mediumKind` describes the medium. The interface contract is separate from the `Cable`, `PhysicalConnectorPart` or `NetworkMedium` that carries it.

<a id="physicalflow"></a>

<a id="physicaltransfer"></a>

`PhysicalFlow` is the abstract transfer family. Use `PhysicalTransfer` for the concrete named flow between producing and consuming features. The interface states the contract, the flow states the transfer, and `ConnectionBinding` identifies the physical carrier.

The assembly and component taxonomy is declared under [Implementation](implementation.md#build-the-physical-product-structure). Use those same elements in the assembled configuration; do not create another copy merely because the review concerns deployment.

## Trace an end-to-end path

<a id="flowspecification"></a>

<a id="endtoendflow"></a>

To assess the delay from sensing to indication, first identify the boundary segments of the route. A `FlowSpecification` describes a source, sink or path segment. `EndToEndFlow` collects the route and its latency budget, and `FlowComprisesSpec` records the segment order. This identifies which processing and communication delays belong in the assessment.

`FlowTraversesBinding` currently targets `SoftwareDeploymentUnit`, despite its binding-oriented name. Record the actual declared target. The ontology review must settle whether a unit identifies the intended deployment unambiguously when more than one deployment exists.

For a monitor alert, the path might start at a sensing output and end at the indication. Review the software processing, traversed media, execution placement and accumulated delay together. A stated end-to-end budget is not a measured result or proof that a latency analysis ran.

<a id="deploymentunit"></a>

The modules diagram's `DeploymentUnit` is named `SoftwareDeploymentUnit` in the current ontology. The [realization walkthrough](../tutorials/architecture/realization/index.md) provides a larger example, and the [realization API](../sysml-api/index.md#architecture) records exact feature types and relationship ends.
