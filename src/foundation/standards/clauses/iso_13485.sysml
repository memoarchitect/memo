// ISO 13485:2016 — quality management systems for medical devices.
//
// Only the clauses MEMO documents cite are represented: design and development,
// document control, servicing, feedback, and corrective and preventive action.
// The rest of the QMS is a management-system concern that no model element
// traces to, and an unclaimed clause costs nothing to add later.
package memo_artifacts_standards_iso_13485 {
    private import ScalarValues::*;
    private import memo_core_enumerations_documents::*;
    private import memo_core_relationships::*;
    private import memo_artifacts_standards_traceability::*;

    private import memo_core_elements::*;

    part iso13485 : RegulatoryStandard {
        @MemoIdentity { :>> providedId = "STD-ISO-13485"; }
        attribute :>> designation = "ISO 13485:2016";
        attribute :>> edition = "2016";
        attribute :>> issuer = "ISO";
        // The FDA regimes require it through 21 CFR 820.10.
        attribute :>> appliesToRegime = (RegulatoryRegimeKind::CE, RegulatoryRegimeKind::MDR, RegulatoryRegimeKind::UKCA, RegulatoryRegimeKind::FDA_510k, RegulatoryRegimeKind::FDA_PMA);
        part iso13485Clause4 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-ISO-13485-4"; }
            attribute :>> clauseNumber = "4";
            attribute :>> title = "the organisation's quality system";
            attribute :>> normativeStrength = "shall";
            part iso13485Clause4_2 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-ISO-13485-4-2"; }
                attribute :>> clauseNumber = "4.2";
                attribute :>> title = "the documents that define the quality system";
                attribute :>> normativeStrength = "shall";
                part iso13485Clause4_2_3 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-ISO-13485-4-2-3"; }
                    attribute :>> clauseNumber = "4.2.3";
                    attribute :>> title = "the file that describes one type of device";
                    attribute :>> normativeStrength = "shall";
                }
                part iso13485Clause4_2_4 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-ISO-13485-4-2-4"; }
                    attribute :>> clauseNumber = "4.2.4";
                    attribute :>> title = "approving, updating and distributing controlled documents";
                    attribute :>> normativeStrength = "shall";
                }
            }
        }
        part iso13485Clause7 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-ISO-13485-7"; }
            attribute :>> clauseNumber = "7";
            attribute :>> title = "turning requirements into a product";
            attribute :>> normativeStrength = "shall";
            part iso13485Clause7_2_1 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-ISO-13485-7-2-1"; }
                attribute :>> clauseNumber = "7.2.1";
                attribute :>> title = "finding out what the product must meet";
                attribute :>> normativeStrength = "shall";
            }
            part iso13485Clause7_3 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-ISO-13485-7-3"; }
                attribute :>> clauseNumber = "7.3";
                attribute :>> title = "controlled design of the device";
                attribute :>> normativeStrength = "shall";
                part iso13485Clause7_3_2 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-ISO-13485-7-3-2"; }
                    attribute :>> clauseNumber = "7.3.2";
                    attribute :>> title = "planning the stages, reviews and responsibilities of a design";
                    attribute :>> normativeStrength = "shall";
                }
                part iso13485Clause7_3_3 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-ISO-13485-7-3-3"; }
                    attribute :>> clauseNumber = "7.3.3";
                    attribute :>> title = "the requirements a design starts from";
                    attribute :>> normativeStrength = "shall";
                }
                part iso13485Clause7_3_4 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-ISO-13485-7-3-4"; }
                    attribute :>> clauseNumber = "7.3.4";
                    attribute :>> title = "the results a design produces";
                    attribute :>> normativeStrength = "shall";
                }
                part iso13485Clause7_3_5 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-ISO-13485-7-3-5"; }
                    attribute :>> clauseNumber = "7.3.5";
                    attribute :>> title = "reviewing the design at planned stages";
                    attribute :>> normativeStrength = "shall";
                }
                part iso13485Clause7_3_6 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-ISO-13485-7-3-6"; }
                    attribute :>> clauseNumber = "7.3.6";
                    attribute :>> title = "showing that design results meet their requirements";
                    attribute :>> normativeStrength = "shall";
                }
                part iso13485Clause7_3_7 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-ISO-13485-7-3-7"; }
                    attribute :>> clauseNumber = "7.3.7";
                    attribute :>> title = "showing that the device meets user needs and its intended use";
                    attribute :>> normativeStrength = "shall";
                }
                part iso13485Clause7_3_8 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-ISO-13485-7-3-8"; }
                    attribute :>> clauseNumber = "7.3.8";
                    attribute :>> title = "handing the design over to production";
                    attribute :>> normativeStrength = "shall";
                }
                part iso13485Clause7_3_9 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-ISO-13485-7-3-9"; }
                    attribute :>> clauseNumber = "7.3.9";
                    attribute :>> title = "managing changes to the design";
                    attribute :>> normativeStrength = "shall";
                }
                part iso13485Clause7_3_10 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-ISO-13485-7-3-10"; }
                    attribute :>> clauseNumber = "7.3.10";
                    attribute :>> title = "the file kept for each device type's design";
                    attribute :>> normativeStrength = "shall";
                }
            }
            part iso13485Clause7_5_4 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-ISO-13485-7-5-4"; }
                attribute :>> clauseNumber = "7.5.4";
                attribute :>> title = "servicing the device";
                attribute :>> normativeStrength = "shall";
            }
            part iso13485Clause7_5_6 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-ISO-13485-7-5-6"; }
                attribute :>> clauseNumber = "7.5.6";
                attribute :>> title = "showing that a production or service process gives the planned result";
                attribute :>> normativeStrength = "shall";
            }
        }
        part iso13485Clause8_2_1 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-ISO-13485-8-2-1"; }
            attribute :>> clauseNumber = "8.2.1";
            attribute :>> title = "information from production and use as feedback";
            attribute :>> normativeStrength = "shall";
        }
        part iso13485Clause8_2_2 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-ISO-13485-8-2-2"; }
            attribute :>> clauseNumber = "8.2.2";
            attribute :>> title = "handling complaints";
            attribute :>> normativeStrength = "shall";
        }
        part iso13485Clause8_3 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-ISO-13485-8-3"; }
            attribute :>> clauseNumber = "8.3";
            attribute :>> title = "dealing with product that does not meet its requirements";
            attribute :>> normativeStrength = "shall";
        }
        part iso13485Clause8_4 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-ISO-13485-8-4"; }
            attribute :>> clauseNumber = "8.4";
            attribute :>> title = "analysing data on the quality system and the product";
            attribute :>> normativeStrength = "shall";
        }
        part iso13485Clause8_5_2 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-ISO-13485-8-5-2"; }
            attribute :>> clauseNumber = "8.5.2";
            attribute :>> title = "removing the cause of a problem that occurred";
            attribute :>> normativeStrength = "shall";
        }
        part iso13485Clause8_5_3 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-ISO-13485-8-5-3"; }
            attribute :>> clauseNumber = "8.5.3";
            attribute :>> title = "removing the cause of a problem that could occur";
            attribute :>> normativeStrength = "shall";
        }
    }

}
