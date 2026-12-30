// IEC 62366-1:2015+AMD1:2020 — application of usability engineering to
// medical devices.
//
// The amendment is carried in the designation: dropping it is a CE/MDR
// regression. `title` is a MEMO-AUTHORED scope phrase, never the standard's
// own normative wording.
package memo_artifacts_standards_iec_62366_1 {
    private import ScalarValues::*;
    private import memo_core_enumerations_documents::*;
    private import memo_core_relationships::*;
    private import memo_artifacts_standards_traceability::*;

    private import memo_core_elements::*;

    part iec62366_1 : RegulatoryStandard {
        @MemoIdentity { :>> providedId = "STD-IEC-62366-1"; }
        attribute :>> designation = "IEC 62366-1:2015+AMD1:2020";
        attribute :>> edition = "2015";
        attribute :>> issuer = "IEC";
        attribute :>> amendments = "AMD1:2020";
        attribute :>> appliesToRegime = (RegulatoryRegimeKind::CE, RegulatoryRegimeKind::MDR, RegulatoryRegimeKind::UKCA, RegulatoryRegimeKind::FDA_510k, RegulatoryRegimeKind::FDA_PMA);
        part iec62366_1Clause4 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-IEC-62366-1-4"; }
            attribute :>> clauseNumber = "4";
            attribute :>> title = "baseline obligations for usability work";
            attribute :>> normativeStrength = "shall";
        }
        part iec62366_1Clause5 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-IEC-62366-1-5"; }
            attribute :>> clauseNumber = "5";
            attribute :>> title = "the usability engineering activities";
            attribute :>> normativeStrength = "shall";
            part iec62366_1Clause5_1 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-IEC-62366-1-5-1"; }
                attribute :>> clauseNumber = "5.1";
                attribute :>> title = "describing the users, the use environment and the intended use";
                attribute :>> normativeStrength = "shall";
            }
            part iec62366_1Clause5_2 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-IEC-62366-1-5-2"; }
                attribute :>> clauseNumber = "5.2";
                attribute :>> title = "interface features that bear on safety";
                attribute :>> normativeStrength = "shall";
            }
            part iec62366_1Clause5_3 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-IEC-62366-1-5-3"; }
                attribute :>> clauseNumber = "5.3";
                attribute :>> title = "hazards that arise from how the device is used";
                attribute :>> normativeStrength = "shall";
            }
            part iec62366_1Clause5_4 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-IEC-62366-1-5-4"; }
                attribute :>> clauseNumber = "5.4";
                attribute :>> title = "scenarios in which use leads to a hazard";
                attribute :>> normativeStrength = "shall";
            }
            part iec62366_1Clause5_5 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-IEC-62366-1-5-5"; }
                attribute :>> clauseNumber = "5.5";
                attribute :>> title = "choosing the scenarios the summative evaluation covers";
                attribute :>> normativeStrength = "shall";
            }
            part iec62366_1Clause5_6 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-IEC-62366-1-5-6"; }
                attribute :>> clauseNumber = "5.6";
                attribute :>> title = "specifying the user interface";
                attribute :>> normativeStrength = "shall";
            }
            part iec62366_1Clause5_7 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-IEC-62366-1-5-7"; }
                attribute :>> clauseNumber = "5.7";
                attribute :>> title = "planning how the user interface is evaluated";
                attribute :>> normativeStrength = "shall";
            }
            part iec62366_1Clause5_8 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-IEC-62366-1-5-8"; }
                attribute :>> clauseNumber = "5.8";
                attribute :>> title = "designing the user interface and evaluating it as it develops";
                attribute :>> normativeStrength = "shall";
            }
            part iec62366_1Clause5_9 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-IEC-62366-1-5-9"; }
                attribute :>> clauseNumber = "5.9";
                attribute :>> title = "the final evaluation that the interface is used safely";
                attribute :>> normativeStrength = "shall";
            }
        }
    }

}
