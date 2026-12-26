package memo_examples_sysml_diagram_samples_samples_trace_view {
    private import memo::*;
    // Trace sample for the tables and matrices: requirements, the parts that
    // meet them, the functions those parts carry out, and the cases that verify
    // them. One requirement is met but not verified, so a gap shows.
    private import ScalarValues::*;


    requirement needQuiet : Need {
        attribute :>> needKind = NeedKind::'stakeholder';
        @MemoIdentity { :>> label = "Quiet at night"; }
        doc /* The fan shall not wake a sleeping person. */
    }
    requirement reqNoise : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> label = "Noise limit"; }
        doc /* The fan shall stay below 30 dBA at one metre in night mode. */
    }
    requirement reqSpeed : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> label = "Speed steps"; }
        doc /* The fan shall offer five speed steps. */
    }
    connection : DerivesFrom connect needQuiet to reqNoise;
    connection : DerivesFrom connect needQuiet to reqSpeed;

    part fan : LogicalComponent {
        @MemoIdentity { :>> label = "Fan"; }
        part fanMotor : LogicalComponent { @MemoIdentity { :>> label = "Fan motor"; } }
        part fanControl : LogicalComponent { @MemoIdentity { :>> label = "Fan control"; } }
        part fanBlades : LogicalComponent { @MemoIdentity { :>> label = "Fan blades"; } }
        connection : LogicalConnector connect fanControl to fanMotor { attribute :>> contentKind = FlowContentKind::command; }
        connection : LogicalConnector connect fanMotor to fanBlades { attribute :>> contentKind = FlowContentKind::energy; }
        connection : LogicalConnector connect fanMotor to fanControl { attribute :>> contentKind = FlowContentKind::measurement; }
    }
    satisfy reqNoise by fan.fanBlades;
    satisfy reqSpeed by fan.fanControl;

    action fnSelectSpeed : SystemFunction { @MemoIdentity { :>> label = "Select the speed"; } }
    action fnTurnBlades : SystemFunction { @MemoIdentity { :>> label = "Turn the blades"; } }
    allocate fnSelectSpeed to fan.fanControl;
    allocate fnTurnBlades to fan.fanMotor;

    verification vcNoise : VerificationCase {
        @MemoIdentity { :>> label = "Measure the noise"; }
        attribute :>> methodKind = MemoVerificationMethodKind::test;
        attribute :>> acceptanceCriteria = "Below 30 dBA at one metre in night mode.";
        objective { verify reqNoise; }
        subject verified : Base::Anything[*] = (fan);
    }
}
