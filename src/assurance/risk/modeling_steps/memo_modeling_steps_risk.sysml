// The modeling steps of the safety and risk discipline: its rows on the method map, the work done there, and the steps with what
// completes each. A methodology uses them by importing this package.
package memo_modeling_steps_risk {
    private import ScalarValues::*;
    private import memo_core_elements::*;
    private import memo_core_enumerations_core::*;
    private import memo_viewpoints_stakeholders_concerns::*;
    private import memo_modeling_steps::*;
    private import memo_viewpoints_catalog_risk::*;
    private import memo_viewpoints_risk_risk_viewpoint::*;

    // ── On the method map ────────────────────────────────────────────────────

    part disciplineSafetyRisk : MethodLayer {
        attribute :>> elementKinds = ("FMEAWorksheet", "FailureMode", "FailureEffect", "FailureCause", "DetectionMethod", "FMEAAction", "FaultTree", "FaultTreeNode", "MinimalCutSet", "HAZOPStudy", "HAZOPNode", "HAZOPDeviation", "ReasonablyForeseeableMisuse", "Risk", "ResidualRisk", "RiskMatrix", "SafetyRelatedCharacteristic", "RiskItem", "Hazard", "SequenceOfEvents", "HazardCause", "HazardousSituation", "Harm", "RiskControlMeasure", "Benefit", "OverallResidualRiskEvaluation", "PostMarketSurveillance", "RiskAnalysisEssentialPerformance", "RiskAnalysisAdverseEvent", "RiskAnalysisClinicalStudyHazard");
        @MemoIdentity { :>> providedId = "ROW-ASR-2"; :>> label = "Safety and risk"; }
        doc /* What can go wrong, and how it is controlled. */
        attribute :>> axis = MethodAxisKind::assurance;
        attribute :>> stages = (WorkflowStageKind::risk);
        ref :>> layerViewpoints = (vpRiskChain, riskViewpoint);
        attribute :>> standardReference = "ISO 14971";
        attribute :>> linkDescription = "hazards from Operational scenarios · failure modes in Functional · controls placed in Logical and Implementation";
        attribute :>> importable = true;
    }

    // ── Steps ────────────────────────────────────────────────────────────────

    action stepSosHazards : ModelingStep {
        @MemoIdentity { :>> providedId = "STEP-SOS-07"; :>> label = "Identify the hazards of the systems together"; }
        attribute :>> stage = WorkflowStageKind::risk;
        attribute :>> level = MethodLevelKind::systemOfSystems;
        ref :>> role = safetyEngineer;
        ref :>> guideViewpoint = vpRiskChain;
        attribute :>> inputKinds = ("OperativeScenario");
        attribute :>> outputKinds = ("Hazard");
        attribute :>> objectiveDescription = "Identify the hazards that arise only from the systems working together, and control each.";
        attribute :>> entryCriteria = "The systems and their interfaces help.";
        attribute :>> exitCriteria = "Each hazard of the combination has a control.";
    }
    #LinkedWhen dependency from stepSosHazards to memo_rules_closure_risk::HazardMitigationRule;

    action stepSysRisk : ModelingStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-21"; :>> label = "Identify the hazards"; }
        attribute :>> stage = WorkflowStageKind::risk;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = safetyEngineer;
        ref :>> guideViewpoint = vpRiskChain;
        attribute :>> inputKinds = ("OperativeScenario");
        attribute :>> outputKinds = ("Hazard");
        attribute :>> objectiveDescription = "Imported or found here, each hazard needs the scenario it arises in. Walk a scenario task by task and ask what could hurt the patient, the operator or a bystander.";
        attribute :>> entryCriteria = "Nothing: start here, or import a hazard list.";
        attribute :>> exitCriteria = "Each hazard has its scenario.";
    }

    action stepSysHarm : ModelingStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-22"; :>> label = "Describe how harm happens"; }
        attribute :>> stage = WorkflowStageKind::risk;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = safetyEngineer;
        ref :>> guideViewpoint = vpRiskChain;
        attribute :>> outputKinds = ("HazardousSituation", "Harm");
        attribute :>> objectiveDescription = "For each hazard, the hazardous situation it leads to and the harm that can follow.";
        attribute :>> entryCriteria = "Hazards exist.";
        attribute :>> exitCriteria = "Each hazard has its hazardous situation.";
    }
    #DoneWhen dependency from stepSysHarm to memo_rules_closure_risk::HazardHasSituationRule;

    action stepSysRiskEstimate : ModelingStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-23"; :>> label = "Estimate the risk"; }
        attribute :>> stage = WorkflowStageKind::risk;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = safetyEngineer;
        ref :>> guideViewpoint = vpRiskChain;
        attribute :>> outputKinds = ("Risk");
        attribute :>> objectiveDescription = "Estimate the probability and severity of each harm against the risk matrix.";
        attribute :>> entryCriteria = "Hazardous situations exist.";
        attribute :>> exitCriteria = "Each risk is estimated.";
    }
    #DoneWhen dependency from stepSysRiskEstimate to memo_rules_closure_risk::RiskEstimateRule;

    action stepSysRiskControls : ModelingStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-24"; :>> label = "Decide the controls"; }
        attribute :>> stage = WorkflowStageKind::risk;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = safetyEngineer;
        ref :>> guideViewpoint = vpRiskChain;
        attribute :>> outputKinds = ("RiskControlMeasure");
        attribute :>> objectiveDescription = "Decide how each hazard is controlled: by design, by protection, or by information. A control is placed in the design by the team that owns it.";
        attribute :>> entryCriteria = "Hazards exist.";
        attribute :>> exitCriteria = "Each hazard has a control.";
    }
    #LinkedWhen dependency from stepSysRiskControls to memo_rules_closure_risk::HazardMitigationRule;

    action stepSysResidualRisk : ModelingStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-25"; :>> label = "Evaluate residual risk"; }
        attribute :>> stage = WorkflowStageKind::risk;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = safetyEngineer;
        ref :>> guideViewpoint = vpRiskChain;
        attribute :>> outputKinds = ("ResidualRisk");
        attribute :>> objectiveDescription = "Estimate what is left after the controls, and judge whether it is acceptable.";
        attribute :>> entryCriteria = "Controls exist.";
        attribute :>> exitCriteria = "Each residual risk is evaluated.";
    }
    #DoneWhen dependency from stepSysResidualRisk to memo_rules_closure_risk::ResidualRiskEvaluatedRule;

    // Recommended order: which step feeds which. It never holds a step back.
    first stepSysRisk then stepSysHarm;
    first stepSysHarm then stepSysRiskEstimate;
    first stepSysRiskEstimate then stepSysRiskControls;
    first stepSysRiskControls then stepSysResidualRisk;
}
