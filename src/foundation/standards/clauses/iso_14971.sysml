// ISO 14971:2019 — application of risk management to medical devices.
//
// The risk-management process every other pack feeds. `title` is a
// MEMO-AUTHORED scope phrase, never the standard's own normative wording.
package memo_artifacts_standards_iso_14971 {
    private import ScalarValues::*;
    private import memo_core_enumerations_documents::*;
    private import memo_core_relationships::*;
    private import memo_artifacts_standards_traceability::*;

    private import memo_core_elements::*;

    part iso14971 : RegulatoryStandard {
        @MemoIdentity { :>> providedId = "STD-ISO-14971"; }
        attribute :>> designation = "ISO 14971:2019";
        attribute :>> edition = "2019";
        attribute :>> issuer = "ISO";
        attribute :>> appliesToRegime = (RegulatoryRegimeKind::CE, RegulatoryRegimeKind::MDR, RegulatoryRegimeKind::UKCA, RegulatoryRegimeKind::FDA_510k, RegulatoryRegimeKind::FDA_PMA);
        part iso14971Clause4 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-ISO-14971-4"; }
            attribute :>> clauseNumber = "4";
            attribute :>> title = "the organisation's framework for managing risk";
            attribute :>> normativeStrength = "shall";
            part iso14971Clause4_1 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-ISO-14971-4-1"; }
                attribute :>> clauseNumber = "4.1";
                attribute :>> title = "a risk process kept up across the whole lifecycle";
                attribute :>> normativeStrength = "shall";
            }
            part iso14971Clause4_2 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-ISO-14971-4-2"; }
                attribute :>> clauseNumber = "4.2";
                attribute :>> title = "top-management commitment, resources and the policy for acceptable risk";
                attribute :>> normativeStrength = "shall";
            }
            part iso14971Clause4_3 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-ISO-14971-4-3"; }
                attribute :>> clauseNumber = "4.3";
                attribute :>> title = "qualification of the people doing risk work";
                attribute :>> normativeStrength = "shall";
            }
            part iso14971Clause4_4 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-ISO-14971-4-4"; }
                attribute :>> clauseNumber = "4.4";
                attribute :>> title = "planning the risk activities for this device";
                attribute :>> normativeStrength = "shall";
            }
            part iso14971Clause4_5 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-ISO-14971-4-5"; }
                attribute :>> clauseNumber = "4.5";
                attribute :>> title = "the records that hold the device's risk work";
                attribute :>> normativeStrength = "shall";
            }
        }
        part iso14971Clause5 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-ISO-14971-5"; }
            attribute :>> clauseNumber = "5";
            attribute :>> title = "analysing what can go wrong";
            attribute :>> normativeStrength = "shall";
            part iso14971Clause5_1 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-ISO-14971-5-1"; }
                attribute :>> clauseNumber = "5.1";
                attribute :>> title = "carrying out and recording the analysis";
                attribute :>> normativeStrength = "shall";
            }
            part iso14971Clause5_2 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-ISO-14971-5-2"; }
                attribute :>> clauseNumber = "5.2";
                attribute :>> title = "the device's purpose, and its reasonably foreseeable misuse";
                attribute :>> normativeStrength = "shall";
            }
            part iso14971Clause5_3 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-ISO-14971-5-3"; }
                attribute :>> clauseNumber = "5.3";
                attribute :>> title = "device characteristics that bear on safety";
                attribute :>> normativeStrength = "shall";
            }
            part iso14971Clause5_4 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-ISO-14971-5-4"; }
                attribute :>> clauseNumber = "5.4";
                attribute :>> title = "finding hazards and the situations that expose people to them";
                attribute :>> normativeStrength = "shall";
            }
            part iso14971Clause5_5 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-ISO-14971-5-5"; }
                attribute :>> clauseNumber = "5.5";
                attribute :>> title = "severity and probability for each hazardous situation";
                attribute :>> normativeStrength = "shall";
            }
        }
        part iso14971Clause6 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-ISO-14971-6"; }
            attribute :>> clauseNumber = "6";
            attribute :>> title = "judging each risk against the acceptability criteria";
            attribute :>> normativeStrength = "shall";
        }
        part iso14971Clause7 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-ISO-14971-7"; }
            attribute :>> clauseNumber = "7";
            attribute :>> title = "reducing risks that are not acceptable";
            attribute :>> normativeStrength = "shall";
            part iso14971Clause7_1 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-ISO-14971-7-1"; }
                attribute :>> clauseNumber = "7.1";
                attribute :>> title = "choosing how each risk is controlled";
                attribute :>> normativeStrength = "shall";
            }
            part iso14971Clause7_2 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-ISO-14971-7-2"; }
                attribute :>> clauseNumber = "7.2";
                attribute :>> title = "putting controls in place and checking that they work";
                attribute :>> normativeStrength = "shall";
            }
            part iso14971Clause7_3 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-ISO-14971-7-3"; }
                attribute :>> clauseNumber = "7.3";
                attribute :>> title = "judging the risk left after the controls";
                attribute :>> normativeStrength = "shall";
            }
            part iso14971Clause7_4 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-ISO-14971-7-4"; }
                attribute :>> clauseNumber = "7.4";
                attribute :>> title = "weighing benefit where remaining risk is not acceptable";
                attribute :>> normativeStrength = "shall";
            }
            part iso14971Clause7_5 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-ISO-14971-7-5"; }
                attribute :>> clauseNumber = "7.5";
                attribute :>> title = "new risks introduced by the controls themselves";
                attribute :>> normativeStrength = "shall";
            }
            part iso14971Clause7_6 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-ISO-14971-7-6"; }
                attribute :>> clauseNumber = "7.6";
                attribute :>> title = "checking that every hazardous situation is addressed";
                attribute :>> normativeStrength = "shall";
            }
        }
        part iso14971Clause8 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-ISO-14971-8"; }
            attribute :>> clauseNumber = "8";
            attribute :>> title = "judging the device's combined remaining risk";
            attribute :>> normativeStrength = "shall";
        }
        part iso14971Clause9 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-ISO-14971-9"; }
            attribute :>> clauseNumber = "9";
            attribute :>> title = "the review before release that the plan was carried out";
            attribute :>> normativeStrength = "shall";
        }
        part iso14971Clause10 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-ISO-14971-10"; }
            attribute :>> clauseNumber = "10";
            attribute :>> title = "risk work once the device is made and in use";
            attribute :>> normativeStrength = "shall";
            part iso14971Clause10_1 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-ISO-14971-10-1"; }
                attribute :>> clauseNumber = "10.1";
                attribute :>> title = "a system for gathering information from manufacture and the field";
                attribute :>> normativeStrength = "shall";
            }
            part iso14971Clause10_2 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-ISO-14971-10-2"; }
                attribute :>> clauseNumber = "10.2";
                attribute :>> title = "gathering information from manufacture and use";
                attribute :>> normativeStrength = "shall";
            }
            part iso14971Clause10_3 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-ISO-14971-10-3"; }
                attribute :>> clauseNumber = "10.3";
                attribute :>> title = "reviewing that information for relevance to safety";
                attribute :>> normativeStrength = "shall";
            }
            part iso14971Clause10_4 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-ISO-14971-10-4"; }
                attribute :>> clauseNumber = "10.4";
                attribute :>> title = "acting on what the review finds";
                attribute :>> normativeStrength = "shall";
            }
        }
    }

}
