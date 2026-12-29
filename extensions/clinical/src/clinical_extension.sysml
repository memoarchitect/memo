// The clinical extension's public facade: it publicly imports every package
// the extension ships, so importing it brings in the whole extension. It also brings in the anatomy
// extension, which clinical work refers to (a step's `targets`) and does not contain.
package memo_extension_clinical {

    public import memo_extension_clinical_procedures::*;
    public import memo_extension_clinical_instruments::*;
    public import memo_architecture_operational_activities_clinical::*;
    public import memo_architecture_operational_scenarios_clinical::*;
    public import memo_architecture_operational_use_cases_clinical::*;
    public import memo_architecture_operational_workflows_clinical::*;
    public import memo_core_relationships_workspace_membership_clinical::*;
    public import memo_rules_ontology_clinical::*;
    public import memo_viewpoints_catalog_clinical::*;
    public import memo_viewpoints_clinical_workflow_clinical_workflow_viewpoint::*;
    public import memo_viewpoints_rendering_clinical::*;
    // The name the extension is shown by, in the sidebar and wherever Architect lists extensions.
    @memo_core_common::MemoIdentity { :>> label = "Clinical"; }
}
