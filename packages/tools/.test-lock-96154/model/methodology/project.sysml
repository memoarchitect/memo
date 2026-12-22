
package lock_test_project {
    private import memo_core_enumerations::*;
    private import memo_methodology_core::*;
    private import memo_methodology_profiles::*;
    private import memo_core_common::*;
    private import lock_test_model::*;

    part projectBinding : ModelMethodBinding {
        @MemoIdentity { :>> providedId = "PMB-TEST"; :>> label = "lock-testBinding"; }
        attribute :>> modelName = "lock-test";
        ref :>> selectedMethodology = mdDefaultDefinition;
        attribute :>> scopeMode = ScopeModeKind::explicit;
    }
}
