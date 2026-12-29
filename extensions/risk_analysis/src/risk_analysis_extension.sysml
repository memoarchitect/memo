// Opt-in Risk Analysis extension facade.
//
// Projects enable this module with a single public import in their binding package:
//     public import memo_extension_risk_analysis::*;
package memo_extension_risk_analysis {

    public import memo_assurance_safety_risk_extended::*;
    @memo_core_common::MemoIdentity { :>> label = "Risk Analysis"; }
}
