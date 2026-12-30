// 21 CFR Part 820 — FDA Quality Management System Regulation (QMSR), design and development.
//
// Part 820 applies ISO 13485:2016 by reference. Paragraph 820.10(c) applies its
// clause 7.3 to the design of class II and III devices, and of the class I
// devices it lists, so the provisions a design document traces to are the
// clauses of the ISO 13485 pack. Only what Part 820 itself says about design,
// and the complaint, servicing and labeling provisions that MEMO documents
// cite, is represented here.
//
// A document claims both this pack and the ISO 13485 one. That is two claims
// about one artifact, which is what ConformsTo is for.
package memo_artifacts_standards_cfr_21_820 {
    private import ScalarValues::*;
    private import memo_core_enumerations_documents::*;
    private import memo_core_relationships::*;
    private import memo_artifacts_standards_traceability::*;

    private import memo_core_elements::*;

    part cfr21Part820 : RegulatoryStandard {
        @MemoIdentity { :>> providedId = "STD-21-CFR-820"; }
        attribute :>> designation = "21 CFR Part 820";
        attribute :>> issuer = "FDA";
        attribute :>> appliesToRegime = (RegulatoryRegimeKind::FDA_510k, RegulatoryRegimeKind::FDA_PMA);
        part cfr820_10 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-21-CFR-820-10"; }
            attribute :>> clauseNumber = "820.10";
            attribute :>> title = "requirements for a quality management system";
            attribute :>> normativeStrength = "shall";
            part cfr820_10c : StandardClause {
                @MemoIdentity { :>> providedId = "STD-21-CFR-820-10-C"; }
                attribute :>> clauseNumber = "820.10(c)";
                attribute :>> title = "design and development";
                attribute :>> normativeStrength = "shall";
            }
        }
        part cfr820_35a : StandardClause {
            @MemoIdentity { :>> providedId = "STD-21-CFR-820-35-A"; }
            attribute :>> clauseNumber = "820.35(a)";
            attribute :>> title = "records of complaints";
            attribute :>> normativeStrength = "shall";
        }
        part cfr820_35b : StandardClause {
            @MemoIdentity { :>> providedId = "STD-21-CFR-820-35-B"; }
            attribute :>> clauseNumber = "820.35(b)";
            attribute :>> title = "records of servicing";
            attribute :>> normativeStrength = "shall";
        }
        part cfr820_45 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-21-CFR-820-45"; }
            attribute :>> clauseNumber = "820.45";
            attribute :>> title = "control of labeling and packaging";
            attribute :>> normativeStrength = "shall";
        }
    }
}
