// Manual Surgical Instrument — model identity and method binding.
//
// The native entrypoint. The imports name what this project contains and the
// binding names the methodology it is governed by. No YAML file participates.
package memo_examples_manual_surgical_instrument_project {
    private import memo::*;
    private import memo_methodology::*;
    private import ScalarValues::*;


    // The project's own content, imported so the catalog is one reachable
    // closure from a single entrypoint.
    private import memo_examples_manual_surgical_instrument_viewpoints_logical_views_manual_surgical_instrument_overview::*;

    part projectBinding : ModelMethodBinding {
        @MemoIdentity { :>> providedId = "PMB-SURGICAL-INSTRUMENT-001"; :>> label = "Manual surgical instrument model method binding"; }
        attribute :>> modelName = "Manual Surgical Instrument";
        ref :>> selectedMethodology = mdDefaultDefinition;
        attribute :>> scopeMode = ScopeModeKind::explicit;
    }
}
