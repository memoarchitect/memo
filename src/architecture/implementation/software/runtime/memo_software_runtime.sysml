// Software runtime (component-and-connector) view, matching the SEI Views and
// Beyond distinction between runtime components and implementation modules.
// Runtime structure carries concurrency, scheduling, health monitoring, fault
// containment, and update/rollback semantics, specializing the OMG RTESC AADL
// SysML v2 library (`externals/sysmlv2-aadl`) directly. Module structure lives
// in memo_architecture_implementation_software_structure; allocation lives in
// memo_architecture_realization_deployment.
package memo_architecture_implementation_software_runtime {
    private import AADL;
    private import memo_core_stdlib_quantities::*;
    private import Metaobjects::SemanticMetadata;
    private import ScalarValues::*;

    private import memo_core_elements::*;
    private import memo_core_enumerations_core::*;
    private import memo_core_relationships::*;
    private import memo_architecture_logical_structure::FaultContainmentRegion;
    private import memo_architecture_implementation_software_structure::*;

    // Runtime software component root (SEI C&C view). Specializes AADL::Component
    // so processes, threads, firmware, and OTS services participate uniformly in
    // AADL processor and memory bindings. Real-time dispatch and timing properties
    // (`Period`, `Deadline`, `Compute_Execution_Time`, `Priority`,
    // `Dispatch_Protocol`) are inherited on `SoftwareProcess` / `SoftwareThread`
    // from `AADL::Process` / `AADL::Thread`.
    part def SoftwareComponent specializes SoftwareElement, AADL::Component {
        @MemoIdentity { :>> label = "Software component"; }
        attribute responsibility : String;
        attribute activation : String;
        attribute synchronizationMechanism : String;
        ref sharedResources : MemoPart[0..*];
        // Maximum resident memory allocation in megabytes.  The public name
        // predates MEMO's unit-suffixed scalar convention, so document the
        // unit here rather than silently changing the published feature name.
        attribute memoryBudget : StorageCapacityValue;
        attribute healthMonitoring : String;
        attribute restartPolicy : String;
        ref faultContainment : FaultContainmentRegion[0..1];
        attribute version : String;
        attribute cybersecurityCriticality : CriticalityKind;
        attribute auditable : Boolean;
        attribute updatePolicy : String;
        attribute rollbackPolicy : String;
    }

    // Protected address space (AADL Process, SAE AS5506 §5.6) containing
    // SoftwareThreads. Forms the fault-containment and memory-protection
    // boundary cited in IEC 62304 and ISO 14971 safety arguments.
    part def SoftwareProcess specializes SoftwareComponent, AADL::Process {
        @MemoIdentity { :>> label = "Software process"; }
        attribute addressSpaceIsolated : Boolean;
    }

    // Schedulable concurrent unit of execution (AADL Thread, SAE AS5506 §5.4),
    // owned by a SoftwareProcess. Inherits AADL timing and dispatch properties
    // (`Period`, `Deadline`, `Compute_Execution_Time`, `Priority`,
    // `Dispatch_Protocol`). Names the module-owned subprograms it invokes via
    // `ref part`, keeping module ownership separate from runtime call graphs.
    part def SoftwareThread specializes SoftwareComponent, AADL::Thread {
        @MemoIdentity { :>> label = "Software thread"; }
        ref part calledSubprograms : SoftwareSubprogram[0..*];
    }

    // Bare-metal, bootloader, or supervisor firmware runtime executing directly
    // on a ProcessingNode without a separate OS process abstraction.
    part def FirmwareComponent specializes SoftwareComponent {
        @MemoIdentity { :>> label = "Firmware component"; }
        attribute firmwareKind : String;
    }

    // Storage category for managed or cloud-hosted data stores.
    enum def CloudStorageKind {
        enum relational;
        enum document;
        enum keyValue;
        enum objectStore;
        enum timeSeries;
        enum blockVolume;
    }

    // Networked service (API, microservice, SaMD back-end) deployed onto
    // cloud or managed infrastructure.
    part def CloudService specializes SoftwareComponent {
        @MemoIdentity { :>> label = "Cloud service"; }
        attribute serviceContract : String;
        attribute discoveryMechanism : String;
    }

    // Managed data store (database, object store, time-series store) with an
    // explicit regulated retention policy.
    part def CloudDataStore specializes SoftwareComponent {
        @MemoIdentity { :>> label = "Cloud data store"; }
        attribute storageKind : CloudStorageKind;
        attribute retentionPolicy : String;
    }

    // A runtime service or process that exists only because an OTS module is
    // deployed. Optional: a library the product links normally needs only the
    // module.
    part def OTSSoftwareComponent specializes SoftwareComponent {
        @MemoIdentity { :>> label = "OTS software component"; }
        ref sourceModule : OTSSoftwareModule[0..1];
    }

}
