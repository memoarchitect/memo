# Implementation or Realization?

- **Implementation is the design:** what you build or buy, authored as nested trees of software, hardware, and UI definitions and usages.
- **Realization is the product as made and run:** what is built from what, and where it runs, authored as allocation links between package-level elements (nothing nests across layers).

## Three placement questions

When deciding where a new element or relationship belongs, ask:

1. **Is it part of what engineers design, code, or buy?** Code modules, subprograms, runtime processes and threads, bare-metal firmware, boards, sensors, actuators, cables, and port/interface contracts belong in **[Implementation](implementation.md)**.
2. **Is it a built artifact, execution host, or placement binding?** Installable binaries/images/bitstreams (`SoftwareDeploymentUnit`), execution hosts (`ProcessingNode`, `MemoryDevice`, `RuntimeEnvironment`), and the allocations connecting them (`BuildsInto`, `DeploysTo`, `DeployedOn`, `MemoryBinding`, `ConnectionBinding`) belong in **[Realization](realization.md)**.
3. **Does it nest inside a software or hardware tree?** Nested composition trees belong in **Implementation** (`SoftwareModule` → `SoftwareSubprogram`; `SoftwareProcess` → `SoftwareThread`; `HardwareAssembly` → `PhysicalComponent`). Realization builds a placement graph out of allocations rather than nesting software inside hardware.

## Where does it go?

| Modeling item | Layer | MEMO kind | Relation to the other layer |
| --- | --- | --- | --- |
| Source module, library, SOUP/OTS package | Implementation (Module view) | `SoftwareModule`, `SOUPSoftwareModule`, `OTSSoftwareModule` | `BuildsInto` → `SoftwareDeploymentUnit` |
| Callable routine inside a module | Implementation (Module view) | `SoftwareSubprogram` (`:> AADL::Subprogram`) | Referenced by `SoftwareThread.calledSubprograms` |
| Protected address space | Implementation (C&C view) | `SoftwareProcess` (`:> AADL::Process`) | `DeployedOn` → `RuntimeEnvironment` or `ProcessingNode` |
| Periodic/sporadic concurrent thread | Implementation (C&C view) | `SoftwareThread` (`:> AADL::Thread`) | `DeployedOn` (directly or via its owning `SoftwareProcess`) |
| Bare-metal bootloader or MCU firmware | Implementation (C&C view) | `FirmwareComponent` | `DeployedOn` → `ProcessingNode` |
| Cloud API service or managed data store | Implementation (C&C view) | `CloudService`, `CloudDataStore` | `DeployedOn` → `Container` / `ProcessingNode` |
| Software ports & port connections | Implementation (Software interfaces) | `SoftwarePort`, `SoftwareDataPort` (`DataPort`), `SoftwareEventPort` (`EventPort`), `SoftwareEventDataPort` (`EventDataPort`), `ComponentExchange` | `ConnectionBinding` → `NetworkMedium` / `Cable` |
| Boards, sensors, actuators, cables, buses, NICs | Implementation (Hardware) | `HardwareAssembly`, `Sensor`, `Actuator`, `Cable`, `NetworkMedium` (`:> AADL::Bus`), `NetworkInterface` (`:> AADL::Device`) | Contains a `ProcessingNode` (nested, or `ContainsPart`); `ConnectionBinding` target |
| Hardware ports, physical interfaces & flows | Implementation (Hardware interfaces) | `PhysicalPort`, `PhysicalInterface`, `PhysicalFlow`, `PhysicalTransfer` | `ConnectionBinding` → `Cable` / `PhysicalConnectorPart` |
| Compiled binary, OCI image, FPGA bitstream | Realization | `SoftwareDeploymentUnit`, `ContainerImage` | `BuildsInto` ← software; `DeploysTo` → `ProcessingNode` |
| CPU, GPU, MCU, FPGA, SoC, cloud host | Realization | `ProcessingNode` (`:> AADL::Processor`) | Contained by a board (nested, or `ContainsPart`); target of `DeploysTo` and `DeployedOn` |
| Physical RAM, NOR flash, EEPROM | Realization | `MemoryDevice` (`:> AADL::Memory`) | Target of `MemoryBinding` |
| OS, shared kernel, RTOS partition, hypervisor, container runtime, container | Realization | `RuntimeEnvironment`, `OperatingSystem`, `OperatingSystemKernel`, `RTOSPartition`, `Hypervisor`, `ContainerRuntime`, `Container` (`:> AADL::VirtualProcessor`) | Recursive `DeployedOn` → `RuntimeEnvironment` or `ProcessingNode` |
| Architectural tier grouping (Application / Middleware / HAL) | Logical (SEI Layered Style) | `Layer` | `InLayer` ← `LogicalComponent` / `SoftwareElement` / `PhysicalElement`; `AllowedToUse` between `Layer`s |

## Pairs that look like duplicates

- **`BuildsInto` + `DeploysTo` vs. `DeployedOn`:** `BuildsInto` → `SoftwareDeploymentUnit` → `DeploysTo` → `ProcessingNode` tracks *supply-chain packaging and installation* (which source code went into which signed image or FPGA bitstream, and which board receives it). `DeployedOn` (`:> AADL::Actual_Processor_Binding`) tracks *runtime execution scheduling* (which process, thread, or container executes on which OS/RTOS partition and processor).
- **`SoftwareModule` vs. `SoftwareProcess` / `SoftwareThread`:** Follow SEI Views and Beyond. Modules decompose source code and IEC 62304 items/units; processes and threads decompose concurrent execution. Neither tree contains the other (enforced by `CR-ONT-077`); link them with `#refinement dependency` and `calledSubprograms`.
- **`HardwareAssembly` (PCB) vs. `ProcessingNode` (MCU/CPU/FPGA):** The PCB is designed and sourced in Implementation; the compute node is an execution target in Realization contained by the board, nested in it or linked with `ContainsPart`.

