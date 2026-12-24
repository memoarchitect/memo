package monitor_indication {
    private import memo::*;

    // --8<-- [start:requirement]
    requirement alertResponse : Requirement {
        doc /* While monitoring is active, the monitor shall start the
               indication within one second of classifying a reading
               as abnormal. */
        attribute :>> requirementType = RequirementTypeKind::system;
    }
    // --8<-- [end:requirement]

    // --8<-- [start:signals]
    item def Reading specializes DataItem {
        attribute magnitude : ScalarValues::Real;
    }
    item def AbnormalReading specializes DataItem;
    action acquireReading : ComponentFunction {
        out item sample : Reading;
    }
    action classifyReading : ComponentFunction {
        in item sample : Reading;
        out item detected : AbnormalReading[0..1];
    }
    action indicateCondition : ComponentFunction {
        in item triggerReading : AbnormalReading;
    }
    flow sampleFlow of Reading
        from acquireReading.sample to classifyReading.sample;
    flow detectionFlow of AbnormalReading
        from classifyReading.detected to indicateCondition.triggerReading;
    // --8<-- [end:signals]

    // --8<-- [start:sensor]
    part sensing : LogicalComponent {
        out port readingOut : LogicalPort;
    }
    part controller : LogicalComponent {
        in port readingIn : ~LogicalPort;
    }
    interface readingLink : LogicalInterface
        connect sensing.readingOut to controller.readingIn;
    part temperatureSensor : Sensor {
        attribute :>> measurand = "Temperature";
    }
    allocate acquireReading to sensing;
    allocate classifyReading to controller;
    allocate indicateCondition to controller;
    allocation : RealizedBy allocate sensing to temperatureSensor;
    allocate sampleFlow to readingLink;
    // --8<-- [end:sensor]

    // --8<-- [start:satisfaction]
    satisfy alertResponse by indicateCondition;
    // --8<-- [end:satisfaction]

    // --8<-- [start:case]
    verification responseTest : VerificationCase {
        subject verified : Base::Anything = alertResponse;
        attribute :>> methodKind = MemoVerificationMethodKind::test;
        attribute :>> acceptanceCriteria =
            "With monitoring active, time from classification to indication start is at most 1 s.";
    }
    // --8<-- [end:case]

    // --8<-- [start:run]
    part monitorRelease : ReleaseRecord {
        attribute :>> revision = "1.0.0";
    }
    part responseRun : TestRun {
        ref :>> testedItem = indicateCondition;
        ref :>> testedConfiguration = monitorRelease;
        attribute :>> softwareVersion = "1.0.0";
        attribute delay : MeasuredValue {
            :>> criterion = "Time from classification to indication start";
            :>> value = 0.8 [s];
        }
        attribute :>> measuredValues = (delay);
        attribute :>> verdict = VerificationCases::VerdictKind::pass;
    }
    connection : ProducesEvidence connect responseTest to responseRun;
    // --8<-- [end:run]
}
