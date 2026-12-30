// Execution-platform elements of the physical architecture: the compute nodes
// and memory devices software runs on. The broader physical taxonomy lives in
// memo_architecture_implementation_hardware_structure, and hardware ports and
// interfaces live in memo_architecture_implementation_hardware_interfaces.
package memo_architecture_realization_physical {
    private import AADL;
    private import memo_core_stdlib_quantities::*;
    private import ScalarValues::*;

    private import memo_core_elements::*;
    private import memo_core_enumerations_realization::*;
    // For PhysicalElement: a processing node and a memory device ARE physical
    // things — a board and a chip — and specialized MemoPart directly only
    // because the physical family had no shared root until CR-ONT-079 needed
    // one. Their home package reflects their ROLE (deployment target), not
    // their nature.
    private import memo_architecture_implementation_hardware_common::PhysicalElement;
    private import memo_architecture_logical_structure::IsolationBoundary;

    // Physical compute node (CPU, MCU, FPGA, SoC, cloud host), specializing
    // AADL::Processor (SAE AS5506 §6.1). Operating systems, hypervisors, and
    // RTOS partitions are modeled as RuntimeEnvironments bound via RunsOn to the node,
    // and physical RAM/flash as nested or hosted MemoryDevices.
    part def ProcessingNode specializes PhysicalElement, AADL::Processor {
        @MemoIdentity { :>> label = "Processing node"; }
        attribute nodeKind : ProcessingNodeKind;
        attribute processorArchitecture : String;
        ref safetyPartition : IsolationBoundary[0..1];
        attribute redundancyKind : String;
        // Capabilities relevant to deployment feasibility checks.
        attribute supportsContainerization : Boolean;
        attribute realTimeCapable : Boolean;
    }

    // Physical storage/memory device (RAM, flash, EEPROM, NVMe), specializing
    // AADL::Memory (SAE AS5506 §6.3).
    part def MemoryDevice specializes PhysicalElement, AADL::Memory {
        @MemoIdentity { :>> label = "Memory device"; }
        attribute memoryKind : String;
        attribute capacityMB : StorageCapacityValue;
        attribute nonVolatile : Boolean;
    }
}
