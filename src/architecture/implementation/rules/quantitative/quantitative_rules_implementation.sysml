package memo_rules_quantitative_implementation {
    private import ScalarValues::*;
    private import memo_core_consistency_rules::*;
    private import memo_core_enumerations_core::*;
    private import memo_core_elements::*;

    constraint def SoftwareThreadExecutionWithinDeadlineRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "QT-004"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "SoftwareThread";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "A software thread whose execution time exceeds its deadline cannot meet it (SAE AS5506 §5.4). Both AADL Timing_Properties durations are compared in one unit whatever each was written in.";
        attribute predicateExpression = "attributes.Execution_Time == '' or attributes.Deadline == '' or Execution_Time <= Deadline";
        constraint { true }
    }
}
