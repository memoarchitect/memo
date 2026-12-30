// IEC/TR 80002-1:2009 — guidance on the application of ISO 14971 to medical device software.
//
// Citation-only pack: designation, edition, and clause numbers only.
// No verbatim text or clause headings from the copyrighted standard.
package memo_artifacts_standards_iec_tr_80002_1 {
    private import ScalarValues::*;
    private import memo_core_relationships::*;
    private import memo_artifacts_standards_traceability::*;
    private import memo_core_elements::*;

    part iecTr80002_1 : RegulatoryStandard {
        @MemoIdentity { :>> providedId = "STD-IEC-TR-80002-1"; }
        attribute :>> designation = "IEC/TR 80002-1:2009";
        attribute :>> edition = "2009";
        attribute :>> issuer = "IEC";
        part iecTr80002_1Clause4 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-IEC-TR-80002-1-4"; }
            attribute :>> clauseNumber = "4";
            attribute :>> normativeStrength = "should";
        }
        part iecTr80002_1Clause5 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-IEC-TR-80002-1-5"; }
            attribute :>> clauseNumber = "5";
            attribute :>> normativeStrength = "should";
        }
        part iecTr80002_1Clause6 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-IEC-TR-80002-1-6"; }
            attribute :>> clauseNumber = "6";
            attribute :>> normativeStrength = "should";
        }
    }
}
