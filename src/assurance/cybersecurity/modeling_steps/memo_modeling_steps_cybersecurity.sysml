// The modeling steps of the cybersecurity discipline: its rows on the method map, the work done there, and the steps with what
// completes each. A methodology uses them by importing this package.
package memo_modeling_steps_cybersecurity {
    private import ScalarValues::*;
    private import memo_core_elements::*;
    private import memo_core_enumerations_core::*;
    private import memo_viewpoints_stakeholders_concerns::*;
    private import memo_modeling_steps::*;
    private import memo_viewpoints_catalog_cybersecurity::*;
    private import memo_viewpoints_cybersecurity_cybersecurity_viewpoint::*;

    // ── On the method map ────────────────────────────────────────────────────

    part disciplineCybersecurity : MethodLayer {
        attribute :>> elementKinds = ("SecurityAssessmentScope", "CybersecurityAsset", "StoredInformation", "AttackSurface", "AttackSurfaceExclusion", "Threat", "Vulnerability", "CyberHazard", "CyberRisk", "CyberMitigation", "SecurityRequirement", "TrustBoundary", "ThreatActor", "AttackTechnique", "SecurityProperty", "CybersecurityAssumption", "AttackPath", "SecurityAssessmentCase", "SecurityFinding", "SecurityAssessmentReport", "PostmarketProcess", "CyberRiskAssessment", "VulnerabilityAssessment");
        @MemoIdentity { :>> providedId = "ROW-ASR-3"; :>> label = "Cybersecurity"; }
        doc /* What can be attacked, and how it is mitigated. */
        attribute :>> axis = MethodAxisKind::assurance;
        attribute :>> stages = (WorkflowStageKind::security);
        ref :>> layerViewpoints = (vpCybersecurity, cybersecurityViewpoint);
        attribute :>> linkDescription = "trust boundaries in Logical · SOUP and SBOM in Implementation · exposed assets in Realization";
    }

    // ── Steps ────────────────────────────────────────────────────────────────

    action stepSysAssets : ModelingStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-26"; :>> label = "Identify what can be attacked"; }
        attribute :>> stage = WorkflowStageKind::security;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = securityEngineer;
        ref :>> guideViewpoint = vpCybersecurity;
        attribute :>> outputKinds = ("CybersecurityAsset");
        attribute :>> objectiveDescription = "Name the assets worth protecting: data, functions and the interfaces that expose them.";
        attribute :>> entryCriteria = "Nothing: start here.";
        attribute :>> exitCriteria = "Each asset is named.";
    }

    action stepSysSecurity : ModelingStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-27"; :>> label = "Identify the threats"; }
        attribute :>> stage = WorkflowStageKind::security;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = securityEngineer;
        ref :>> guideViewpoint = vpCybersecurity;
        attribute :>> outputKinds = ("Threat");
        attribute :>> objectiveDescription = "For each asset, the threats to it.";
        attribute :>> entryCriteria = "Assets help.";
        attribute :>> exitCriteria = "Each asset has its threats.";
    }
    #DoneWhen dependency from stepSysSecurity to memo_rules_closure_cybersecurity::AssetThreatLinkRule, memo_rules_closure_cybersecurity::VulnerabilityAssessedRule, memo_rules_closure_cybersecurity::VulnerabilityDecisionReasonRule;

    action stepSysThreatMitigation : ModelingStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-28"; :>> label = "Mitigate the threats"; }
        attribute :>> stage = WorkflowStageKind::security;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = securityEngineer;
        ref :>> guideViewpoint = vpCybersecurity;
        attribute :>> outputKinds = ("CyberMitigation");
        attribute :>> objectiveDescription = "State how each threat is mitigated, and where in the design the mitigation lives.";
        attribute :>> entryCriteria = "Threats exist.";
        attribute :>> exitCriteria = "Each threat is mitigated.";
    }
    #LinkedWhen dependency from stepSysThreatMitigation to memo_rules_closure_cybersecurity::ThreatMitigationRule;

    // Recommended order: which step feeds which. It never holds a step back.
    first stepSysAssets then stepSysSecurity;
    first stepSysSecurity then stepSysThreatMitigation;
}
