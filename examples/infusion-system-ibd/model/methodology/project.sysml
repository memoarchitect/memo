// Infusion system IBD — model identity and method binding.
package memo_examples_infusion_system_ibd_project {
    private import memo_examples_infusion_system_ibd::*;
    private import memo_examples_infusion_system_ibd_views::*;
    private import memo_core_elements::*;
    private import memo_core_enumerations::*;
    private import memo_methodology_definitions::*;
    private import memo_methodology_profiles::*;
    part projectBinding : ModelMethodBinding {
        @MemoIdentity { :>> label = "Infusion system IBD"; }
        attribute :>> modelName = "Infusion system IBD";
        ref :>> selectedMethodology = mdDefaultDefinition;
        attribute :>> scopeMode = ScopeModeKind::explicit;
    }
}
