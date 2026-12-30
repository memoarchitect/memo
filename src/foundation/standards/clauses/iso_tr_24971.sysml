// ISO/TR 24971:2020 — guidance on the application of ISO 14971.
//
// Citation-only pack: designation, edition, and clause/annex numbers only.
// No verbatim text or clause headings from the copyrighted standard.
package memo_artifacts_standards_iso_tr_24971 {
    private import ScalarValues::*;
    private import memo_core_relationships::*;
    private import memo_artifacts_standards_traceability::*;
    private import memo_core_elements::*;

    part isoTr24971 : RegulatoryStandard {
        @MemoIdentity { :>> providedId = "STD-ISO-TR-24971"; }
        attribute :>> designation = "ISO/TR 24971:2020";
        attribute :>> edition = "2020";
        attribute :>> issuer = "ISO";
        part isoTr24971AnnexA : StandardClause {
            @MemoIdentity { :>> providedId = "STD-ISO-TR-24971-A"; }
            attribute :>> clauseNumber = "Annex A";
            attribute :>> normativeStrength = "should";
        }
        part isoTr24971AnnexB : StandardClause {
            @MemoIdentity { :>> providedId = "STD-ISO-TR-24971-B"; }
            attribute :>> clauseNumber = "Annex B";
            attribute :>> normativeStrength = "should";
        }
        part isoTr24971AnnexC : StandardClause {
            @MemoIdentity { :>> providedId = "STD-ISO-TR-24971-C"; }
            attribute :>> clauseNumber = "Annex C";
            attribute :>> normativeStrength = "should";
        }
        part isoTr24971AnnexD : StandardClause {
            @MemoIdentity { :>> providedId = "STD-ISO-TR-24971-D"; }
            attribute :>> clauseNumber = "Annex D";
            attribute :>> normativeStrength = "should";
        }
        part isoTr24971AnnexF : StandardClause {
            @MemoIdentity { :>> providedId = "STD-ISO-TR-24971-F"; }
            attribute :>> clauseNumber = "Annex F";
            attribute :>> normativeStrength = "should";
        }
    }
}
