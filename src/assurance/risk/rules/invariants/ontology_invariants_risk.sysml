package memo_rules_ontology_risk {
    private import ScalarValues::*;
    private import memo_core_consistency_rules::*;
    private import memo_core_enumerations_core::*;
    private import memo_core_elements::*;
    private import memo_artifacts_standards_traceability::EnforcesClause;
    private import memo_artifacts_standards_iec_62366_1::*;
    private import memo_artifacts_standards_iso_13485::*;
    private import memo_artifacts_standards_iec_62304::*;

    // ─── Assurance coverage ──────────────────────────────────────────────

    // A hazard is analysed for a design: through the trace links (`isTrace`), in either direction,
    // it reaches a function or a part of one of the system's trees, by a risk control implemented
    // there, a requirement satisfied there, a failure mode of a part. Being scoped to a system
    // (`ScopedTo`) says which system's analysis it is in, not what in the design it concerns, so it
    // does not count. No standard clause is recorded: ISO 14971's subclause was not confirmed
    // against the standard's text.
    constraint def HazardReachesSystemRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-120"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Hazard";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "A hazard is tied through its trace links (such as HazardArisesIn, Causes, HasFailureMode, or Mitigates) to a function, operational activity/scenario, or part — not directly to a system. MEMO follows the transitive graph from the function or activity to its system.";
        attribute predicateExpression = "traced()->exists(conformsTo(MemoFunction) or conformsTo(ScenarioStep) or conformsTo(Scenario) or conformsTo(Workflow) or conformsTo(LogicalComponent) or conformsTo(SoftwareElement) or conformsTo(PhysicalElement))";
        constraint { true }
    }

    // ─── Causes ─────────────────────────────────────────────────────────
    //
    // Causes' ends are untyped because its CauseKind spans parts and items
    // (memo_fmea.sysml). These carry what the types cannot.

    constraint def CausesCauseKindRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-082"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Model";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "A cause is a risk-chain element (a failure mode, failure cause, hazard cause or fault-tree event) or a part that originates one (a component, a use error), never a clinical Benefit. A requirement or a behaviour causes nothing.";
        attribute predicateExpression = "sourcesOf(causes)->forAll(conformsTo(RiskItem) or (conformsTo(MemoPart) and not(conformsTo(Benefit))))";
        constraint { true }
    }
    constraint def CausesEffectKindRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-083"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Model";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "An effect is a link in a risk chain, or the fault-tree event a component originates. Not a component, not a requirement.";
        attribute predicateExpression = "targetsOf(causes)->forAll(conformsTo(RiskItem) or conformsTo(FaultTreeNode))";
        constraint { true }
    }

    constraint def ControlImplementedBySourceKindRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-154"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Model";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "Only a risk control is implemented by an element. The source end of ControlImplementedBy must conform to RiskControlMeasure.";
        attribute predicateExpression = "sourcesOf(controlImplementedBy)->forAll(conformsTo(RiskControlMeasure))";
        constraint { true }
    }
}
