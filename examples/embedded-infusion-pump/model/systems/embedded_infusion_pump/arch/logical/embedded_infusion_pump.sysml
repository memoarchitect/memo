// Focused example: embedded programmable device — the SEI module and C&C
// views in Implementation plus packaging and AADL execution-platform bindings
// in Realization on a neutral infusion pump (MCU + CPU + FPGA, RTOS partition,
// Linux, container, process/thread/subprogram/firmware, RunsOn, PackagedIn,
// DeployedOn, and ISO 14971 risk trace to the safety-critical control thread).
package memo_examples_embedded_infusion_pump {
    private import memo::*;
    private import ScalarValues::*;
    private import ModelingMetadata::*;


    part def EmbeddedInfusionPumpSystem specializes memo_architecture_logical_structure::System {
        attribute :>> systemBoundaryDescription = "The embedded infusion pump: the system this example models, with the software and hardware that realize it.";
    }
    part embeddedInfusionPump : EmbeddedInfusionPumpSystem;
    // Module view (IEC 62304).
    part swInfusionControl : SoftwareModule {
        attribute :>> moduleKind = ModuleKind::'item';
        @MemoIdentity { :>> providedId = "EIP-SW-001"; :>> label = "Infusion control item"; }
        attribute :>> iec62304Role = "software item, class C";
        attribute :>> safetyClass = SafetyClassKind::C;
        // IEC 62304 5.4.2: a class C item is subdivided into units.
        part swDoseCommandUnit : SoftwareModule {
            attribute :>> moduleKind = ModuleKind::unit;
            @MemoIdentity { :>> providedId = "EIP-SW-003"; :>> label = "Dose command unit"; }
            attribute :>> safetyClass = SafetyClassKind::C;
        }
        // Callable sequential subprogram owned by its defining module (AADL Subprogram).
        part subComputeDose : SoftwareSubprogram {
            @MemoIdentity { :>> providedId = "EIP-SW-004"; :>> label = "Compute dose step"; }
            attribute :>> safetyClass = SafetyClassKind::C;
        }
    }
    part swMotorDriver : SoftwareModule {
        attribute :>> moduleKind = ModuleKind::unit;
        @MemoIdentity { :>> providedId = "EIP-SW-002"; :>> label = "Motor driver unit"; }
        attribute :>> implementationLanguage = "C";
        attribute :>> safetyClass = SafetyClassKind::C;
    }
    part swUiApplication : SoftwareModule {
        attribute :>> moduleKind = ModuleKind::'item';
        @MemoIdentity { :>> providedId = "EIP-SW-005"; :>> label = "UI application module"; }
        attribute :>> implementationLanguage = "C++";
        attribute :>> safetyClass = SafetyClassKind::A;
    }
    part swFpgaInterlock : SoftwareModule {
        attribute :>> moduleKind = ModuleKind::firmware;
        @MemoIdentity { :>> providedId = "EIP-SW-006"; :>> label = "FPGA hardware interlock RTL"; }
        attribute :>> implementationLanguage = "VHDL";
        attribute :>> safetyClass = SafetyClassKind::C;
    }
    #refinement dependency swMotorDriver to swInfusionControl;

    // Runtime (C&C) view — separate tree from modules, linked via #refinement and ref part.
    part rtControlLoop : SoftwareThread {
        @MemoIdentity { :>> providedId = "EIP-RT-001"; :>> label = "Control loop thread"; }
        attribute :>> safetyClass = SafetyClassKind::C;
        attribute :>> Dispatch_Protocol = AADL_Project::Supported_Dispatch_Protocols::Periodic as Thread_Properties::Dispatch_Protocol;
        attribute :>> Period = 10 [milli*s];
        attribute :>> Deadline = 10 [milli*s];
        attribute :>> Execution_Time = 2500 [micro*s];
        attribute :>> Priority = 90 as Thread_Properties::Priority;
        attribute :>> memoryBudget = 96 [mega*B];
        attribute :>> restartPolicy = "watchdog reset to safe state (pump stopped)";
        ref :>> calledSubprograms = (swInfusionControl.subComputeDose);
    }
    #refinement dependency rtControlLoop to swInfusionControl;

    part fwBootloader : FirmwareComponent {
        @MemoIdentity { :>> providedId = "EIP-RT-002"; :>> label = "Signed MCU bootloader"; }
        attribute :>> firmwareKind = "bare-metal verified-boot supervisor";
        attribute :>> safetyClass = SafetyClassKind::C;
    }
    part procUiService : SoftwareProcess {
        @MemoIdentity { :>> providedId = "EIP-RT-003"; :>> label = "Clinician UI process"; }
        attribute :>> addressSpaceIsolated = true;
        attribute :>> safetyClass = SafetyClassKind::A;
        part thrUiDisplay : SoftwareThread {
            @MemoIdentity { :>> providedId = "EIP-RT-004"; :>> label = "Display refresh thread"; }
            attribute :>> safetyClass = SafetyClassKind::A;
            attribute :>> Dispatch_Protocol = AADL_Project::Supported_Dispatch_Protocols::Periodic as Thread_Properties::Dispatch_Protocol;
            attribute :>> Period = 50 [milli*s];
            attribute :>> Deadline = 50 [milli*s];
            attribute :>> Execution_Time = 12 [milli*s];
        }
    }
    #refinement dependency procUiService to swUiApplication;

    // Realization: packaging (PackagedIn -> DeployedOn) and execution platform (RunsOn).
    part duControlImage : SoftwareDeploymentUnit {
        @MemoIdentity { :>> providedId = "EIP-DU-001"; :>> label = "Control firmware image"; }
        attribute :>> unitKind = "signed firmware image";
        attribute :>> version = "3.1.0";
        attribute :>> integrityProtection = "signature verified by boot loader";
    }
    part duUiContainerImage : ContainerImage {
        @MemoIdentity { :>> providedId = "EIP-DU-002"; :>> label = "UI OCI container image"; }
        attribute :>> unitKind = "OCI container image";
        attribute :>> version = "3.1.0";
        attribute :>> imageReference = "registry.example.com/pump-ui:3.1.0";
        attribute :>> registry = "registry.example.com";
        attribute :>> digest = "sha256:3c7a91de2b04";
        attribute :>> baseImage = "alpine:3.20";
        attribute :>> integrityProtection = "signed image digest";
    }
    part duFpgaBitstream : SoftwareDeploymentUnit {
        @MemoIdentity { :>> providedId = "EIP-DU-003"; :>> label = "FPGA interlock bitstream"; }
        attribute :>> unitKind = "signed FPGA bitstream";
        attribute :>> version = "1.2.0";
        attribute :>> integrityProtection = "authenticated configuration flash";
    }
    part mcuSafety : ProcessingNode {
        @MemoIdentity { :>> providedId = "EIP-HW-001"; :>> label = "Safety MCU"; }
        attribute :>> nodeKind = ProcessingNodeKind::microcontroller;
        attribute :>> realTimeCapable = true;
        attribute :>> supportsContainerization = false;
        part mcuSafetyFlash : MemoryDevice {
            @MemoIdentity { :>> providedId = "EIP-MEM-001"; :>> label = "Safety MCU internal flash"; }
            attribute :>> memoryKind = "ECC NOR flash";
            attribute :>> capacityMB = 1 [mega*B];
            attribute :>> nonVolatile = true;
        }
    }
    part cpuHost : ProcessingNode {
        @MemoIdentity { :>> providedId = "EIP-HW-002"; :>> label = "Application CPU"; }
        attribute :>> nodeKind = ProcessingNodeKind::CPU;
        attribute :>> realTimeCapable = false;
        attribute :>> supportsContainerization = true;
        part cpuHostRam : MemoryDevice {
            @MemoIdentity { :>> providedId = "EIP-MEM-002"; :>> label = "Application CPU LPDDR4"; }
            attribute :>> memoryKind = "LPDDR4";
            attribute :>> capacityMB = 2048 [mega*B];
            attribute :>> nonVolatile = false;
        }
    }
    part fpgaSafety : ProcessingNode {
        @MemoIdentity { :>> providedId = "EIP-HW-003"; :>> label = "Safety interlock FPGA"; }
        attribute :>> nodeKind = ProcessingNodeKind::FPGA;
        attribute :>> realTimeCapable = true;
        attribute :>> supportsContainerization = false;
    }
    part rteBareMetal : RTOSPartition {
        @MemoIdentity { :>> providedId = "EIP-RTE-001"; :>> label = "Static RTOS safety partition"; }
        attribute :>> environmentKind = "RTOS partition";
        attribute :>> osOrRtos = "static-priority RTOS, no dynamic allocation";
        attribute :>> timeWindowMs = 10 [milli*s];
        attribute :>> isolationMechanism = "MPU spatial and temporal partition";
    }
    part rteLinux : OperatingSystem {
        @MemoIdentity { :>> providedId = "EIP-RTE-002"; :>> label = "Embedded Linux"; }
        attribute :>> environmentKind = "OS";
        attribute :>> osOrRtos = "Linux 6.6 LTS";
        attribute :>> osFamily = "Linux";
        attribute :>> osVersion = "6.6 LTS";
        part linuxKernel : OperatingSystemKernel {
            @MemoIdentity { :>> providedId = "EIP-RTE-004"; :>> label = "Embedded Linux kernel"; }
            attribute :>> kernelKind = "Linux 6.6";
            attribute :>> schedulingModel = "CFS + RT priorities";
            attribute :>> isolationMechanisms = "namespaces, cgroups v2";
            attribute :>> driverSupport = "display, touch, network";
        }
    }
    part rteUiContainer : Container {
        @MemoIdentity { :>> providedId = "EIP-RTE-003"; :>> label = "UI container"; }
        attribute :>> environmentKind = "OCI container";
        attribute :>> containerName = "pump-ui";
        attribute :>> userSpace = "Alpine user space";
        attribute :>> isolationProfile = "unprivileged namespace + cgroups";
        ref :>> image = duUiContainerImage;
    }

    // SEI Layered Style: logical architectural layers grouping software modules
    // and runtime elements without changing their ownership trees.
    part layerApplication : Layer {
        @MemoIdentity { :>> providedId = "EIP-LAY-001"; :>> label = "Application layer"; }
        attribute :>> responsibility = "Infusion therapy control and clinician user interface.";
        attribute :>> layerOrder = 1;
        attribute :>> strict = true;
    }
    part layerHal : Layer {
        @MemoIdentity { :>> providedId = "EIP-LAY-002"; :>> label = "Hardware abstraction layer"; }
        attribute :>> responsibility = "Motor drive and FPGA interlock hardware drivers.";
        attribute :>> layerOrder = 2;
        attribute :>> strict = true;
    }
    connection : InLayer connect swInfusionControl to layerApplication;
    connection : InLayer connect swUiApplication to layerApplication;
    connection : InLayer connect swMotorDriver to layerHal;
    connection : InLayer connect swFpgaInterlock to layerHal;
    connection : AllowedToUse connect layerApplication to layerHal;
    allocation swInfusionControlBuild : PackagedIn allocate swInfusionControl to duControlImage;
    allocation swMotorDriverBuild : PackagedIn allocate swMotorDriver to duControlImage;
    allocation swUiApplicationBuild : PackagedIn allocate swUiApplication to duUiContainerImage;
    allocation swFpgaInterlockBuild : PackagedIn allocate swFpgaInterlock to duFpgaBitstream;
    allocation duControlImageDeployment : DeployedOn allocate duControlImage to mcuSafety {
        attribute :>> deploymentKind = DeploymentKind::embedded;
    }
    allocation duUiContainerDeployment : DeployedOn allocate duUiContainerImage to cpuHost {
        attribute :>> deploymentKind = DeploymentKind::containerized;
    }
    allocation duFpgaBitstreamDeployment : DeployedOn allocate duFpgaBitstream to fpgaSafety {
        attribute :>> deploymentKind = DeploymentKind::embedded;
    }
    allocation rteBareMetalOnMcu : RunsOn allocate rteBareMetal to mcuSafety;
    allocation rtControlLoopOnRtos : RunsOn allocate rtControlLoop to rteBareMetal;
    allocation fwBootloaderOnMcu : RunsOn allocate fwBootloader to mcuSafety;
    allocation rteLinuxOnCpu : RunsOn allocate rteLinux to cpuHost;
    allocation rteUiContainerOnLinux : RunsOn allocate rteUiContainer to rteLinux;
    allocation procUiServiceOnContainer : RunsOn allocate procUiService to rteUiContainer;
    allocation rtControlLoopMemory : MemoryBinding allocate rtControlLoop to mcuSafety.mcuSafetyFlash;

    // ISO 14971 safety trace to the safety-critical control thread.
    item hazMissedControlDeadline : Hazard {
        @MemoIdentity { :>> providedId = "EIP-HAZ-001"; :>> label = "Uncontrolled infusion rate on missed control deadline"; }
        attribute :>> hazardType = HazardTypeKind::drugDeliveryError;
        attribute :>> severity = SeverityKind::critical;
    }
    part rcmControlLoopDeadline : RiskControlMeasure {
        @MemoIdentity { :>> providedId = "EIP-RCM-001"; :>> label = "Bounded periodic control loop in isolated RTOS partition"; }
        attribute :>> controlKind = RiskControlKind::protectiveMeasure;
    }
    connection : Mitigates connect rcmControlLoopDeadline to hazMissedControlDeadline;
    connection : ControlImplementedBy connect rcmControlLoopDeadline to rtControlLoop;
    // The deadline as a requirement a tool can check: a typed `require constraint` beside the statement.
    requirement reqControlLoopDeadline : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "EIP-REQ-A10"; :>> label = "Control loop within deadline"; }
        doc /* The control loop shall finish each cycle within 10 ms. */
        attribute :>> status = ElementStatusKind::draft;
        require constraint withinDeadline { rtControlLoop.Execution_Time <= 10 [milli*s] }
    }
    satisfy reqControlLoopDeadline by rtControlLoop;
    verification vcControlLoopDeadline : VerificationCase {
        @MemoIdentity { :>> providedId = "EIP-VC-A10"; :>> label = "Verify control loop deadline"; }
        attribute :>> methodKind = MemoVerificationMethodKind::test;
        attribute :>> acceptanceCriteria = "worst-case execution time within the deadline";
        attribute :>> testLevel = TestLevelKind::unit;
        attribute :>> testEnvironment = TestEnvironmentKind::bench;
        attribute :>> worstCaseCondition = "all three pump channels active with the display refreshing";
        assert constraint wcetWithinBudget { rtControlLoop.Execution_Time <= rtControlLoop.Deadline }
        subject verified : Base::Anything[*] = (rtControlLoop, rcmControlLoopDeadline);
    }
    // Illustrative: authored for this example, not the record of a real analysis.
    part evControlLoopDeadline : MemoEvidence {
        attribute :>> evidenceKind = EvidenceKind::evidence;
        @MemoIdentity { :>> providedId = "EIP-EV-A10"; :>> label = "Verify control loop deadline report"; }
        attribute :>> evidenceType = "timing analysis report";
        attribute :>> resultSummary = "Illustrative result: the worst-case execution time is within the deadline.";
    }
    connection : ProducesEvidence connect vcControlLoopDeadline to evControlLoopDeadline;
    // Illustrative: authored for this example, not the record of a real run.
    part runControlLoopDeadline1 : TestRun {
        attribute :>> evidenceKind = EvidenceKind::testArtifact;
        @MemoIdentity { :>> providedId = "EIP-RUN-A10-1"; :>> label = "VerifyControlLoopDeadline, run 1"; }
        attribute :>> verdict = VerificationCases::VerdictKind::pass;
        attribute :>> executedAt { :>> val = "2026-10-20T09:30:00Z" as Time::Iso8601DateTimeEncoding; }
        attribute :>> softwareVersion = "1.4.2";
        attribute measuredWcet : MeasuredValue {
            :>> criterion = "control loop WCET";
            :>> value = 2.4 [milli*s];
        }
        attribute :>> measuredValues = (measuredWcet);
        ref :>> testedItem = (rtControlLoop);
    }
    connection : ProducesEvidence connect vcControlLoopDeadline to runControlLoopDeadline1;
    // Illustrative: authored for this example, not the record of a real evaluation.
    verification vcAuthoredSwInfusionControl : VerificationCase {
        @MemoIdentity { :>> providedId = "EIP-VC-A01"; :>> label = "Verify infusion control item"; }
        attribute :>> methodKind = MemoVerificationMethodKind::test;
        attribute :>> acceptanceCriteria = "unit, integration and system tests of 'Infusion control item' with the coverage IEC 62304 requires for software safety class C";
        subject verified : Base::Anything[*] = (swInfusionControl);
    }
    // Illustrative: authored for this example, not the record of a real evaluation.
    verification vcAuthoredSwMotorDriver : VerificationCase {
        @MemoIdentity { :>> providedId = "EIP-VC-A02"; :>> label = "Verify motor driver unit"; }
        attribute :>> methodKind = MemoVerificationMethodKind::test;
        attribute :>> acceptanceCriteria = "unit, integration and system tests of 'Motor driver unit' with the coverage IEC 62304 requires for software safety class C";
        subject verified : Base::Anything[*] = (swMotorDriver);
    }
    // Illustrative: authored for this example, not the record of a real test run.
    part evAuthoredVcAuthoredSwInfusionControl : MemoEvidence {
        attribute :>> evidenceKind = EvidenceKind::evidence;
        @MemoIdentity { :>> providedId = "EIP-EV-A01"; :>> label = "Verify infusion control item report"; }
        attribute :>> evidenceType = "test report";
        attribute :>> resultSummary = "Illustrative result: the acceptance criteria are met.";
    }
    connection : ProducesEvidence connect vcAuthoredSwInfusionControl to evAuthoredVcAuthoredSwInfusionControl;
    // Illustrative: authored for this example, not the record of a real test run.
    part evAuthoredVcAuthoredSwMotorDriver : MemoEvidence {
        attribute :>> evidenceKind = EvidenceKind::evidence;
        @MemoIdentity { :>> providedId = "EIP-EV-A02"; :>> label = "Verify motor driver unit report"; }
        attribute :>> evidenceType = "test report";
        attribute :>> resultSummary = "Illustrative result: the acceptance criteria are met.";
    }
    connection : ProducesEvidence connect vcAuthoredSwMotorDriver to evAuthoredVcAuthoredSwMotorDriver;
    // Illustrative: authored for this example.
    requirement reqAuthoredSwInfusionControl : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "EIP-REQ-A01"; :>> label = "Infusion control item requirement"; }
        doc /* The software item InfusionControlItem shall perform the function allocated to it in the software architecture. */
        attribute :>> status = ElementStatusKind::draft;
    }
    satisfy reqAuthoredSwInfusionControl by swInfusionControl;
    // Illustrative: authored for this example.
    requirement reqAuthoredSwMotorDriver : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "EIP-REQ-A02"; :>> label = "Motor driver unit requirement"; }
        doc /* The software item MotorDriverUnit shall perform the function allocated to it in the software architecture. */
        attribute :>> status = ElementStatusKind::draft;
    }
    satisfy reqAuthoredSwMotorDriver by swMotorDriver;
    // Illustrative: authored for this example.
    requirement needAuthoredSafeOperation : Need {
        attribute :>> needKind = NeedKind::'stakeholder';
        @MemoIdentity { :>> providedId = "EIP-NEED-A01"; :>> label = "Safe operation"; }
        doc /* The device shall operate safely and as intended. */
        attribute :>> priority = "high";
    }
    connection : DerivesFrom connect needAuthoredSafeOperation to reqAuthoredSwInfusionControl;
    connection : DerivesFrom connect needAuthoredSafeOperation to reqAuthoredSwMotorDriver;
    connection : DerivesFrom connect needAuthoredSafeOperation to reqControlLoopDeadline;
    // Illustrative: authored for this example, not the record of a real evaluation.
    satisfy reqAuthoredSwInfusionControl by swInfusionControl.swDoseCommandUnit;
    verification vcAuthoredSwDoseCommandUnit : VerificationCase {
        @MemoIdentity { :>> providedId = "EIP-VC-A03"; :>> label = "Verify dose command unit"; }
        attribute :>> methodKind = MemoVerificationMethodKind::test;
        attribute :>> acceptanceCriteria = "unit, integration and system tests of DoseCommandUnit with the coverage IEC 62304 requires for software safety class C";
        subject verified : Base::Anything[*] = (swInfusionControl.swDoseCommandUnit);
    }
    part evAuthoredSwDoseCommandUnit : MemoEvidence {
        attribute :>> evidenceKind = EvidenceKind::evidence;
        @MemoIdentity { :>> providedId = "EIP-EV-A03"; :>> label = "Verify dose command unit report"; }
        attribute :>> evidenceType = "test report";
        attribute :>> resultSummary = "Illustrative result: the acceptance criteria are met.";
    }
    connection : ProducesEvidence connect vcAuthoredSwDoseCommandUnit to evAuthoredSwDoseCommandUnit;
    // Illustrative: authored for this example, not the record of a real evaluation.
    verification vcAuthoredSwFpgaInterlock : VerificationCase {
        @MemoIdentity { :>> providedId = "EIP-VC-A04"; :>> label = "Verify FPGA hardware interlock"; }
        attribute :>> methodKind = MemoVerificationMethodKind::test;
        attribute :>> acceptanceCriteria = "simulation and bench tests of the FPGA interlock with the coverage IEC 62304 requires for software safety class C";
        subject verified : Base::Anything[*] = (swFpgaInterlock);
    }
    part evAuthoredSwFpgaInterlock : MemoEvidence {
        attribute :>> evidenceKind = EvidenceKind::evidence;
        @MemoIdentity { :>> providedId = "EIP-EV-A04"; :>> label = "Verify FPGA hardware interlock report"; }
        attribute :>> evidenceType = "test report";
        attribute :>> resultSummary = "Illustrative result: the acceptance criteria are met.";
    }
    connection : ProducesEvidence connect vcAuthoredSwFpgaInterlock to evAuthoredSwFpgaInterlock;
}
