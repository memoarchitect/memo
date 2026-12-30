
package demo_project {
    private import lib_a::*;
    part projectBinding : ModelMethodBinding {
        ref :>> selectedMethodology = chosenMethod;
        attribute :>> scopeMode = ScopeModeKind::explicit;
    }
}
