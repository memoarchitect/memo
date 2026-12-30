// What the architecture layers have in common on the method map: additions to rows, and steps with what
// completes each. A methodology uses them by importing this package.
package memo_modeling_steps_architecture {
    private import ScalarValues::*;
    private import memo_core_elements::*;
    private import memo_core_enumerations_core::*;
    private import memo_viewpoints_stakeholders_concerns::*;
    private import memo_modeling_steps::*;
    private import memo_modeling_steps_operational::*;
    private import memo_modeling_steps_logical::*;

    // ── On the method map ────────────────────────────────────────────────────

    part layerOperationalDescription : MethodLayerExtension {
        ref :>> extendedLayer = layerOperational;
        attribute :>> elementKinds = ("ArchitectureDescription", "ArchitectureModelKind", "CorrespondenceRule");
    }
    part layerLogicalDecisions : MethodLayerExtension {
        ref :>> extendedLayer = layerLogical;
        attribute :>> elementKinds = ("DesignDecision");
    }
}
