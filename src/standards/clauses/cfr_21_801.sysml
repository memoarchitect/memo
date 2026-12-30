// 21 CFR Part 801 — FDA device labeling.
//
// Only the sections that a MEMO document template cites are represented.
package memo_artifacts_standards_cfr_21_801 {
    private import ScalarValues::*;
    private import memo_core_enumerations_documents::*;
    private import memo_core_relationships::*;
    private import memo_artifacts_standards_traceability::*;

    private import memo_core_elements::*;

    part cfr21Part801 : RegulatoryStandard {
        @MemoIdentity { :>> providedId = "STD-21-CFR-801"; }
        attribute :>> designation = "21 CFR Part 801";
        attribute :>> issuer = "FDA";
        attribute :>> appliesToRegime = (RegulatoryRegimeKind::FDA_510k, RegulatoryRegimeKind::FDA_PMA);
        part cfr801_5 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-21-CFR-801-5"; }
            attribute :>> clauseNumber = "801.5";
            attribute :>> title = "directions that let a layperson use the device safely";
            attribute :>> normativeStrength = "shall";
        }
        part cfr801_15 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-21-CFR-801-15"; }
            attribute :>> clauseNumber = "801.15";
            attribute :>> title = "visible label statements, languages and symbols";
            attribute :>> normativeStrength = "shall";
        }
        part cfr801_18 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-21-CFR-801-18"; }
            attribute :>> clauseNumber = "801.18";
            attribute :>> title = "how dates are written on a label";
            attribute :>> normativeStrength = "shall";
        }
        part cfr801_20 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-21-CFR-801-20"; }
            attribute :>> clauseNumber = "801.20";
            attribute :>> title = "a unique device identifier on the label and the packages";
            attribute :>> normativeStrength = "shall";
        }
        part cfr801_40 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-21-CFR-801-40"; }
            attribute :>> clauseNumber = "801.40";
            attribute :>> title = "plain text and machine-readable forms of the identifier";
            attribute :>> normativeStrength = "shall";
        }
        part cfr801_45 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-21-CFR-801-45"; }
            attribute :>> clauseNumber = "801.45";
            attribute :>> title = "an identifier marked on a reusable device itself";
            attribute :>> normativeStrength = "shall";
        }
        part cfr801_50 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-21-CFR-801-50"; }
            attribute :>> clauseNumber = "801.50";
            attribute :>> title = "how stand-alone software shows its identifier and version";
            attribute :>> normativeStrength = "shall";
        }
        part cfr801_109 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-21-CFR-801-109"; }
            attribute :>> clauseNumber = "801.109";
            attribute :>> title = "labels and information for prescription devices";
            attribute :>> normativeStrength = "shall";
        }
    }
}
