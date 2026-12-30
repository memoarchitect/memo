// Deployment (allocation) view: SoftwareElement packagedIn SoftwareDeploymentUnit;
// SoftwareDeploymentUnit deployedOn ProcessingNode. CR-ONT-113 and CR-ONT-114 report a
// unit deployed nowhere and a module packaged into nothing; nothing checks that a node can
// run what is deployed to it.
//
// Physical containment of a node in a board or enclosure uses native nesting
// (`composes`) or `ContainsPart`. Software reaches a node or runtime through
// `DeployedOn` / `RunsOn`.
package memo_architecture_realization_deployment {
    private import AADL;
    private import memo_core_stdlib_quantities::*;
    private import Metaobjects::SemanticMetadata;
    private import ScalarValues::*;
    // The standard's allocation base, which the two AADL bindings below root
    // on alongside MemoRelationship.
    private import Allocations::Allocation;

    private import memo_core_common::*;
    private import memo_core_enumerations_realization::*;
    private import memo_core_relationships::*;
    private import memo_architecture_implementation_software_structure::*;
    private import memo_architecture_implementation_software_runtime::*;
    private import memo_architecture_implementation_hardware_common::PhysicalComponent;
    private import memo_architecture_realization_physical::*;
    private import memo_architecture_functional_functions::*;
    private import memo_architecture_logical_structure::*;
    private import memo_architecture_implementation_software_interfaces::*;    // ComponentExchange

    part def SoftwareDeploymentUnit specializes MemoPart {
        @MemoIdentity { :>> label = "Software deployment unit"; }
        attribute unitKind : String;
        attribute version : String;
        attribute integrityProtection : String;
        attribute installationMechanism : String;
    }

    // OCI container image — a reproducible packaged deployment artifact built
    // from software modules (`PackagedIn`) and deployed on a node (`DeployedOn`).
    part def ContainerImage specializes SoftwareDeploymentUnit {
        @MemoIdentity { :>> label = "Container image"; }
        // Pullable reference, e.g. "registry.example.com/screening:1.4.0".
        attribute imageReference : String;
        attribute registry : String;
        // Content digest supporting DHF reproducibility arguments.
        attribute digest : String;
        attribute baseImage : String;
    }

    // A step in assembling, integrating, flashing, or packaging a deliverable unit on Realization.
    action def BuildStep specializes MemoAction {
        @MemoIdentity { :>> label = "Build step"; }
        attribute stepOrder : Integer;
        attribute workInstruction : String;
        attribute inspectionRequired : Boolean;
    }

    // Execution environment (OS, kernel, hypervisor, ARINC 653 / RTOS partition,
    // container runtime, or container), specializing AADL::VirtualProcessor
    // (SAE AS5506 §6.2). Stacked recursively via RunsOn onto another
    // RuntimeEnvironment or a ProcessingNode.
    part def RuntimeEnvironment specializes MemoPart, AADL::VirtualProcessor {
        @MemoIdentity { :>> label = "Runtime environment"; }
        attribute environmentKind : String;
        attribute osOrRtos : String;
        attribute providedServices : String;
        ref certificationEvidence : MemoEvidence[0..*];
    }

    // Shared or dedicated OS kernel providing scheduling, namespaces, cgroups,
    // memory isolation, and device drivers underneath host OS processes and
    // containers.
    part def OperatingSystemKernel specializes RuntimeEnvironment {
        @MemoIdentity { :>> label = "Operating system kernel"; }
        attribute kernelKind : String;
        attribute schedulingModel : String;
        attribute isolationMechanisms : String;
        attribute driverSupport : String;
    }

    // Host or guest operating system (Linux, QNX, VxWorks, FreeRTOS) providing
    // process management and optional nested kernel.
    part def OperatingSystem specializes RuntimeEnvironment {
        @MemoIdentity { :>> label = "Operating system"; }
        attribute osFamily : String;
        attribute osVersion : String;
        part kernel : OperatingSystemKernel[0..1];
    }

    // Time- and space-partitioned RTOS execution environment (e.g. ARINC 653
    // or safety-partitioned RTOS).
    part def RTOSPartition specializes RuntimeEnvironment {
        @MemoIdentity { :>> label = "RTOS partition"; }
        attribute timeWindowMs : DurationValue;
        attribute isolationMechanism : String;
    }

    // Virtualization hypervisor hosting guest operating systems or partitions.
    part def Hypervisor specializes RuntimeEnvironment {
        @MemoIdentity { :>> label = "Hypervisor"; }
        attribute hypervisorKind : String;
        attribute virtualizationType : String;
    }

    // Container orchestration / daemon runtime (Docker, containerd, CRI-O,
    // Kubernetes, systemd-nspawn) running on a host OS or node.
    part def ContainerRuntime specializes RuntimeEnvironment {
        @MemoIdentity { :>> label = "Container runtime"; }
        attribute orchestrationPlatform : String;
        attribute runtimeEngine : String;
    }

    // Running OCI container instance with its isolated user space (e.g. Alpine
    // or Ubuntu user space), sharing the host OS kernel and executing one or
    // more SoftwareProcesses via RunsOn.
    part def Container specializes RuntimeEnvironment {
        @MemoIdentity { :>> label = "Container"; }
        attribute containerName : String;
        attribute userSpace : String;
        attribute isolationProfile : String;
        ref part image : ContainerImage[0..1];
    }

    // Software is PACKAGED IN a deployment unit: that is an allocation, and the
    // language has one. Rooted like MemoryBinding / ConnectionBinding below,
    // so the whole deployment family spells allocation the same way. What is
    // packaged in is any software element (IEC 62304's software item): a
    // module, or a runtime component packaged as itself into the image.
    allocation def PackagedIn :> MemoRelationship, Allocations::Allocation {
        @MemoIdentity { :>> label = "Packaged in"; }
        end softwareItem : SoftwareElement :>> source;
        end deploymentUnit : SoftwareDeploymentUnit :>> target;
    }
    abstract connection packagedInLinks : PackagedIn[*];
    metadata def <packagedIn> PackagedInMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::AllocationDefinition;
        :> annotatedElement : SysML::AllocationUsage;
        :>> baseType = packagedInLinks meta SysML::Usage;
    }
    // A logical component is REALIZED BY the hardware or software that implements it. The
    // logical and the implementation architectures are separate structures and stay
    // separate: nothing is nested (a logical component never contains software or a
    // physical part, CR-ONT-078); the two are joined by an allocation, as the language
    // joins structures across domains (SysML-textual-bnf.kebnf:792-801, AllocationDefinition and AllocationUsage) and as SYSMOD
    // does with its `logical2product` allocation, logical architecture to product
    // architecture, logical as the source. The target is any part:
    // a hardware assembly and a software system are both MemoParts.
    allocation def RealizedBy :> MemoRelationship, Allocations::Allocation {
        @MemoIdentity { :>> label = "Realized by"; }
        end logicalComponent : LogicalComponent :>> source;
        end realization : MemoPart :>> target;
    }
    abstract connection realizedByLinks : RealizedBy[*];
    metadata def <realizedBy> RealizedByMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::AllocationDefinition;
        :> annotatedElement : SysML::AllocationUsage;
        :>> baseType = realizedByLinks meta SysML::Usage;
    }
    // Written `allocation x : DeployedOn allocate a to b;`.
    allocation def DeployedOn :> MemoRelationship, Allocations::Allocation {
        @MemoIdentity { :>> label = "Deployed on"; }
        attribute deploymentKind : DeploymentKind;
        end deploymentUnit : SoftwareDeploymentUnit :>> source;
        end node : ProcessingNode :>> target;
    }
    abstract connection deployedOnLinks : DeployedOn[*];
    metadata def <deployedOn> DeployedOnMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::AllocationDefinition;
        :> annotatedElement : SysML::AllocationUsage;
        :>> baseType = deployedOnLinks meta SysML::Usage;
    }
    // ─── AADL bindings (SAE AS5506) ────────────────────────────
    //
    // AADL's analytic power is that EVERYTHING is bound to something, and the
    // binding is where latency, bandwidth and fault propagation accrue.
    // `RunsOn` is `Actual_Processor_Binding` (recursive: software component
    // or runtime environment → runtime environment or processing node).
    // `DeployedOn` is the build-artifact installation link
    // (`SoftwareDeploymentUnit` → `ProcessingNode`, including FPGA bitstreams).
    //
    // Both `RunsOn` and `MemoryBinding` specialize the AADL library's
    // `Deployment_Properties::Actual_*_Binding` alongside `MemoRelationship`
    // (merging the diamond ends explicitly).

    // AADL `Actual_Processor_Binding` (SAE AS5506 §11.3): binds a runtime
    // software component or a nested runtime environment to the runtime
    // environment or processing node that executes it. Ends stay
    // `AADL::Component` to conform to the upstream library; CR-ONT-127 and
    // CR-ONT-128 restrict them to the allowed MEMO kinds.
    allocation def RunsOn :> MemoRelationship, Deployment_Properties::Actual_Processor_Binding {
        @MemoIdentity { :>> label = "Runs on"; }
        end part boundElement : AADL::Component :>> MemoRelationship::source, Deployment_Properties::Actual_Processor_Binding::sw;
        end part executionHost : AADL::Component :>> MemoRelationship::target, Deployment_Properties::Actual_Processor_Binding::hw;
    }
    abstract connection runsOnLinks : RunsOn[*];
    metadata def <runsOn> RunsOnMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::AllocationDefinition;
        :> annotatedElement : SysML::AllocationUsage;
        :>> baseType = runsOnLinks meta SysML::Usage;
    }

    // AADL `Actual_Memory_Binding` (SAE AS5506 §11.3). Which memory a software
    // component's code and data occupy — what makes a memory budget a claim
    // about a device rather than a string.
    allocation def MemoryBinding :> MemoRelationship, Deployment_Properties::Actual_Memory_Binding {
        @MemoIdentity { :>> label = "Memory binding"; }
        attribute bindingKind : String;
        end part boundComponent : SoftwareComponent :>> MemoRelationship::source, Deployment_Properties::Actual_Memory_Binding::sw;
        end part memory : MemoryDevice :>> MemoRelationship::target, Deployment_Properties::Actual_Memory_Binding::hw;
    }
    abstract connection memoryBindingLinks : MemoryBinding[*];
    metadata def <memoryBinding> MemoryBindingMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::AllocationDefinition;
        :> annotatedElement : SysML::AllocationUsage;
        :>> baseType = memoryBindingLinks meta SysML::Usage;
    }

    // Corresponds to AADL `Deployment_Properties::Actual_Connection_Binding`
    // (SAE AS5506 §11.3), kept MEMO-only because the upstream library types its
    // `cnx` end as `AADL::Component` whereas MEMO binds a `MemoInterface`
    // (ComponentExchange or PhysicalInterface) to a `PhysicalComponent`
    // (NetworkMedium, Cable, PhysicalConnectorPart, tube). Ends are the two
    // bases so one binding serves every layer.
    allocation def ConnectionBinding :> MemoRelationship, Allocations::Allocation {
        @MemoIdentity { :>> label = "Connection binding"; }
        attribute allocatedBandwidth : String;
        attribute mediumLatencyMs : DurationValue;
        end boundExchange : MemoInterface :>> source;
        end medium : PhysicalComponent :>> target;
    }
    abstract connection connectionBindingLinks : ConnectionBinding[*];
    metadata def <connectionBinding> ConnectionBindingMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::AllocationDefinition;
        :> annotatedElement : SysML::AllocationUsage;
        :>> baseType = connectionBindingLinks meta SysML::Usage;
    }

    // ─── AADL-style flow modeling (SAE AS5506) ───────────────────────────
    // AADL separates a flow *specification* (declared at a component boundary
    // as source / sink / path through ports) from a flow *implementation*
    // (its routing through subcomponents and connectors), and traces a
    // complete source→sink flow as an *end-to-end flow* across the assembly.
    // MEMO keeps software and hardware as distinct families (SoftwareModule
    // vs ProcessingNode) and analyses the flow across their binding — the same
    // way AADL end-to-end flows account for processor/bus bindings — enabling
    // latency and fault-propagation analysis.
    enum def FlowSpecKind {
        enum source;
        enum sink;
        enum path;
    }
    // A flow declared at a logical component boundary (in-port → out-port).
    part def FlowSpecification specializes MemoPart {
        @MemoIdentity { :>> label = "Flow specification"; }
        attribute flowKind : FlowSpecKind;
        ref inPort : LogicalPort[0..1];
        ref outPort : LogicalPort[0..1];
    }
    // A complete source→sink flow traced across the layers and the software→
    // hardware binding it traverses. `latencyBudgetMs` and `analysisPurpose`
    // (latency | fault-propagation | security) drive the AADL-style analysis.
    //
    // The budget is a property of a data path: the path one piece of data
    // takes through the data flow, from the function that first produces it
    // (`sourceFunction`) to the one that last consumes it (`sinkFunction`).
    // `data` names that piece; the path is the chain of data flows of it, or of
    // a part of it, between the two. The path is not a functional flow, which
    // orders functions for a purpose and may include steps that exchange no
    // data. What belongs to the data itself, such as its age when used, is a
    // constraint asserted on the data.
    part def EndToEndFlow specializes MemoPart {
        @MemoIdentity { :>> label = "End to end flow"; }
        attribute latencyBudgetMs : DurationValue;
        attribute analysisPurpose : String;
        ref item data : DataItem[0..1];
        ref sourceFunction : MemoFunction[0..1];
        ref sinkFunction : MemoFunction[0..1];
        ref logicalSegments : LogicalComponent[0..*];
        // Runtime C&C components (SEI) — the elements actually bound to hardware.
        ref softwareSegments : SoftwareComponent[0..*];
        ref hostNodes : ProcessingNode[0..*];
    }
    // The end-to-end flow is realized by an ordered flow specification, one
    // segment per traversed component boundary (AADL flow-spec → end-to-end).
    connection def FlowComprisesSpec :> MemoRelationship {
        @MemoIdentity { :>> label = "Flow comprises spec"; }
        attribute segmentOrder : Integer;
        end endToEndFlow : EndToEndFlow :>> source;
        end spec : FlowSpecification :>> target;
    }
    abstract connection flowComprisesSpecLinks : FlowComprisesSpec[*];
    metadata def <flowComprisesSpec> FlowComprisesSpecMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = flowComprisesSpecLinks meta SysML::Usage;
    }
    // The flow traverses a software→hardware binding (either a RunsOn
    // allocation or a SoftwareDeploymentUnit); latency accrues here.
    allocation def FlowTraversesBinding :> MemoRelationship, Allocations::Allocation {
        @MemoIdentity { :>> label = "Flow traverses binding"; }
        end endToEndFlow : EndToEndFlow :>> source;
        end bindingTarget :>> target;
    }
    abstract connection flowTraversesBindingLinks : FlowTraversesBinding[*];
    metadata def <flowTraversesBinding> FlowTraversesBindingMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::AllocationDefinition;
        :> annotatedElement : SysML::AllocationUsage;
        :>> baseType = flowTraversesBindingLinks meta SysML::Usage;
    }
}
