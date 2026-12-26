// Opt-in Risk Analysis extension facade.
//
// Projects enable this module with a single public import in their binding package:
//     public import memo_extension_risk_analysis::*;
package memo_extension_risk_analysis {
    @memo_core_common::MemoIdentity { :>> label = "Risk Analysis"; }

    public import memo_extension_risk_analysis_extended::*;
}
