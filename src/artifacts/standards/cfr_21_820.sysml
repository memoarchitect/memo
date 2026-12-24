// 21 CFR Part 820 — FDA Quality Management System Regulation (QMSR), design and development.
//
// Part 820 applies ISO 13485:2016 by reference. Paragraph 820.10(c) applies its
// clause 7.3 to the design of class II and III devices, and of the class I
// devices it lists, so the provisions a design document traces to are the
// clauses of the ISO 13485 pack. Only what Part 820 itself says about design is
// represented here. Production, purchasing and records are QMS scope that no
// model element claims.
//
// A document claims both this pack and the ISO 13485 one. That is two claims
// about one artifact, which is what ConformsTo is for.
package memo_artifacts_standards_cfr_21_820 {
    private import ScalarValues::*;
    private import memo_core_enumerations::*;
    private import memo_core_relationships::*;
    private import memo_artifacts_standards_traceability::*;

    private import memo_core_common::*;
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
    }
}
