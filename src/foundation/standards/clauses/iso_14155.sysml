// ISO 14155:2026 — clinical investigation of medical devices for human subjects.
//
// Citation-only pack: designation, edition, and clause numbers only.
// No verbatim text or clause headings from the copyrighted standard.
package memo_artifacts_standards_iso_14155 {
    private import ScalarValues::*;
    private import memo_core_relationships::*;
    private import memo_artifacts_standards_traceability::*;
    private import memo_core_elements::*;

    part iso14155 : RegulatoryStandard {
        @MemoIdentity { :>> providedId = "STD-ISO-14155"; }
        attribute :>> designation = "ISO 14155:2026";
        attribute :>> edition = "2026";
        attribute :>> issuer = "ISO";
        part iso14155Clause6 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-ISO-14155-6"; }
            attribute :>> clauseNumber = "6";
            attribute :>> normativeStrength = "shall";
        }
        part iso14155Clause7 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-ISO-14155-7"; }
            attribute :>> clauseNumber = "7";
            attribute :>> normativeStrength = "shall";
        }
        part iso14155Clause9 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-ISO-14155-9"; }
            attribute :>> clauseNumber = "9";
            attribute :>> normativeStrength = "shall";
        }
    }
}
