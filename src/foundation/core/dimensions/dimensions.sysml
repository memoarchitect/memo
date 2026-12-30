// Lifecycle and cross-cutting classification dimensions.
//
// Axis ownership (horizontal architecture layer vs. vertical assurance
// discipline) is NOT a tag here — it is encoded by package membership: every
// element is defined in exactly one axis package (memo_architecture_* xor
// memo_assurance_*), enforced by CR-ONT-045. The remaining dimensions below
// (realization stage, cross-cutting concern, element status) are genuinely
// orthogonal to the axis and to each other, and stay as metadata.
package memo_core_dimensions {
    private import ScalarValues::*;

    // Editorial status of the model element itself (distinct from the lifecycle
    // of the thing the element describes). This is the ONE status vocabulary in
    // MEMO: every element carries `status : ElementStatusKind`, whatever its
    // metaclass.
    //
    // The V&V states (implemented, verified, validated) are deliberately NOT
    // here: they are facts about links, not editorial states. An element is
    // implemented when a Realizes link exists, verified when VerifiedBy does,
    // validated when Validates does. Duplicating them as an attribute lets the
    // attribute disagree with the graph.
    enum def ElementStatusKind {
        enum proposed;
        enum draft;
        enum inReview;
        enum approved;
        enum released;
        enum deprecated;
        enum retired;
    }
}
