// Gastric Bypass Variants — model identity and method binding.
package memo_examples_gastric_bypass_variants_project {
    private import memo::*;
    private import memo_methodology::*;
    private import ScalarValues::*;

    private import memo_examples_gastric_bypass_variants::*;
    private import memo_examples_gastric_bypass_variants_viewpoints_operational_views::*;
    private import memo_examples_gastric_bypass_variants_viewpoints_functional_views::*;

    // The clinical extension brings the anatomy vocabulary with it. The anatomy itself, every class FMA
    // names, is imported beside it: MEMO Tools loads the classes this model reaches.
    public import memo_extension_clinical::*;
    public import memo_extension_anatomy_fma::*;

    part projectBinding : ModelMethodBinding {
        @MemoIdentity { :>> providedId = "PMB-GASTRIC-BYPASS-001"; :>> label = "Gastric bypass variants model method binding"; }
        attribute :>> modelName = "Gastric Bypass Variants";
        ref :>> selectedMethodology = mdDefaultDefinition;
        attribute :>> scopeMode = ScopeModeKind::explicit;
    }
}
