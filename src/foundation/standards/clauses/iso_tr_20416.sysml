// ISO/TR 20416:2020 — post-market surveillance for manufacturers.
//
// Citation-only pack: designation, edition, and clause numbers only.
// No verbatim text or clause headings from the copyrighted standard.
package memo_artifacts_standards_iso_tr_20416 {
    private import ScalarValues::*;
    private import memo_core_relationships::*;
    private import memo_artifacts_standards_traceability::*;
    private import memo_core_elements::*;

    part isoTr20416 : RegulatoryStandard {
        @MemoIdentity { :>> providedId = "STD-ISO-TR-20416"; }
        attribute :>> designation = "ISO/TR 20416:2020";
        attribute :>> edition = "2020";
        attribute :>> issuer = "ISO";
        part isoTr20416Clause5 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-ISO-TR-20416-5"; }
            attribute :>> clauseNumber = "5";
            attribute :>> normativeStrength = "should";
        }
        part isoTr20416Clause6 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-ISO-TR-20416-6"; }
            attribute :>> clauseNumber = "6";
            attribute :>> normativeStrength = "should";
        }
        part isoTr20416Clause7 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-ISO-TR-20416-7"; }
            attribute :>> clauseNumber = "7";
            attribute :>> normativeStrength = "should";
        }
    }
}
