package memo_rules_ontology_clinical {
    private import ScalarValues::*;
    private import memo_core_consistency_rules::*;
    private import memo_core_enumerations_core::*;
    private import memo_core_elements::*;
    private import memo_artifacts_standards_traceability::EnforcesClause;
    private import memo_artifacts_standards_iec_62366_1::*;
    private import memo_artifacts_standards_iso_13485::*;
    private import memo_artifacts_standards_iec_62304::*;

    // ─── Operational levels (see the header) ─────────────────────────────

    constraint def UseCaseSubjectIsAtALevelRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-093"; }
        attribute tailoring = RuleTailoringKind::methodology;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "UseCase";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "A use case is declared at a level, and its subject agrees: a clinical use case has an operational entity (the care team, the setting) as its subject, an operational use case a system or a system of systems. A use case of neither type does not say whether it may name a product or carry a number, and a subject of the other level makes the declared type false.";
        attribute predicateExpression = "(conformsTo(ClinicalUseCase) and downstream(hasSubject)->forAll(conformsTo(OperationalEntity))) or (conformsTo(OperationalUseCase) and downstream(hasSubject)->forAll(conformsTo(System) or conformsTo(SystemOfSystems)))";
        constraint { true }
    }
    constraint def LevelOneStepCarriesNoSuccessProbabilityRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-094"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "ScenarioStep";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "How likely a step is to succeed depends on the system it is done with, so a step of a level-1 workflow carries no success probability; it is set on the level-2 activity that refines it. A level-1 step may state its typical time and difficulty: those describe the work, and only the level-2 values are rolled up.";
        attribute predicateExpression = "attributes.plannedSuccessProbability == '' or not((upstream(composes)->exists(conformsTo(ClinicalWorkflow)) or upstream(performs)->exists(upstream(composes)->exists(conformsTo(ClinicalWorkflow))) or upstream(composes)->exists(upstream(performs)->exists(upstream(composes)->exists(conformsTo(ClinicalWorkflow)))) or upstream(variant)->exists(upstream(composes)->exists(conformsTo(ClinicalWorkflow)) or upstream(performs)->exists(upstream(composes)->exists(conformsTo(ClinicalWorkflow))) or upstream(composes)->exists(upstream(performs)->exists(upstream(composes)->exists(conformsTo(ClinicalWorkflow)))))))";
        constraint { true }
    }
    constraint def RealizerOfLevelOneStepIsLevelTwoRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-095"; }
        attribute tailoring = RuleTailoringKind::methodology;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "ScenarioStep";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "Whatever refines a level-1 step is itself at level 2: a level-1 step refined by another level-1 step, or by an activity of no workflow at all, skips the level that names the variant.";
        attribute predicateExpression = "not(downstream(realizes)->exists((upstream(composes)->exists(conformsTo(ClinicalWorkflow)) or upstream(performs)->exists(upstream(composes)->exists(conformsTo(ClinicalWorkflow))) or upstream(composes)->exists(upstream(performs)->exists(upstream(composes)->exists(conformsTo(ClinicalWorkflow)))) or upstream(variant)->exists(upstream(composes)->exists(conformsTo(ClinicalWorkflow)) or upstream(performs)->exists(upstream(composes)->exists(conformsTo(ClinicalWorkflow))) or upstream(composes)->exists(upstream(performs)->exists(upstream(composes)->exists(conformsTo(ClinicalWorkflow)))))))) or (upstream(composes)->exists(conformsTo(OperationalWorkflow)) or upstream(performs)->exists(upstream(composes)->exists(conformsTo(OperationalWorkflow))) or upstream(composes)->exists(upstream(performs)->exists(upstream(composes)->exists(conformsTo(OperationalWorkflow)))) or upstream(variant)->exists(upstream(composes)->exists(conformsTo(OperationalWorkflow)) or upstream(performs)->exists(upstream(composes)->exists(conformsTo(OperationalWorkflow))) or upstream(composes)->exists(upstream(performs)->exists(upstream(composes)->exists(conformsTo(OperationalWorkflow))))))";
        constraint { true }
    }
    constraint def FunctionIsNotPerformedFromLevelOneRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-097"; }
        attribute tailoring = RuleTailoringKind::methodology;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "MemoAction";
        attribute subjectCondition = "conformsTo(SystemFunction) or conformsTo(FunctionalFlow)";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "A system function or a functional flow is performed from a level-2 activity or from a step of a functional flow, never from a level-1 step: level 1 names no product, and a function is what a product does.";
        attribute predicateExpression = "upstream(performs)->forAll(not(conformsTo(ScenarioStep) and (upstream(composes)->exists(conformsTo(ClinicalWorkflow)) or upstream(performs)->exists(upstream(composes)->exists(conformsTo(ClinicalWorkflow))) or upstream(composes)->exists(upstream(performs)->exists(upstream(composes)->exists(conformsTo(ClinicalWorkflow)))) or upstream(variant)->exists(upstream(composes)->exists(conformsTo(ClinicalWorkflow)) or upstream(performs)->exists(upstream(composes)->exists(conformsTo(ClinicalWorkflow))) or upstream(composes)->exists(upstream(performs)->exists(upstream(composes)->exists(conformsTo(ClinicalWorkflow))))))))";
        constraint { true }
    }
    constraint def LevelOneScenarioCarriesNoLikelihoodRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-099"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Scenario";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "How likely a path is differs by platform (a robot and a laparoscopic tower do not convert to open at the same rate), so a scenario of a level-1 workflow carries no likelihood; it is set on the level-2 scenario of each variant.";
        attribute predicateExpression = "attributes.likelihood == '' or not(upstream(composes)->exists(conformsTo(ClinicalWorkflow)))";
        constraint { true }
    }
    constraint def LevelOneWorkflowCarriesNoCostRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-100"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Workflow";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "What a procedure costs apart from its activities (set-up, capital per case) depends on the platform, so a level-1 workflow carries no per-procedure cost; it is set on the workflow of each level-2 variant.";
        attribute predicateExpression = "attributes.perProcedureCost == '' or not(conformsTo(ClinicalWorkflow))";
        constraint { true }
    }
    constraint def WorkflowRealizesUseCaseOfItsLevelRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-103"; }
        attribute tailoring = RuleTailoringKind::methodology;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Workflow";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "A workflow is the analysis of a use case and is at its level: a clinical workflow realizes a clinical use case, an operational workflow an operational use case, and a test workflow organizes verification scenarios. A workflow of the wrong level would carry a number the use case it serves may not, or hide a product from the baseline every variant is compared against.";
        attribute predicateExpression = "conformsTo(TestWorkflow) or (conformsTo(ClinicalWorkflow) and downstream(realizesUseCase)->forAll(conformsTo(ClinicalUseCase))) or (conformsTo(OperationalWorkflow) and downstream(realizesUseCase)->forAll(conformsTo(OperationalUseCase)))";
        constraint { true }
    }
    constraint def ScenarioAndStepAreAtTheirLevelRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-139"; }
        attribute tailoring = RuleTailoringKind::methodology;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "MemoAction";
        attribute subjectCondition = "conformsTo(Scenario) or conformsTo(ScenarioStep)";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "A clinical workflow has clinical scenarios, and those have clinical steps. An operational workflow has operative scenarios, and those have operative actions. The only way from the clinical level to the operational one is a clinical step that an operational workflow refines, so an operative scenario in a clinical workflow, or a clinical step in an operative scenario, joins two levels where there is no link.";
        attribute predicateExpression = "not(conformsTo(ClinicalScenario) and upstream(composes)->exists(conformsTo(OperationalWorkflow))) and not(conformsTo(OperativeScenario) and upstream(composes)->exists(conformsTo(ClinicalWorkflow))) and not(conformsTo(ClinicalStep) and (upstream(composes)->exists(conformsTo(OperativeScenario) or conformsTo(OperativeAction)) or upstream(performs)->exists(conformsTo(OperativeScenario)))) and not(conformsTo(OperativeAction) and (upstream(composes)->exists(conformsTo(ClinicalScenario) or conformsTo(ClinicalStep)) or upstream(performs)->exists(conformsTo(ClinicalScenario))))";
        constraint { true }
    }
    constraint def OperationalWorkflowRefinesAClinicalStepRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-140"; }
        attribute tailoring = RuleTailoringKind::methodology;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "OperationalWorkflow";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "An operational workflow is how one clinical step is done with a system, so what it refines is a clinical step. A workflow that refines a whole clinical workflow or a clinical scenario skips the step, and hides which steps the system takes part in. A clinical step that no operational workflow refines is complete: no system takes part in it.";
        attribute predicateExpression = "downstream(realizes)->forAll(not(conformsTo(ClinicalWorkflow) or conformsTo(ClinicalScenario) or conformsTo(ClinicalUseCase)))";
        constraint { true }
    }
}
