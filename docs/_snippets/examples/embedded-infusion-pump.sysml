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
}

part rtControlLoop : SoftwareComponent {
    attribute :>> runtimeKind = RuntimeKind::task;
    @MemoIdentity { :>> providedId = "EIP-RT-001"; :>> label = "Control loop task"; }
    attribute :>> periodMs = 10 [milli*s];
    attribute :>> deadlineMs = 10 [milli*s];
    attribute :>> wcetMs = 2.5 [milli*s];
    attribute :>> memoryBudget = 96 [mega*B];
    attribute :>> schedulingPolicy = SchedulingPolicyKind::rateMonotonic;
    attribute :>> restartPolicy = "watchdog reset to safe state (pump stopped)";
    attribute :>> faultContainment = "MPU-protected region; safe-state on overrun";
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
    require constraint withinDeadline { rtControlLoop.wcetMs <= 10 [milli*s] }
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
allocation swInfusionControlBuild : BuildsInto allocate swInfusionControl to duControlImage;
allocation : HostedBy allocate rtControlLoop to mcuSafety;
connection : ProvidesEnvironment connect mcuSafety to rteBareMetal;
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
