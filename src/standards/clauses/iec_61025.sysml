// IEC 61025:2006 — fault tree analysis (FTA).
//
// Citation-only pack: designation, edition, and clause numbers only.
// No verbatim text or clause headings from the copyrighted standard.
package memo_artifacts_standards_iec_61025 {
    private import ScalarValues::*;
    private import memo_core_relationships::*;
    private import memo_artifacts_standards_traceability::*;
    private import memo_core_elements::*;

    part iec61025 : RegulatoryStandard {
        @MemoIdentity { :>> providedId = "STD-IEC-61025"; }
        attribute :>> designation = "IEC 61025:2006";
        attribute :>> edition = "2006";
        attribute :>> issuer = "IEC";
        part iec61025Clause5 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-IEC-61025-5"; }
            attribute :>> clauseNumber = "5";
            attribute :>> normativeStrength = "shall";
        }
        part iec61025Clause6 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-IEC-61025-6"; }
            attribute :>> clauseNumber = "6";
            attribute :>> normativeStrength = "shall";
        }
        part iec61025Clause7 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-IEC-61025-7"; }
            attribute :>> clauseNumber = "7";
            attribute :>> normativeStrength = "shall";
        }
    }
}
