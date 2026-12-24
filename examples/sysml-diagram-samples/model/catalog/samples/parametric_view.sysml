package memo_examples_sysml_diagram_samples_samples_parametric_view {
    private import memo::*;
    // Parametric sample. Quantities of a part are bound to the parameters of a
    // constraint, so the drawing shows what limits what.
    private import ScalarValues::*;
    private import SI::*;
    private import SIPrefixes::*;


    constraint def ResponseBudget specializes MemoConstraint {
        @MemoIdentity { :>> label = "Response budget"; }
        in attribute sensing : DurationValue;
        in attribute acting : DurationValue;
        in attribute limit : DurationValue;
        sensing + acting <= limit
    }

    part leakGuard : LogicalComponent {
        @MemoIdentity { :>> label = "Leak guard"; }
        attribute sensingTime : DurationValue = 40 [milli*s];
        attribute closingTime : DurationValue = 120 [milli*s];
        attribute allowedTime : DurationValue = 200 [milli*s];
        part leakSensor : LogicalComponent { @MemoIdentity { :>> label = "Leak sensor"; } }
        part shutOffValve : LogicalComponent { @MemoIdentity { :>> label = "Shut-off valve"; } }
        assert constraint responseBudget : ResponseBudget {
            in attribute :>> sensing = sensingTime;
            in attribute :>> acting = closingTime;
            in attribute :>> limit = allowedTime;
        }
    }
}
