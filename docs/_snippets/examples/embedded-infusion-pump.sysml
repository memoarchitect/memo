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
    attribute :>> faultContainment = "MPU-protected RTOS partition; safe-state on overrun";
    ref :>> calledSubprograms = (swInfusionControl.subComputeDose);
}

part duControlImage : SoftwareDeploymentUnit {
    @MemoIdentity { :>> providedId = "EIP-DU-001"; :>> label = "Control firmware image"; }
    attribute :>> unitKind = "signed firmware image";
    attribute :>> version = "3.1.0";
    attribute :>> integrityProtection = "signature verified by boot loader";
}

requirement reqControlLoopDeadline : Requirement {
    attribute :>> requirementType = RequirementTypeKind::system;
    @MemoIdentity { :>> providedId = "EIP-REQ-A10"; :>> label = "Control loop within deadline"; }
    doc /* The control loop shall finish each cycle within 10 ms. */
    attribute :>> status = ElementStatusKind::draft;
    require constraint withinDeadline { rtControlLoop.Execution_Time <= 10 [milli*s] }
}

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

#refinement dependency swMotorDriver to swInfusionControl;
#refinement dependency rtControlLoop to swInfusionControl;
#refinement dependency procUiService to swUiApplication;
connection : InLayer connect swInfusionControl to layerApplication;
connection : InLayer connect swUiApplication to layerApplication;
connection : InLayer connect swMotorDriver to layerHal;
connection : InLayer connect swFpgaInterlock to layerHal;
connection : AllowedToUse connect layerApplication to layerHal;
allocation swInfusionControlBuild : BuildsInto allocate swInfusionControl to duControlImage;
allocation swMotorDriverBuild : BuildsInto allocate swMotorDriver to duControlImage;
allocation swUiApplicationBuild : BuildsInto allocate swUiApplication to duUiContainerImage;
allocation swFpgaInterlockBuild : BuildsInto allocate swFpgaInterlock to duFpgaBitstream;
allocation rteBareMetalOnMcu : DeployedOn allocate rteBareMetal to mcuSafety;
allocation rtControlLoopOnRtos : DeployedOn allocate rtControlLoop to rteBareMetal;
allocation fwBootloaderOnMcu : DeployedOn allocate fwBootloader to mcuSafety;
allocation rteLinuxOnCpu : DeployedOn allocate rteLinux to cpuHost;
allocation rteUiContainerOnLinux : DeployedOn allocate rteUiContainer to rteLinux;
allocation procUiServiceOnContainer : DeployedOn allocate procUiService to rteUiContainer;
allocation rtControlLoopMemory : MemoryBinding allocate rtControlLoop to mcuSafety.mcuSafetyFlash;
connection : Mitigates connect rcmControlLoopDeadline to hazMissedControlDeadline;
connection : ControlImplementedBy connect rcmControlLoopDeadline to rtControlLoop;
satisfy reqControlLoopDeadline by rtControlLoop;
connection : ProducesEvidence connect vcControlLoopDeadline to evControlLoopDeadline;
connection : ProducesEvidence connect vcControlLoopDeadline to runControlLoopDeadline1;
connection : ProducesEvidence connect vcAuthoredSwInfusionControl to evAuthoredVcAuthoredSwInfusionControl;
connection : ProducesEvidence connect vcAuthoredSwMotorDriver to evAuthoredVcAuthoredSwMotorDriver;
satisfy reqAuthoredSwInfusionControl by swInfusionControl;
satisfy reqAuthoredSwMotorDriver by swMotorDriver;
connection : DerivesFrom connect needAuthoredSafeOperation to reqAuthoredSwInfusionControl;
connection : DerivesFrom connect needAuthoredSafeOperation to reqAuthoredSwMotorDriver;
connection : DerivesFrom connect needAuthoredSafeOperation to reqControlLoopDeadline;
satisfy reqAuthoredSwInfusionControl by swInfusionControl.swDoseCommandUnit;
connection : ProducesEvidence connect vcAuthoredSwDoseCommandUnit to evAuthoredSwDoseCommandUnit;
