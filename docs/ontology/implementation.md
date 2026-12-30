# Implementation layer

The implementation layer describes how the logical design is built. It records software modules, runtime components, physical parts and the user interface, related to logical components through `RealizedBy`.

These structures serve different purposes. In the monitor, a library contains limit-evaluation code, a scheduled task calls it, and a sensor board acquires the input. Model each structure so code organization, scheduling and physical composition can be examined separately.

[Implementation or Realization?](implementation-vs-realization.md) · [Element reference and diagram](#element-reference)

## Connect implementation to logical responsibility

Keep logical and implementation structures separate. Use `RealizedBy` from a `LogicalComponent` to the hardware or software that realizes it. Do not place implementation parts inside the logical block merely to show that connection.

For example, an evaluation component can be realized by a software library and a controller assembly. The library belongs to the software decomposition; the assembly belongs to the physical decomposition. Link each realization to the logical component. Its allocated functions then remain identifiable if either implementation changes.

## Describe the software code structure

<a id="softwareelement"></a>

`SoftwareElement` is the abstract software-item family. It carries properties such as safety class and complexity that apply across software views. In this family, “software item” means a structural part of a program, not exchanged data.

<a id="softwaresystem"></a>

<a id="softwaremodule"></a>

<a id="softwaresubsystem"></a>

`SoftwareSystem` is the top software item. Group it into `SoftwareSubsystem` elements where that helps, and decompose its code through `SoftwareModule` elements. A module records design responsibility and `moduleKind`, such as item, unit, package, library, code or firmware. Set the properties relevant to that kind, such as implementation language or namespace path.

A `SoftwareModule` does not describe when code runs. It can contribute to a `SoftwareDeploymentUnit` through `PackagedIn`. The built unit and its physical deployment are explained in [Realization](realization.md).

<a id="algorithm"></a>

<a id="datamodel"></a>

<a id="configurationartifact"></a>

`Algorithm` describes a computation, its inputs, outputs and any clinical performance claim. `DataModel` identifies a schema and persistence scope. `ConfigurationArtifact` identifies a versioned configuration input. These records explain implementation content but are not executable functions. All three specialize `MemoPart`, so CR-ONT-077 rejects them as contained children of a software module. Keep these records alongside the software structure. Their ownership is recorded for ontology review.

<a id="dataitem"></a>

`DataItem` is the abstract family for stored or exchanged software data. Specialize it for payloads used in native port features. Do not use it to represent a code module: it describes the content the software handles. To model information that moves between functions as one item with parts, forms and constraints, see [Model the information](functional.md#model-the-data-what-functions-do-to-it-and-how-it-moves). A message definition is not a `DataItem`: it is the wire format, an `InterfaceItem`.

## Describe what runs

<a id="softwarecomponent"></a>

<a id="softwareprocess"></a>

<a id="softwarethread"></a>

<a id="softwaresubprogram"></a>

<a id="firmwarecomponent"></a>

<a id="cloudservice"></a>

<a id="clouddatastore"></a>

`SoftwareComponent` specializes `SoftwareElement` and `AADL::Component` as the root of the SEI Component-and-Connector (runtime) view. Choose its concrete subtype for the execution role:

- `SoftwareProcess` (`:> AADL::Process`) is a protected address space containing threads — the fault-containment boundary cited in IEC 62304 and ISO 14971 safety arguments.
- `SoftwareThread` (`:> AADL::Thread`) is a schedulable unit of concurrent execution carrying AADL `Timing_Properties` and `Thread_Properties` (`Period`, `Deadline`, `Execution_Time`, `Compute_Execution_Time`, `Priority`, `Dispatch_Protocol`). A thread names the module-owned `SoftwareSubprogram`s it invokes via `ref part calledSubprograms`.
- `FirmwareComponent` models bare-metal, bootloader, or supervisor firmware executing directly on a `ProcessingNode`.
- `CloudService` and `CloudDataStore` model networked back-end services (contract, discovery mechanism) and managed stores (storage category, regulated retention policy).
- `SoftwareSubprogram` (`:> SoftwareElement, AADL::Subprogram`) belongs to the Module view, owned by the `SoftwareModule` that defines it.

A code module can support several runtime components, and a runtime component can execute code from several modules (`#refinement dependency`). CR-ONT-077 keeps the Module tree and the C&C tree strictly separate: modules contain modules and subprograms; processes contain threads; neither tree contains the other.

[![The evaluation thread calls evaluateReading in the evaluation module. The process refines that module.](../assets/modeling/thread-call.svg){ .memo-presentation-graphic }](../assets/modeling/thread-call.svg)

```sysml
package condition_monitor_implementation {
    private import memo::*;
    private import ModelingMetadata::*;

    part evaluationModule : SoftwareModule {
        attribute :>> moduleKind = ModuleKind::'library';
        attribute :>> responsibility = "Implement limit evaluation";
        part evaluateReading : SoftwareSubprogram;
    }

    part evaluationProcess : SoftwareProcess {
        attribute :>> addressSpaceIsolated = true;
        part evaluationThread : SoftwareThread {
            attribute :>> responsibility = "Evaluate each acquired reading";
            attribute :>> Dispatch_Protocol = AADL_Project::Supported_Dispatch_Protocols::Periodic as Thread_Properties::Dispatch_Protocol;
            attribute :>> Period = 20 [milli*s];
            attribute :>> Deadline = 20 [milli*s];
            attribute :>> Execution_Time = 4 [milli*s];
            ref :>> calledSubprograms = (evaluationModule.evaluateReading);
        }
    }

    #refinement dependency from evaluationProcess to evaluationModule;
}
```

This distinguishes the code unit from the executing process and thread. [Realization](realization.md) connects the built software to the execution platform (`PackagedIn`, `DeployedOn`, `RunsOn`, `MemoryBinding`).

## Connect software and hardware boundaries

<a id="softwareinterface"></a>

<a id="datainterface"></a>

<a id="componentexchange"></a>

<a id="interfaceitem"></a>

<a id="softwareport"></a>

<a id="softwaredataport"></a>

<a id="softwareeventport"></a>

<a id="softwareeventdataport"></a>

Software boundary ports and interfaces belong to Implementation (`memo_architecture_implementation_software_interfaces`):

- `SoftwarePort` (`:> MemoPort, AADL::Feature`) is the software port base. Its subtypes replace `portCategory`: `SoftwareDataPort` (`:> AADL::DataPort`, alias `DataPort`, sampled latest value), `SoftwareEventPort` (`:> AADL::EventPort`, alias `EventPort`, queued signal), and `SoftwareEventDataPort` (`:> AADL::EventDataPort`, alias `EventDataPort`, queued payload).
- `ComponentExchange` (`:> MemoInterface, AADL::PortConnection`) joins component ports with AADL connection timing semantics.
- `SoftwareInterface` and `DataInterface` are abstract contract families specializing core `MemoInterface`; `InterfaceItem` describes reusable exchanged payloads.

<a id="physicalport"></a>

<a id="physicalinterface"></a>

<a id="physicalflow"></a>

<a id="physicaltransfer"></a>

Hardware boundary ports, interfaces, and transfers also belong to Implementation (`memo_architecture_implementation_hardware_interfaces`):

- `PhysicalPort` (`:> MemoPort, AADL::Feature`) is a physical boundary feature with native direction and typed content. Its subtypes name the technology: analog, digital (serial, USB, Ethernet, video, wireless), discrete, pulse and power. See [Choose a port type](../modeling/hardware.md#choose-a-port-type).
- `PhysicalInterface` joins physical ports and states signaling, medium, voltage/current, and bit-rate contracts.
- `PhysicalTransfer` states the physical quantities crossing a `PhysicalInterface`. Use `ConnectionBinding` in Realization to bind an interface to the `Cable`, `PhysicalConnectorPart`, or `NetworkMedium` (`:> AADL::Bus`) that carries it.

## Record supplied software and composition

<a id="soupsoftwaremodule"></a>

`SOUPSoftwareModule` represents software of unknown provenance under IEC 62304. It can be software developed outside the manufacturer's process or legacy software without development records. It holds what does not change from version to version:

| Attribute | What it says |
| --- | --- |
| `libraryName` | The name code imports and package managers use. |
| `supplier` | Who makes it. |
| `integrationKind` | How software uses it: imported or linked code, a separate process, or an operating system service. |
| `documentationLevel` | The FDA documentation level, basic or enhanced. |
| `riskAcceptance` | What its failure could do, and why that is acceptable. |
| `anomalyReviewRequired` | Whether the supplier's anomaly list has to be evaluated for each version. |
| `sourceCodeAvailable`, `supportPlan` | How it can be maintained, also after its supplier stops supporting it. |
| `licenseExpression`, `packageUrl` | License and package location, on an `OTSSoftwareModule`. |

`complexity`, `safetyClass` and the other attributes of a software module are inherited.

Set `anomalyReviewRequired` to `false` only with a `riskAcceptance` that says why: CR-MED-015 then accepts a version that records no evaluation.

The label is the name people read. `libraryName` is the name that code imports and package managers use. Leave the version out of both: it is the `revision` of each version.

A SOUP item that is made of components nests them, as all software structure does. Software depends on the component it uses, or on the whole item:

[![The toolkit owns two components, widgets and charts, each with its own import name.](../assets/modeling/toolkit.svg){ .memo-presentation-graphic }](../assets/modeling/toolkit.svg)

```sysml
part uiToolkit : OTSSoftwareModule {
    @MemoIdentity { :>> label = "UI toolkit"; }
    attribute :>> libraryName = "uitk";
    part widgets : OTSSoftwareModule { attribute :>> libraryName = "uitk.widgets"; }
    part charts : OTSSoftwareModule { attribute :>> libraryName = "uitk.charts"; }
}
```

Nest the components your software uses, not everything the supplier ships. A component is supplied and versioned with the item that holds it, so it needs no supplier, version or requirement of its own. Give it versions when its supplier releases it apart from the item.

<a id="soupversion"></a>

Each version is a `SOUPVersion`, a release record that is `#ReleaseOf` the module and holds what does change: the version (as `revision`), release date, end of support, checksum and the result of evaluating the supplier's anomaly list. The software that uses the module points at it with `DependsOnSoup`, and a product release `#Contains` the versions it ships:

[![The software depends on a library. A product release contains a particular version of that library.](../assets/modeling/library-version.svg){ .memo-presentation-graphic }](../assets/modeling/library-version.svg)

```sysml
part tlsLibrary : OTSSoftwareModule { attribute :>> supplier = "Example project"; }
part tlsLibrary_3_0 : SOUPVersion { attribute :>> revision = "3.0"; }
#ReleaseOf dependency from tlsLibrary_3_0 to tlsLibrary;
connection : DependsOnSoup connect component ::> pumpSoftware to soupItem ::> tlsLibrary;
#Contains dependency from pumpRelease to tlsLibrary_3_0;
```

To read the list as two tables, declare a `grid` view for each kind. A grid view has a column for each attribute its rows carry and one for each relationship kind its query names. Name `Composes` to list components under the item that holds them:

[![The grid selects version records and the Contains relationships that refer to them.](../assets/modeling/inventory-grid.svg){ .memo-presentation-graphic }](../assets/modeling/inventory-grid.svg)

```sysml
view soupVersions : MemoGridView {
    part :>> selectionQuery {
        attribute :>> includeElementKinds = ("SOUPVersion");
        attribute :>> includeRelationshipKinds = ("Contains");
    }
}
```

`knownAnomalies` is the result of the evaluation, in a sentence or two. Keep the list of anomalies itself as a document, a `DocumentRevision` that the version `#Contains`.

What the item has to do is stated as requirements that it satisfies, and the criteria for passing are on the verification cases of those requirements.

One list of modules and versions can serve several products. A released product contains a version of every SOUP module its software uses (CR-MED-114) and one version of each (CR-MED-115).

<a id="apicall"></a>

### Trace a SOUP function to its calls and tests

What you need from supplied software is a requirement, stated without naming a product. What answers it is a SOUP function: a `ComponentFunction` that satisfies the requirement and is allocated to the module, or the component, that provides it. The calls that carry it out are `APICall`s, each labelled as the supplier names it. The function performs its calls, and each call names the versions it was checked against with `#CallsVersion`:

```sysml
--8<-- "docs/assets/modeling/soup-trace.sysml:function"
```

The tests follow the same two levels. A unit test has the API call as its subject. The test case of the function has the function as its subject and performs the unit tests:

```sysml
--8<-- "docs/assets/modeling/soup-trace.sysml:tests"
```

```text
requirement ◀─ satisfies ─ SOUP function ─ performs ─▶ API call ─ calls version ─▶ SOUP version
                                ▲                          ▲
                             subject                    subject
                                │                          │
                            test case ─── performs ──▶ unit test ─ produces ─▶ test run
```

[Download the whole example](../assets/modeling/soup-trace.sysml), with the library, its version and a test run.

Requirements and failure modes point at the function, so replacing one call with another does not touch them. When you take a new version, check each call against it and add the version to the calls that still hold; the calls that do not name it are the ones left to check or replace. CR-MED-117 reports a call with no version, or one that no SOUP function performs. Model the calls that matter for a requirement, a failure mode or a defect, not every call in the code.

To record something MEMO has no attribute for, specialize the module or `SOUPVersion` and add it there. The rules judge the modules typed by that kind, not the kind itself:

[![ReviewedSoupModule inherits the existing module fields and adds an optional review string.](../assets/modeling/library-review.svg){ .memo-presentation-graphic }](../assets/modeling/library-review.svg)

```sysml
part def ReviewedSoupModule specializes OTSSoftwareModule { attribute legalReview : String[0..1]; }
```

<a id="otssoftwarecomponent"></a>

<a id="otssoftwaremodule"></a>

`OTSSoftwareModule` specializes the module record for off-the-shelf code and adds package and license information. `OTSSoftwareComponent` serves the runtime view of supplied software. A code package and its running component remain separate records.

<a id="sbomentry"></a>

<a id="softwarebillofmaterials"></a>

An SBOM and SOUP are different things. The SBOM lists all software in the device: its own, SOUP, and everything those bring along. SOUP is what the device's software depends on directly, with its requirements, tests and evaluated anomalies.

`SoftwareBillOfMaterials` scopes and versions an inventory. Each `SBOMEntry` identifies a component in that inventory. Connect findings to the actual entry and implementation version. An inventory records composition; it does not replace vulnerability assessment or verification.

## Build the physical product structure

<a id="physicalelement"></a>

<a id="physicalassembly"></a>

<a id="physicalsubassembly"></a>

<a id="hardwareassembly"></a>

<a id="hardwaresystem"></a>

The physical structure describes the units and components built into the product. `PhysicalElement` is its abstract base. Use `PhysicalAssembly` when recording unit-level properties such as protection and reliability. `PhysicalSubassembly` describes an assembly within a larger unit, and `HardwareAssembly` provides the hardware-specific classification.

<a id="hardwaresubsystem"></a>

`HardwareSystem` is the top hardware item of one system, as `SoftwareSystem` is for its software. `HardwareSubsystem` groups hardware inside it. Define the system once, in the logical architecture, and join it to its hardware system and software system with `RealizedBy`:

[![The hardware realizes the pump system. The board belongs to the hardware assembly structure.](../assets/modeling/pump-board.svg){ .memo-presentation-graphic }](../assets/modeling/pump-board.svg)

```sysml
part pumpHardware : HardwareSystem {
    part controlBoard : HardwareAssembly;
}
allocation : RealizedBy allocate pumpSystem to pumpHardware;
```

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
<a id="manufacturingfixture"></a>
<a id="manufacturingtooling"></a>

`MechanicalPart` describes mechanical structure, while `Enclosure` describes a housing. `ManufacturingFixture` and `ManufacturingTooling` capture production fixtures and tooling (molds, dies, jigs) used during fabrication and assembly. `FluidicComponent` handles fluid and `PneumaticComponent` specializes the gas-pressure or gas-flow concern. `OpticalComponent`, `AcousticComponent` and `ThermalComponent` represent light, sound and thermal responsibilities. Their types help state the implementation concern; linked requirements and evidence support performance claims.

<a id="sensor"></a>

<a id="actuator"></a>

`Sensor` is the hardware that acquires a quantity or condition. `Actuator` produces physical action. Keep these parts connected to the functions they realize. A sensing function is a responsibility; the sensor is a chosen physical realization.

## Distinguish the connection from its carrier

<a id="cable"></a>

<a id="physicalconnectorpart"></a>

<a id="networkmedium"></a>

<a id="networkinterface"></a>
<a id="connectorpin"></a>

`Cable`, `PhysicalConnectorPart`, `ConnectorPin`, `NetworkMedium` (`:> AADL::Bus`), and `NetworkInterface` (`:> AADL::Device`, such as an Ethernet NIC or CAN controller) represent physical carriers, network hardware, and connectors. A connector part, pin, or NIC has a physical hardware identity; a port is the boundary feature exposed by its owner. The two are not interchangeable.

The physical interface contract and its transfer are declared alongside hardware in [Connect software and hardware boundaries](#connect-software-and-hardware-boundaries). Use `ConnectionBinding` to record the carrier of a particular interface. This preserves the difference between an agreement, the content transferred and the physical means of transfer.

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

Presentation states use native SysML `state def` / `MemoState` (exhibited on UI elements with `exhibit state`), and UI triggers use native signals/items rather than part-based wrappers. Use the [state machine of a logical component](logical.md#state) when the design needs an executable state and transition model.

<a id="screencapture"></a>

`ScreenCapture` is evidence of an interface version. `CapturesScreen` connects it to the relevant UI. A screenshot can show appearance; assessment or test evidence is still needed for a claim about safe and effective use. Link the applicable user tasks, use errors, controls and validation to explain the interface's role.

The [implementation walkthrough](../tutorials/architecture/implementation/index.md) combines these views in a progressive example. The [implementation API](../sysml-api/index.md#architecture) records the exact declarations.

### RegionBounds

`RegionBounds` stores a region's `x`, `y`, `width` and `height` values. Keep the coordinate system consistent with the screen or capture to which the region belongs; these four numbers alone do not identify a software version or establish that the region is usable.

<!-- element-reference:start -->
## Element reference

<!-- layer-element-overview:start -->
[![All elements in the implementation layer, grouped by purpose, with their SysML kinds and parent types.](../assets/ontology/elements-implementation.svg){ .memo-presentation-graphic }](../assets/ontology/elements-implementation.svg)

[How to read the diagrams](foundations/index.md#how-to-read-the-figures).

[Open the diagram](../assets/ontology/elements-implementation.svg) · [Download the editable diagrams](../assets/ontology/layer-element-overviews.drawio)
<!-- layer-element-overview:end -->

### Software structure and content

| Element | Description | Declaration |
| --- | --- | --- |
| [`SoftwareElement`](#softwareelement) | The abstract software-item family carrying properties shared by software implementation records. | [API](../sysml-api/architecture/implementation/software/structure/memo_software_structure.md#softwareelement) |
| [`SoftwareSystem`](#softwaresystem) | The top-level software item containing its software decomposition. | [API](../sysml-api/architecture/implementation/software/structure/memo_software_structure.md#softwaresystem) |
| [`SoftwareSubsystem`](#softwaresubsystem) | A part of a software system that groups its software and may hold further subsystems. | [API](../sysml-api/architecture/implementation/software/structure/memo_software_structure.md#softwaresubsystem) |
| [`SoftwareModule`](#softwaremodule) | A code item or unit, classified as a module, package, library, firmware or other module kind. | [API](../sysml-api/architecture/implementation/software/structure/memo_software_structure.md#softwaremodule) |
| [`SoftwareSubprogram`](#softwaresubprogram) | A callable sequential code unit (`AADL::Subprogram`), owned by the module that defines it. | [API](../sysml-api/architecture/implementation/software/structure/memo_software_structure.md#softwaresubprogram) |
| [`Algorithm`](#algorithm) | A descriptive record of a computation, its inputs, outputs and performance claims. | [API](../sysml-api/architecture/implementation/software/structure/memo_software_structure.md#algorithm) |
| [`DataModel`](#datamodel) | A schema and its persistence scope. | [API](../sysml-api/architecture/implementation/software/structure/memo_software_structure.md#datamodel) |
| [`ConfigurationArtifact`](#configurationartifact) | A versioned configuration input used by the implementation. | [API](../sysml-api/architecture/implementation/software/structure/memo_software_structure.md#configurationartifact) |
| [`DataItem`](#dataitem) | The abstract item family for stored or exchanged software data. | [API](../sysml-api/architecture/implementation/software/structure/memo_software_structure.md#dataitem) |

### Runtime software

| Element | Description | Declaration |
| --- | --- | --- |
| [`SoftwareComponent`](#softwarecomponent) | The runtime component root (`AADL::Component`) for executing and interacting software elements. | [API](../sysml-api/architecture/implementation/software/runtime/memo_software_runtime.md#softwarecomponent) |
| [`SoftwareProcess`](#softwareprocess) | A protected address space (`AADL::Process`) containing threads. | [API](../sysml-api/architecture/implementation/software/runtime/memo_software_runtime.md#softwareprocess) |
| [`SoftwareThread`](#softwarethread) | A schedulable concurrent thread (`AADL::Thread`) with AADL timing and dispatch properties. | [API](../sysml-api/architecture/implementation/software/runtime/memo_software_runtime.md#softwarethread) |
| [`FirmwareComponent`](#firmwarecomponent) | A bare-metal, bootloader, or supervisor firmware runtime executing on a processing node. | [API](../sysml-api/architecture/implementation/software/runtime/memo_software_runtime.md#firmwarecomponent) |
| [`CloudService`](#cloudservice) | A networked software service with an explicit service contract and discovery mechanism. | [API](../sysml-api/architecture/implementation/software/runtime/memo_software_runtime.md#cloudservice) |
| [`CloudDataStore`](#clouddatastore) | A managed data store with a storage category and regulated retention policy. | [API](../sysml-api/architecture/implementation/software/runtime/memo_software_runtime.md#clouddatastore) |
| [`OTSSoftwareComponent`](#otssoftwarecomponent) | A runtime component supplied as off-the-shelf software. | [API](../sysml-api/architecture/implementation/software/runtime/memo_software_runtime.md#otssoftwarecomponent) |

### Software ports and interfaces

| Element | Description | Declaration |
| --- | --- | --- |
| [`SoftwarePort`](#softwareport) | A software boundary port (`AADL::Feature`) specialized by delivery semantics. | [API](../sysml-api/architecture/implementation/software/interfaces/memo_software_interfaces.md#softwareport) |
| [`SoftwareDataPort`](#softwaredataport) | A sampled data port (`AADL::DataPort`, alias `DataPort`) carrying the latest value without queueing. | [API](../sysml-api/architecture/implementation/software/interfaces/memo_software_interfaces.md#softwaredataport) |
| [`SoftwareEventPort`](#softwareeventport) | A queued event signal port (`AADL::EventPort`, alias `EventPort`) without a data payload. | [API](../sysml-api/architecture/implementation/software/interfaces/memo_software_interfaces.md#softwareeventport) |
| [`SoftwareEventDataPort`](#softwareeventdataport) | A queued event-data port (`AADL::EventDataPort`, alias `EventDataPort`) carrying typed message payloads. | [API](../sysml-api/architecture/implementation/software/interfaces/memo_software_interfaces.md#softwareeventdataport) |
| [`SoftwareInterface`](#softwareinterface) | An abstract interface contract with software API and schema descriptors. | [API](../sysml-api/architecture/implementation/software/interfaces/memo_software_interfaces.md#softwareinterface) |
| [`DataInterface`](#datainterface) | An abstract interface contract for data interaction. | [API](../sysml-api/architecture/implementation/software/interfaces/memo_software_interfaces.md#datainterface) |
| [`ComponentExchange`](#componentexchange) | A concrete port connection (`AADL::PortConnection`) joining component ports. | [API](../sysml-api/architecture/implementation/software/interfaces/memo_software_interfaces.md#componentexchange) |
| [`InterfaceItem`](#interfaceitem) | Reusable boundary content with classification and command-related properties. | [API](../sysml-api/architecture/implementation/software/interfaces/memo_software_interfaces.md#interfaceitem) |

### Supplied software and inventories

| Element | Description | Declaration |
| --- | --- | --- |
| [`SOUPSoftwareModule`](#soupsoftwaremodule) | A software module of unknown provenance that the device's software depends on directly, with supplier and risk information. Its versions are release records. | [API](../sysml-api/architecture/implementation/software/structure/memo_software_structure.md#soupsoftwaremodule) |
| [`OTSSoftwareModule`](#otssoftwaremodule) | An off-the-shelf module with package, license and integrity descriptors. | [API](../sysml-api/architecture/implementation/software/structure/memo_software_structure.md#otssoftwaremodule) |
| [`APICall`](#apicall) | A call our software makes to the API of a SOUP module, tied to the versions it was checked against and performed by a SOUP function. | [API](../sysml-api/architecture/implementation/software/structure/memo_software_structure.md#apicall) |
| [`SoftwareBillOfMaterials`](#softwarebillofmaterials) | A versioned inventory identifying the software composition in scope. | [API](../sysml-api/architecture/implementation/software/structure/memo_software_structure.md#softwarebillofmaterials) |
| [`SBOMEntry`](#sbomentry) | An entry in the list of all software in the device, identifying one software element and its supplied version or package information. | [API](../sysml-api/architecture/implementation/software/structure/memo_software_structure.md#sbomentry) |

### Physical structure

| Element | Description | Declaration |
| --- | --- | --- |
| [`PhysicalElement`](#physicalelement) | The abstract family for physical implementation elements. | [API](../sysml-api/architecture/implementation/hardware/common/memo_hardware_common.md#physicalelement) |
| [`PhysicalAssembly`](#physicalassembly) | Parts built and assessed as a unit, with unit-level protection and reliability properties. | [API](../sysml-api/architecture/implementation/hardware/common/memo_hardware_common.md#physicalassembly) |
| [`PhysicalSubassembly`](#physicalsubassembly) | A physical assembly forming part of a larger assembly. | [API](../sysml-api/architecture/implementation/hardware/common/memo_hardware_common.md#physicalsubassembly) |
| [`HardwareSystem`](#hardwaresystem) | The top-level hardware item containing one system's hardware. | [API](../sysml-api/architecture/implementation/hardware/common/memo_hardware_common.md#hardwaresystem) |
| [`HardwareSubsystem`](#hardwaresubsystem) | A part of a hardware system that groups its hardware and may hold further subsystems. | [API](../sysml-api/architecture/implementation/hardware/common/memo_hardware_common.md#hardwaresubsystem) |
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
| [`ManufacturingFixture`](#manufacturingfixture) | A fixture holding or aligning a part during fabrication, assembly, or test. | [API](../sysml-api/architecture/implementation/hardware/mechanical/memo_hardware_mechanical.md#manufacturingfixture) |
| [`ManufacturingTooling`](#manufacturingtooling) | Production tooling (molds, dies, jigs) used to manufacture parts. | [API](../sysml-api/architecture/implementation/hardware/mechanical/memo_hardware_mechanical.md#manufacturingtooling) |
| [`FluidicComponent`](#fluidiccomponent) | A component handling fluid movement or containment. | [API](../sysml-api/architecture/implementation/hardware/fluidic/memo_hardware_fluidic.md#fluidiccomponent) |
| [`PneumaticComponent`](#pneumaticcomponent) | A fluidic component handling gas pressure or flow. | [API](../sysml-api/architecture/implementation/hardware/fluidic/memo_hardware_fluidic.md#pneumaticcomponent) |
| [`OpticalComponent`](#opticalcomponent) | A component with a specified optical function or wavelength characteristics. | [API](../sysml-api/architecture/implementation/hardware/optical/memo_hardware_optical.md#opticalcomponent) |
| [`AcousticComponent`](#acousticcomponent) | A component providing an acoustic function. | [API](../sysml-api/architecture/implementation/hardware/common/memo_hardware_common.md#acousticcomponent) |
| [`ThermalComponent`](#thermalcomponent) | A component providing a thermal function. | [API](../sysml-api/architecture/implementation/hardware/common/memo_hardware_common.md#thermalcomponent) |
| [`Sensor`](#sensor) | Hardware acquiring a measured quantity or condition, with range and accuracy descriptors. | [API](../sysml-api/architecture/implementation/hardware/sensing/memo_hardware_sensing.md#sensor) |
| [`Actuator`](#actuator) | Hardware producing a physical action. | [API](../sysml-api/architecture/implementation/hardware/sensing/memo_hardware_sensing.md#actuator) |

### Hardware port types

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="analogport"></span>[`AnalogPort`](#analogport) | The quantity itself is the information. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#analogport) |
| <span id="digitalport"></span>[`DigitalPort`](#digitalport) | The information is bits framed by a protocol. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#digitalport) |
| <span id="discreteport"></span>[`DiscretePort`](#discreteport) | One level means one of two states: a switch contact or an enable line. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#discreteport) |
| <span id="pulseport"></span>[`PulsePort`](#pulseport) | The information is in the timing of edges: PWM, step and direction, an encoder. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#pulseport) |
| <span id="powerport"></span>[`PowerPort`](#powerport) | Energy is delivered, not information. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#powerport) |

### Analog ports

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="voltagesignalport"></span>[`VoltageSignalPort`](#voltagesignalport) | A signal carried as a voltage. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#voltagesignalport) |
| <span id="currentloopport"></span>[`CurrentLoopPort`](#currentloopport) | A signal carried as a current, such as 4-20 mA. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#currentloopport) |
| <span id="analogaudioport"></span>[`AnalogAudioPort`](#analogaudioport) | A microphone, line or loudspeaker signal. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#analogaudioport) |
| <span id="vgaport"></span>[`VgaPort`](#vgaport) | Analog video. It is under analog and not under video, which is digital. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#vgaport) |

### Digital ports

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="serialport"></span>[`SerialPort`](#serialport) | A serial line or bus between devices or chips. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#serialport) |
| <span id="usbport"></span>[`UsbPort`](#usbport) | Universal Serial Bus, version not stated. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#usbport) |
| <span id="ethernetport"></span>[`EthernetPort`](#ethernetport) | IEEE 802.3, speed not stated. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#ethernetport) |
| <span id="videoport"></span>[`VideoPort`](#videoport) | A digital display link. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#videoport) |
| <span id="wirelessport"></span>[`WirelessPort`](#wirelessport) | A radio link. The port is the antenna or radio, and nothing is plugged in. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#wirelessport) |

### Serial ports

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="uartport"></span>[`UartPort`](#uartport) | Asynchronous serial at logic level. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#uartport) |
| <span id="rs232port"></span>[`Rs232Port`](#rs232port) | Point-to-point serial, TIA-232. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#rs232port) |
| <span id="rs485port"></span>[`Rs485Port`](#rs485port) | Differential multi-drop serial, TIA-485. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#rs485port) |
| <span id="spiport"></span>[`SpiPort`](#spiport) | Serial Peripheral Interface, end not stated. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#spiport) |
| <span id="i2cport"></span>[`I2cPort`](#i2cport) | Two-wire bus, end not stated. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#i2cport) |
| <span id="canport"></span>[`CanPort`](#canport) | Controller Area Network, ISO 11898. Classical CAN runs at up to 1 Mbit/s. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#canport) |

### SPI ports

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="spicontrollerport"></span>[`SpiControllerPort`](#spicontrollerport) | The end that drives the clock and selects the peripheral. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#spicontrollerport) |
| <span id="spiperipheralport"></span>[`SpiPeripheralPort`](#spiperipheralport) | The end that is clocked and selected. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#spiperipheralport) |

### I2C ports

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="i2ccontrollerport"></span>[`I2cControllerPort`](#i2ccontrollerport) | The end that starts a transfer and drives the clock. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#i2ccontrollerport) |
| <span id="i2ctargetport"></span>[`I2cTargetPort`](#i2ctargetport) | The end that answers to an address. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#i2ctargetport) |

### CAN ports

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="canfdport"></span>[`CanFdPort`](#canfdport) | CAN with a flexible data rate. ISO 11898-2 transceivers run at up to 5 Mbit/s; a faster one states its own. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#canfdport) |

### USB ports

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="usb2port"></span>[`Usb2Port`](#usb2port) | USB 2.0. High speed is 480 Mbit/s; a slower port states its own maximum. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#usb2port) |
| <span id="usb3port"></span>[`Usb3Port`](#usb3port) | USB 3.x, generation not stated. Ports run at up to 5, 10 or 20 Gbit/s. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#usb3port) |
| <span id="usb3gen1port"></span>[`Usb3Gen1Port`](#usb3gen1port) | USB 3.2 Gen 1, also named USB 3.0 and USB 5Gbps. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#usb3gen1port) |
| <span id="usb3gen2port"></span>[`Usb3Gen2Port`](#usb3gen2port) | USB 3.2 Gen 2, also named USB 3.1 Gen 2 and USB 10Gbps. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#usb3gen2port) |
| <span id="usb3gen2x2port"></span>[`Usb3Gen2x2Port`](#usb3gen2x2port) | USB 3.2 Gen 2x2, two lanes, also named USB 20Gbps. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#usb3gen2x2port) |
| <span id="usb4port"></span>[`Usb4Port`](#usb4port) | USB4. Ports run at up to 20, 40 or 80 Gbit/s, so the port states which. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#usb4port) |

### Ethernet ports

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="ethernet100basetxport"></span>[`Ethernet100BaseTxPort`](#ethernet100basetxport) | Fast Ethernet over twisted pair, IEEE 802.3. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#ethernet100basetxport) |
| <span id="ethernet1000basetport"></span>[`Ethernet1000BaseTPort`](#ethernet1000basetport) | Gigabit Ethernet over twisted pair, IEEE 802.3. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#ethernet1000basetport) |
| <span id="ethernet10gbasetport"></span>[`Ethernet10GBaseTPort`](#ethernet10gbasetport) | 10 Gigabit Ethernet over twisted pair, IEEE 802.3. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#ethernet10gbasetport) |
| <span id="ethercatport"></span>[`EtherCatPort`](#ethercatport) | Fieldbus on 100 Mbit/s Ethernet, IEC 61158. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#ethercatport) |
| <span id="profinetport"></span>[`ProfinetPort`](#profinetport) | Industrial Ethernet, IEC 61158. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#profinetport) |
| <span id="ethernetipport"></span>[`EtherNetIpPort`](#ethernetipport) | Common Industrial Protocol over Ethernet, IEC 61158. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#ethernetipport) |

### Video ports

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="hdmiport"></span>[`HdmiPort`](#hdmiport) | HDMI. The version sets the maximum, so the port states it. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#hdmiport) |
| <span id="displayportport"></span>[`DisplayPortPort`](#displayportport) | VESA DisplayPort. The version sets the maximum, so the port states it. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#displayportport) |
| <span id="dviport"></span>[`DviPort`](#dviport) | Digital Visual Interface. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#dviport) |
| <span id="mipidsiport"></span>[`MipiDsiPort`](#mipidsiport) | Display Serial Interface to an embedded panel. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#mipidsiport) |

### Wireless ports

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="wifiport"></span>[`WifiPort`](#wifiport) | IEEE 802.11. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#wifiport) |
| <span id="bluetoothport"></span>[`BluetoothPort`](#bluetoothport) | Bluetooth Classic or Low Energy. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#bluetoothport) |
| <span id="nfcport"></span>[`NfcPort`](#nfcport) | Near-field communication. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#nfcport) |

### Power ports

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="mainspowerport"></span>[`MainsPowerPort`](#mainspowerport) | Alternating current from the building supply. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#mainspowerport) |
| <span id="dcsupplyport"></span>[`DcSupplyPort`](#dcsupplyport) | Direct current from a supply, a battery or another part. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#dcsupplyport) |

### Carriers and connector hardware

| Element | Description | Declaration |
| --- | --- | --- |
| [`Cable`](#cable) | A physical cable carrying an interface between components or assemblies. | [API](../sysml-api/architecture/implementation/hardware/electrical/memo_hardware_electrical.md#cable) |
| [`PhysicalConnectorPart`](#physicalconnectorpart) | Connector hardware with its own physical identity, distinct from a port feature. | [API](../sysml-api/architecture/implementation/hardware/electrical/memo_hardware_electrical.md#physicalconnectorpart) |
| [`ConnectorPin`](#connectorpin) | A physical pin or contact within a connector part, carrying a pin number and signal name. | [API](../sysml-api/architecture/implementation/hardware/electrical/memo_hardware_electrical.md#connectorpin) |
| [`NetworkMedium`](#networkmedium) | A physical medium (`AADL::Bus`) used to carry network communication. | [API](../sysml-api/architecture/implementation/hardware/electrical/memo_hardware_electrical.md#networkmedium) |
| [`NetworkInterface`](#networkinterface) | A physical network interface device (`AADL::Device`), such as an Ethernet NIC or CAN controller. | [API](../sysml-api/architecture/implementation/hardware/electrical/memo_hardware_electrical.md#networkinterface) |

### Hardware ports, interfaces and transfers

| Element | Description | Declaration |
| --- | --- | --- |
| [`PhysicalPort`](#physicalport) | A physical boundary feature (`AADL::Feature`) with native direction and typed content. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#physicalport) |
| [`PhysicalInterface`](#physicalinterface) | A contract joining physical ports and specifying their signaling and medium. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#physicalinterface) |
| [`PhysicalTransfer`](#physicaltransfer) | A concrete named flow between physical producing and consuming features. | [API](../sysml-api/architecture/implementation/hardware/interfaces/memo_hardware_interfaces.md#physicaltransfer) |

### User-interface structure and interaction

| Element | Description | Declaration |
| --- | --- | --- |
| [`UserInterface`](#userinterface) | The implemented interaction surface, including its modality and technology. | [API](../sysml-api/architecture/implementation/ui/memo_ui.md#userinterface) |
| [`UIElement`](#uielement) | A rendered screen, region or control, classified by its form. | [API](../sysml-api/architecture/implementation/ui/memo_ui.md#uielement) |
| [`OperatorInterfaceElement`](#operatorinterfaceelement) | A physical operator control or indication, such as a molded button. | [API](../sysml-api/architecture/implementation/ui/memo_ui.md#operatorinterfaceelement) |
| [`UIAction`](#uiaction) | An operational action specialized for user-interface interaction. | [API](../sysml-api/architecture/implementation/ui/memo_ui.md#uiaction) |
| [`InteractionFlow`](#interactionflow) | A reusable ordered interaction sequence associated with a use case. | [API](../sysml-api/architecture/implementation/ui/memo_ui.md#interactionflow) |

### Interface geometry and evidence

| Element | Description | Declaration |
| --- | --- | --- |
| [`RegionBounds`](#regionbounds) | A structured value describing the bounds of a UI region. | [API](../sysml-api/architecture/implementation/ui/memo_ui.md#regionbounds) |
| [`ScreenCapture`](#screencapture) | Evidence of the appearance of a particular user-interface version. | [API](../sysml-api/architecture/implementation/ui/memo_ui.md#screencapture) |

The [SysML reference](../sysml-api/index.md) also lists relationship definitions and enumeration values.
<!-- element-reference:end -->
