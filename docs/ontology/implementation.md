# Implementation layer

<!-- layer-element-overview:start -->
[![All elements in the implementation layer, grouped by purpose, with their SysML kinds and parent types.](../assets/ontology/elements-implementation.svg){ .memo-presentation-graphic }](../assets/ontology/elements-implementation.svg)

[How to read the diagrams](foundations/index.md#how-to-read-the-figures).

[Open the diagram](../assets/ontology/elements-implementation.svg) · [Download the editable diagrams](../assets/ontology/layer-element-overviews.drawio)
<!-- layer-element-overview:end -->

<!-- element-reference:start -->
## Element reference

### Software structure and content

| Element | Description | Declaration |
| --- | --- | --- |
| [`SoftwareElement`](#softwareelement) | The abstract software-item family carrying properties shared by software implementation records. | [API](../sysml-api/architecture/implementation/software/structure/memo_software_structure.md#softwareelement) |
| [`SoftwareSystem`](#softwaresystem) | The top-level software item containing its software decomposition. | [API](../sysml-api/architecture/implementation/software/structure/memo_software_structure.md#softwaresystem) |
| [`SoftwareModule`](#softwaremodule) | A code item or unit, classified as a module, package, library, firmware or other module kind. | [API](../sysml-api/architecture/implementation/software/structure/memo_software_structure.md#softwaremodule) |
| [`Algorithm`](#algorithm) | A descriptive record of a computation, its inputs, outputs and performance claims. | [API](../sysml-api/architecture/implementation/software/structure/memo_software_structure.md#algorithm) |
| [`DataModel`](#datamodel) | A schema and its persistence scope. | [API](../sysml-api/architecture/implementation/software/structure/memo_software_structure.md#datamodel) |
| [`ConfigurationArtifact`](#configurationartifact) | A versioned configuration input used by the implementation. | [API](../sysml-api/architecture/implementation/software/structure/memo_software_structure.md#configurationartifact) |
| [`DataItem`](#dataitem) | The abstract item family for stored or exchanged software data. | [API](../sysml-api/architecture/implementation/software/structure/memo_software_structure.md#dataitem) |

### Runtime software

| Element | Description | Declaration |
| --- | --- | --- |
| [`SoftwareComponent`](#softwarecomponent) | A runtime process, thread, task, service or other executing or interacting software component. | [API](../sysml-api/architecture/implementation/software/runtime/memo_software_runtime.md#softwarecomponent) |
| [`OTSSoftwareComponent`](#otssoftwarecomponent) | A runtime component supplied as off-the-shelf software. | [API](../sysml-api/architecture/implementation/software/runtime/memo_software_runtime.md#otssoftwarecomponent) |

### Supplied software and inventories

| Element | Description | Declaration |
| --- | --- | --- |
| [`SOUPSoftwareModule`](#soupsoftwaremodule) | A software module of unknown provenance, with supplier, version, anomaly and risk information. | [API](../sysml-api/architecture/implementation/software/structure/memo_software_structure.md#soupsoftwaremodule) |
| [`OTSSoftwareModule`](#otssoftwaremodule) | An off-the-shelf module with package, license and integrity descriptors. | [API](../sysml-api/architecture/implementation/software/structure/memo_software_structure.md#otssoftwaremodule) |
| [`SoftwareBillOfMaterials`](#softwarebillofmaterials) | A versioned inventory identifying the software composition in scope. | [API](../sysml-api/architecture/implementation/software/structure/memo_software_structure.md#softwarebillofmaterials) |
| [`SBOMEntry`](#sbomentry) | An inventory entry identifying one software element and its supplied version or package information. | [API](../sysml-api/architecture/implementation/software/structure/memo_software_structure.md#sbomentry) |

### Physical structure

| Element | Description | Declaration |
| --- | --- | --- |
| [`PhysicalElement`](#physicalelement) | The abstract family for physical implementation elements. | [API](../sysml-api/architecture/implementation/hardware/common/memo_hardware_common.md#physicalelement) |
| [`PhysicalAssembly`](#physicalassembly) | Parts built and assessed as a unit, with unit-level protection and reliability properties. | [API](../sysml-api/architecture/implementation/hardware/common/memo_hardware_common.md#physicalassembly) |
| [`PhysicalSubassembly`](#physicalsubassembly) | A physical assembly forming part of a larger assembly. | [API](../sysml-api/architecture/implementation/hardware/common/memo_hardware_common.md#physicalsubassembly) |
| [`HardwareAssembly`](#hardwareassembly) | A physical assembly classified as hardware. | [API](../sysml-api/architecture/implementation/hardware/common/memo_hardware_common.md#hardwareassembly) |
| [`PhysicalComponent`](#physicalcomponent) | A physical implementation component carrying material and patient-contact information. | [API](../sysml-api/architecture/implementation/hardware/common/memo_hardware_common.md#physicalcomponent) |
| [`HardwareComponent`](#hardwarecomponent) | A general hardware component, specialized further when a more specific physical role applies. | [API](../sysml-api/architecture/implementation/hardware/common/memo_hardware_common.md#hardwarecomponent) |

### Electrical hardware and power

| Element | Description | Declaration |
| --- | --- | --- |
| [`ElectricalComponent`](#electricalcomponent) | A component whose electrical function and ratings need to be recorded. | [API](../sysml-api/architecture/implementation/hardware/electrical/memo_hardware_electrical.md#electricalcomponent) |
| [`ElectronicComponent`](#electroniccomponent) | An electronic component with implementation-specific hardware properties. | [API](../sysml-api/architecture/implementation/hardware/electrical/memo_hardware_electrical.md#electroniccomponent) |
| [`PowerSupply`](#powersupply) | A component that supplies or converts electrical power. | [API](../sysml-api/architecture/implementation/hardware/electrical/memo_hardware_electrical.md#powersupply) |
| [`Battery`](#battery) | A component storing electrical energy. | [API](../sysml-api/architecture/implementation/hardware/electrical/memo_hardware_electrical.md#battery) |

### Mechanical and other physical domains

| Element | Description | Declaration |
| --- | --- | --- |
| [`MechanicalPart`](#mechanicalpart) | A component providing mechanical structure or function. | [API](../sysml-api/architecture/implementation/hardware/mechanical/memo_hardware_mechanical.md#mechanicalpart) |
| [`Enclosure`](#enclosure) | The physical housing protecting or containing other elements. | [API](../sysml-api/architecture/implementation/hardware/mechanical/memo_hardware_mechanical.md#enclosure) |
| [`FluidicComponent`](#fluidiccomponent) | A component handling fluid movement or containment. | [API](../sysml-api/architecture/implementation/hardware/fluidic/memo_hardware_fluidic.md#fluidiccomponent) |
| [`PneumaticComponent`](#pneumaticcomponent) | A fluidic component handling gas pressure or flow. | [API](../sysml-api/architecture/implementation/hardware/fluidic/memo_hardware_fluidic.md#pneumaticcomponent) |
| [`OpticalComponent`](#opticalcomponent) | A component with a specified optical function or wavelength characteristics. | [API](../sysml-api/architecture/implementation/hardware/optical/memo_hardware_optical.md#opticalcomponent) |
| [`AcousticComponent`](#acousticcomponent) | A component providing an acoustic function. | [API](../sysml-api/architecture/implementation/hardware/common/memo_hardware_common.md#acousticcomponent) |
| [`ThermalComponent`](#thermalcomponent) | A component providing a thermal function. | [API](../sysml-api/architecture/implementation/hardware/common/memo_hardware_common.md#thermalcomponent) |
| [`Sensor`](#sensor) | Hardware acquiring a measured quantity or condition, with range and accuracy descriptors. | [API](../sysml-api/architecture/implementation/hardware/sensing/memo_hardware_sensing.md#sensor) |
| [`Actuator`](#actuator) | Hardware producing a physical action. | [API](../sysml-api/architecture/implementation/hardware/sensing/memo_hardware_sensing.md#actuator) |

### Carriers and connector hardware

| Element | Description | Declaration |
| --- | --- | --- |
| [`Cable`](#cable) | A physical cable carrying an interface between components or assemblies. | [API](../sysml-api/architecture/implementation/hardware/electrical/memo_hardware_electrical.md#cable) |
| [`PhysicalConnectorPart`](#physicalconnectorpart) | Connector hardware with its own physical identity, distinct from a port feature. | [API](../sysml-api/architecture/implementation/hardware/electrical/memo_hardware_electrical.md#physicalconnectorpart) |
| [`NetworkMedium`](#networkmedium) | A physical medium used to carry network communication. | [API](../sysml-api/architecture/implementation/hardware/electrical/memo_hardware_electrical.md#networkmedium) |

### User-interface structure and interaction

| Element | Description | Declaration |
| --- | --- | --- |
| [`UserInterface`](#userinterface) | The implemented interaction surface, including its modality and technology. | [API](../sysml-api/architecture/implementation/ui/memo_ui.md#userinterface) |
| [`UIElement`](#uielement) | A rendered screen, region or control, classified by its form. | [API](../sysml-api/architecture/implementation/ui/memo_ui.md#uielement) |
| [`OperatorInterfaceElement`](#operatorinterfaceelement) | A physical operator control or indication, such as a molded button. | [API](../sysml-api/architecture/implementation/ui/memo_ui.md#operatorinterfaceelement) |
| [`UIAction`](#uiaction) | An operational action specialized for user-interface interaction. | [API](../sysml-api/architecture/implementation/ui/memo_ui.md#uiaction) |
| [`InteractionFlow`](#interactionflow) | A reusable ordered interaction sequence associated with a use case. | [API](../sysml-api/architecture/implementation/ui/memo_ui.md#interactionflow) |
| [`UIState`](#uistate) | A descriptive user-interface state record. | [API](../sysml-api/architecture/implementation/ui/memo_ui.md#uistate) |
| [`UIEvent`](#uievent) | A descriptive record of a user-interface event. | [API](../sysml-api/architecture/implementation/ui/memo_ui.md#uievent) |

### Interface geometry and evidence

| Element | Description | Declaration |
| --- | --- | --- |
| [`RegionBounds`](#regionbounds) | A structured value describing the bounds of a UI region. | [API](../sysml-api/architecture/implementation/ui/memo_ui.md#regionbounds) |
| [`ScreenCapture`](#screencapture) | Evidence of the appearance of a particular user-interface version. | [API](../sysml-api/architecture/implementation/ui/memo_ui.md#screencapture) |

The [SysML reference](../sysml-api/index.md) also lists relationship definitions and enumeration values.
<!-- element-reference:end -->

The implementation layer describes how the logical design is built. It records software modules, runtime components, physical parts and the user interface, related to logical components through `RealizedBy`.

These structures serve different purposes. In the monitor, a library contains limit-evaluation code, a scheduled task calls it, and a sensor board acquires the input. Model each structure so code organization, scheduling and physical composition can be examined separately.


## Connect implementation to logical responsibility

Keep logical and implementation structures separate. Use `RealizedBy` from a `LogicalComponent` to the hardware or software that realizes it. Do not place implementation parts inside the logical block merely to show that connection.

For example, an evaluation component can be realized by a software library and a controller assembly. The library belongs to the software decomposition; the assembly belongs to the physical decomposition. Link each realization to the logical component. Its allocated functions then remain identifiable if either implementation changes.

## Describe the software code structure

<a id="softwareelement"></a>

`SoftwareElement` is the abstract software-item family. It carries properties such as safety class and complexity that apply across software views. In this family, “software item” means a structural part of a program, not exchanged data.

<a id="softwaresystem"></a>

<a id="softwaremodule"></a>

`SoftwareSystem` is the top software item. Decompose its code through `SoftwareModule` elements. A module records design responsibility and `moduleKind`, such as item, unit, package, library, code or firmware. Set the properties relevant to that kind, such as implementation language or namespace path.

A `SoftwareModule` does not describe when code runs. It can contribute to a `SoftwareDeploymentUnit` through `BuildsInto`. The built unit and its physical deployment are explained in [Realization](realization.md).

<a id="algorithm"></a>

<a id="datamodel"></a>

<a id="configurationartifact"></a>

`Algorithm` describes a computation, its inputs, outputs and any clinical performance claim. `DataModel` identifies a schema and persistence scope. `ConfigurationArtifact` identifies a versioned configuration input. These records explain implementation content but are not executable functions. All three specialize `MemoPart`, so CR-ONT-077 rejects them as contained children of a software module. Keep these records alongside the software structure. Their ownership is recorded for ontology review.

<a id="dataitem"></a>

`DataItem` is the abstract family for stored or exchanged software data. Specialize it for payloads used in native port features. Do not use it to represent a code module: it describes the content the software handles.

## Describe what runs

<a id="softwarecomponent"></a>

`SoftwareComponent` represents an interacting runtime element. Its `runtimeKind` distinguishes process, thread, task, service, container, partition, data store or message broker. State its responsibility, activation and scheduling policy. Record period, deadline and worst-case execution time as quantities.

A code module can support several runtime components, and a runtime component can execute code from several modules. Native refinement can connect the runtime element to its code responsibility. Timing and memory budgets belong to the runtime view, where activation and resource use can be assessed.

```sysml
package condition_monitor_implementation {
    private import memo::*;
    private import ModelingMetadata::*;

    part evaluationModule : SoftwareModule {
        attribute :>> moduleKind = ModuleKind::'library';
        attribute :>> responsibility = "Implement limit evaluation";
    }

    part evaluationTask : SoftwareComponent {
        attribute :>> runtimeKind = RuntimeKind::task;
        attribute :>> responsibility = "Evaluate each acquired reading";
    }

    #refinement dependency from evaluationTask to evaluationModule;
}
```

This distinguishes the code unit from the task. Deployment later connects the built software to the execution platform. `MemoryBinding` can then make a runtime memory budget a claim about a specific `MemoryDevice`.

## Record supplied software and composition

<a id="soupsoftwaremodule"></a>

`SOUPSoftwareModule` represents software of unknown provenance under IEC 62304. It can be software developed outside the manufacturer's process or legacy software without development records. Record the available supplier, version, anomaly and risk-acceptance information.

<a id="otssoftwarecomponent"></a>

<a id="otssoftwaremodule"></a>

`OTSSoftwareModule` specializes the module record for off-the-shelf code and adds package, license and integrity information. `OTSSoftwareComponent` serves the runtime view of supplied software. A code package and its running component remain separate records.

<a id="sbomentry"></a>

<a id="softwarebillofmaterials"></a>

`SoftwareBillOfMaterials` scopes and versions an inventory. Each `SBOMEntry` identifies a component in that inventory. Connect findings to the actual entry and implementation version. An inventory records composition; it does not replace vulnerability assessment or verification.

## Build the physical product structure

<a id="physicalelement"></a>

<a id="physicalassembly"></a>

<a id="physicalsubassembly"></a>

<a id="hardwareassembly"></a>

The physical structure describes the units and components built into the product. `PhysicalElement` is its abstract base. Use `PhysicalAssembly` when recording unit-level properties such as protection and reliability. `PhysicalSubassembly` describes an assembly within a larger unit, and `HardwareAssembly` provides the hardware-specific classification.

<a id="physicalcomponent"></a>

<a id="hardwarecomponent"></a>

Use `PhysicalComponent` for component-level information such as material and patient contact. A component can still contain smaller parts; the assembly/component distinction determines the available properties, not whether nesting is possible. `HardwareComponent` is the general hardware type. More specific types add descriptors for the physical function.

<a id="electricalcomponent"></a>

<a id="electroniccomponent"></a>

<a id="powersupply"></a>

<a id="battery"></a>

`ElectricalComponent` and `ElectronicComponent` distinguish electrical and electronic hardware. `PowerSupply` supplies or converts power. `Battery` stores electrical energy. These parts can have separate identities, interfaces and safety obligations even when supplied within one assembly.

<a id="acousticcomponent"></a>

<a id="thermalcomponent"></a>

<a id="fluidiccomponent"></a>

<a id="pneumaticcomponent"></a>

<a id="opticalcomponent"></a>

<a id="mechanicalpart"></a>

<a id="enclosure"></a>

`MechanicalPart` describes mechanical structure, while `Enclosure` describes a housing. `FluidicComponent` handles fluid and `PneumaticComponent` specializes the gas-pressure or gas-flow concern. `OpticalComponent`, `AcousticComponent` and `ThermalComponent` represent light, sound and thermal responsibilities. Their types help state the implementation concern; linked requirements and evidence support performance claims.

<a id="sensor"></a>

<a id="actuator"></a>

`Sensor` is the hardware that acquires a quantity or condition. `Actuator` produces physical action. Keep these parts connected to the functions they realize. A sensing function is a responsibility; the sensor is a chosen physical realization.

## Distinguish the connection from its carrier

<a id="cable"></a>

<a id="physicalconnectorpart"></a>

<a id="networkmedium"></a>

`Cable`, `PhysicalConnectorPart` and `NetworkMedium` represent physical carriers and connector hardware. A connector part has an assembly identity. A port is the boundary feature exposed by its owner. The two are not interchangeable.

The physical interface contract and its transfer are explained in [Realization](realization.md#physical-connections). Use `ConnectionBinding` to record the carrier of a particular interface. This preserves the difference between an agreement, the content transferred and the physical means of transfer.

## Explain the user interface in its use context

<a id="userinterface"></a>

<a id="uielement"></a>

`UserInterface` represents the implemented interaction surface and states its modality and technology. `UIElement` represents a rendered control or region. Its `formKind` can select a screen, dialog, button, field or other visual form. A screen can own child UI elements through ordinary part structure.

<a id="operatorinterfaceelement"></a>

`OperatorInterfaceElement` represents a physical operator control or indication, such as a molded button. Choose it when physical identity and hardware properties matter. A rendered screen button instead belongs to the software UI structure.

<a id="uiaction"></a>

<a id="interactionflow"></a>

`UIAction` is an operative action specialized for interface work. Use `ElementTriggersAction` to connect a control to the action it triggers. `InteractionFlow` orders a reusable interaction sequence and can connect to its use case through `FlowServesUseCase`.

<a id="uistate"></a>

<a id="uievent"></a>

`UIState` and `UIEvent` are descriptive UI records. They do not replace native state-machine execution semantics. Use [Functional behavior](functional.md#state-which-behavior-is-available) when the design needs an executable state and transition model.

<a id="screencapture"></a>

`ScreenCapture` is evidence of an interface version. `CapturesScreen` connects it to the relevant UI. A screenshot can show appearance; assessment or test evidence is still needed for a claim about safe and effective use. Link the applicable user tasks, use errors, controls and validation to explain the interface's role.

The [implementation walkthrough](../tutorials/architecture/implementation/index.md) combines these views in a progressive example. The [implementation API](../sysml-api/index.md#architecture) records the exact declarations.

### RegionBounds

`RegionBounds` stores a region's `x`, `y`, `width` and `height` values. Keep the coordinate system consistent with the screen or capture to which the region belongs; these four numbers alone do not identify a software version or establish that the region is usable.
