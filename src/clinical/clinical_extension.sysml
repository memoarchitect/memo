// The clinical extension's public facade: it publicly imports every package
// the extension ships, so importing it brings in the whole extension. It also brings in the root of anatomy,
// which clinical work refers to (a step's `targets`), and none of the body systems.
package memo_extension_clinical {

    public import memo_extension_clinical_levels::*;
    public import memo_extension_clinical_procedures::*;
    public import memo_extension_clinical_instruments::*;
    public import memo_extension_anatomy_vocabulary::*;
    public import memo_extension_anatomy_selector::*;
    public import memo_extension_anatomy_presets::*;
    public import memo_core_relationships_workspace_membership_clinical::*;
    public import memo_rules_ontology_clinical::*;
    public import memo_viewpoints_catalog_clinical::*;
    public import memo_viewpoints_clinical_workflow_clinical_workflow_viewpoint::*;
    public import memo_viewpoints_rendering_clinical::*;
    // The name the extension is shown by, in the sidebar and wherever Architect lists extensions.
    @memo_core_elements::MemoIdentity { :>> label = "Clinical"; }
}