## Worked pump example

The [embedded infusion pump](../examples/embedded-infusion-pump.md) has three execution targets. Follow each source module to its deployment unit and then to its target. The excerpt also shows how `rtControlLoop` runs on `mcuSafety` through the `rteBareMetal` partition.

[![Each source module builds into an image that deploys to a specific execution resource.](../assets/modeling/pump-images.svg){ .memo-presentation-graphic }](../assets/modeling/pump-images.svg)

```sysml
package infusion_pump_layers_excerpt {
    private import memo::*;
    private import ModelingMetadata::*;

    // ── Implementation: Module view (code) ───────────────────────────────
    part swInfusionControl : SoftwareModule {
        attribute :>> moduleKind = ModuleKind::'item';
        attribute :>> safetyClass = SafetyClassKind::C;
        part subComputeDose : SoftwareSubprogram {
            attribute :>> safetyClass = SafetyClassKind::C;
        }
    }
    part swUiApplication : SoftwareModule { attribute :>> safetyClass = SafetyClassKind::A; }
    part swFpgaInterlock : SoftwareModule {
        attribute :>> moduleKind = ModuleKind::firmware;
        attribute :>> safetyClass = SafetyClassKind::C;
    }

    // ── Implementation: C&C view (runtime) ───────────────────────────────
    part rtControlLoop : SoftwareThread {
        attribute :>> safetyClass = SafetyClassKind::C;
        attribute :>> Dispatch_Protocol = AADL_Project::Supported_Dispatch_Protocols::Periodic as Thread_Properties::Dispatch_Protocol;
        attribute :>> Period = 10 [milli*s];
        attribute :>> Deadline = 10 [milli*s];
        attribute :>> Execution_Time = 2500 [micro*s];
        ref :>> calledSubprograms = (swInfusionControl.subComputeDose);
    }
    part fwBootloader : FirmwareComponent { attribute :>> safetyClass = SafetyClassKind::C; }
    part procUiService : SoftwareProcess {
        attribute :>> addressSpaceIsolated = true;
        part thrUiDisplay : SoftwareThread {
            attribute :>> Dispatch_Protocol = AADL_Project::Supported_Dispatch_Protocols::Periodic as Thread_Properties::Dispatch_Protocol;
            attribute :>> Period = 50 [milli*s];
            attribute :>> Deadline = 50 [milli*s];
            attribute :>> Execution_Time = 12 [milli*s];
        }
    }
    #refinement dependency rtControlLoop to swInfusionControl;
    #refinement dependency procUiService to swUiApplication;

    // ── Realization: packaging and execution platform ────────────────────
    part duControlImage : SoftwareDeploymentUnit;
    part duUiContainerImage : ContainerImage {
        attribute :>> imageReference = "registry.example.com/pump-ui:3.1.0";
        attribute :>> digest = "sha256:3c7a91de2b04";
    }
    part duFpgaBitstream : SoftwareDeploymentUnit;

    part mcuSafety : ProcessingNode {
        attribute :>> nodeKind = ProcessingNodeKind::microcontroller;
        part mcuSafetyFlash : MemoryDevice { attribute :>> capacityMB = 1 [mega*B]; attribute :>> nonVolatile = true; }
    }
    part cpuHost : ProcessingNode { attribute :>> nodeKind = ProcessingNodeKind::CPU; }
    part fpgaSafety : ProcessingNode { attribute :>> nodeKind = ProcessingNodeKind::FPGA; }

    part rteBareMetal : RTOSPartition { attribute :>> timeWindowMs = 10 [milli*s]; }
    part rteLinux : OperatingSystem {
        attribute :>> osFamily = "Linux";
        attribute :>> osVersion = "6.6 LTS";
        part linuxKernel : OperatingSystemKernel { attribute :>> kernelKind = "Linux 6.6"; }
    }
    part rteUiContainer : Container {
        attribute :>> userSpace = "Alpine user space";
        ref :>> image = duUiContainerImage;
    }

    // Packaging chain (including FPGA bitstream)
    allocation : BuildsInto allocate swInfusionControl to duControlImage;
    allocation : DeploysTo allocate duControlImage to mcuSafety;
    allocation : BuildsInto allocate swUiApplication to duUiContainerImage;
    allocation : DeploysTo allocate duUiContainerImage to cpuHost;
    allocation : BuildsInto allocate swFpgaInterlock to duFpgaBitstream;
    allocation : DeploysTo allocate duFpgaBitstream to fpgaSafety;

    // Recursive execution bindings (AADL Actual_Processor_Binding / Actual_Memory_Binding)
    allocation : DeployedOn allocate rteBareMetal to mcuSafety;
    allocation : DeployedOn allocate rtControlLoop to rteBareMetal;
    allocation : DeployedOn allocate fwBootloader to mcuSafety;
    allocation : DeployedOn allocate rteLinux to cpuHost;
    allocation : DeployedOn allocate rteUiContainer to rteLinux;
    allocation : DeployedOn allocate procUiService to rteUiContainer;
    allocation : MemoryBinding allocate rtControlLoop to mcuSafety.mcuSafetyFlash;
}
```
