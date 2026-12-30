// IEC 62304:2006+AMD1:2015 — medical device software lifecycle processes.
//
// Clause instances, not type machinery. Everything here is data: adding a
// standard is one file like this one and zero TypeScript changes.
//
// Depth is representative, not exhaustive — the level at which the standard
// makes a distinct normative requirement a MEMO document actually claims.
// A clause nobody claims yet costs nothing to add later.
//
// Each `title` is a MEMO-AUTHORED scope phrase, never the standard's own
// normative wording, which is copyrighted. It is a display label: queries
// traverse ConformsTo to the clause instance, they never match on its text.
package memo_artifacts_standards_iec_62304 {
    private import ScalarValues::*;
    private import memo_core_enumerations_documents::*;
    private import memo_core_relationships::*;
    private import memo_artifacts_standards_traceability::*;

    private import memo_core_elements::*;

    part iec62304 : RegulatoryStandard {
        @MemoIdentity { :>> providedId = "STD-IEC-62304"; }
        attribute :>> designation = "IEC 62304:2006+AMD1:2015";
        attribute :>> edition = "2006";
        attribute :>> issuer = "IEC";
        attribute :>> amendments = "AMD1:2015";
        attribute :>> appliesToRegime = (RegulatoryRegimeKind::CE, RegulatoryRegimeKind::MDR, RegulatoryRegimeKind::UKCA, RegulatoryRegimeKind::FDA_510k, RegulatoryRegimeKind::FDA_PMA);
        part iec62304Clause4 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-IEC-62304-4"; }
            attribute :>> clauseNumber = "4";
            attribute :>> title = "prerequisites before software lifecycle work";
            attribute :>> normativeStrength = "shall";
            part iec62304Clause4_1 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-IEC-62304-4-1"; }
                attribute :>> clauseNumber = "4.1";
                attribute :>> title = "the quality system the software work runs under";
                attribute :>> normativeStrength = "shall";
            }
            part iec62304Clause4_2 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-IEC-62304-4-2"; }
                attribute :>> clauseNumber = "4.2";
                attribute :>> title = "applying the device's risk management to software";
                attribute :>> normativeStrength = "shall";
            }
            part iec62304Clause4_3 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-IEC-62304-4-3"; }
                attribute :>> clauseNumber = "4.3";
                attribute :>> title = "assigning the software a safety class (A, B or C)";
                attribute :>> normativeStrength = "shall";
            }
            part iec62304Clause4_4 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-IEC-62304-4-4"; }
                attribute :>> clauseNumber = "4.4";
                attribute :>> title = "software developed before the standard was applied";
                attribute :>> normativeStrength = "shall";
            }
        }
        part iec62304Clause5 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-IEC-62304-5"; }
            attribute :>> clauseNumber = "5";
            attribute :>> title = "building the software";
            attribute :>> normativeStrength = "shall";
            part iec62304Clause5_1 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-IEC-62304-5-1"; }
                attribute :>> clauseNumber = "5.1";
                attribute :>> title = "planning the software work";
                attribute :>> normativeStrength = "shall";
                part iec62304Clause5_1_1 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-1-1"; }
                    attribute :>> clauseNumber = "5.1.1";
                    attribute :>> title = "a plan for the software work";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause5_1_2 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-1-2"; }
                    attribute :>> clauseNumber = "5.1.2";
                    attribute :>> title = "revising the plan as the work progresses";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause5_1_3 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-1-3"; }
                    attribute :>> clauseNumber = "5.1.3";
                    attribute :>> title = "linking the plan to system design work";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause5_1_4 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-1-4"; }
                    attribute :>> clauseNumber = "5.1.4";
                    attribute :>> title = "choosing the standards, methods and tools";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause5_1_5 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-1-5"; }
                    attribute :>> clauseNumber = "5.1.5";
                    attribute :>> title = "planning how software is combined and tested together";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause5_1_6 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-1-6"; }
                    attribute :>> clauseNumber = "5.1.6";
                    attribute :>> title = "planning how the software is verified";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause5_1_7 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-1-7"; }
                    attribute :>> clauseNumber = "5.1.7";
                    attribute :>> title = "planning the software risk work";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause5_1_8 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-1-8"; }
                    attribute :>> clauseNumber = "5.1.8";
                    attribute :>> title = "planning the software documents";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause5_1_9 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-1-9"; }
                    attribute :>> clauseNumber = "5.1.9";
                    attribute :>> title = "planning configuration management of the software";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause5_1_10 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-1-10"; }
                    attribute :>> clauseNumber = "5.1.10";
                    attribute :>> title = "items that support development and need control";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause5_1_11 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-1-11"; }
                    attribute :>> clauseNumber = "5.1.11";
                    attribute :>> title = "baselining items before they are verified";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause5_1_12 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-1-12"; }
                    attribute :>> clauseNumber = "5.1.12";
                    attribute :>> title = "preventing common kinds of software defect";
                    attribute :>> normativeStrength = "shall";
                }
            }
            part iec62304Clause5_2 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-IEC-62304-5-2"; }
                attribute :>> clauseNumber = "5.2";
                attribute :>> title = "working out what the software must do";
                attribute :>> normativeStrength = "shall";
                part iec62304Clause5_2_1 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-2-1"; }
                    attribute :>> clauseNumber = "5.2.1";
                    attribute :>> title = "software requirements traced from system requirements";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause5_2_2 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-2-2"; }
                    attribute :>> clauseNumber = "5.2.2";
                    attribute :>> title = "what software requirements cover";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause5_2_3 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-2-3"; }
                    attribute :>> clauseNumber = "5.2.3";
                    attribute :>> title = "risk controls expressed as software requirements";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause5_2_4 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-2-4"; }
                    attribute :>> clauseNumber = "5.2.4";
                    attribute :>> title = "rechecking the risk analysis against the requirements";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause5_2_5 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-2-5"; }
                    attribute :>> clauseNumber = "5.2.5";
                    attribute :>> title = "keeping requirements consistent after the analysis";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause5_2_6 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-2-6"; }
                    attribute :>> clauseNumber = "5.2.6";
                    attribute :>> title = "checking the software requirements";
                    attribute :>> normativeStrength = "shall";
                }
            }
            part iec62304Clause5_3 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-IEC-62304-5-3"; }
                attribute :>> clauseNumber = "5.3";
                attribute :>> title = "structuring the software into items";
                attribute :>> normativeStrength = "shall";
                part iec62304Clause5_3_1 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-3-1"; }
                    attribute :>> clauseNumber = "5.3.1";
                    attribute :>> title = "an architecture derived from the requirements";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause5_3_2 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-3-2"; }
                    attribute :>> clauseNumber = "5.3.2";
                    attribute :>> title = "interfaces between software items and with other components";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause5_3_3 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-3-3"; }
                    attribute :>> clauseNumber = "5.3.3";
                    attribute :>> title = "what each SOUP item must do, and how well";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause5_3_4 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-3-4"; }
                    attribute :>> clauseNumber = "5.3.4";
                    attribute :>> title = "the platform each SOUP item needs";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause5_3_5 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-3-5"; }
                    attribute :>> clauseNumber = "5.3.5";
                    attribute :>> title = "separating items for risk control";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause5_3_6 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-3-6"; }
                    attribute :>> clauseNumber = "5.3.6";
                    attribute :>> title = "checking the architecture";
                    attribute :>> normativeStrength = "shall";
                }
            }
            part iec62304Clause5_4 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-IEC-62304-5-4"; }
                attribute :>> clauseNumber = "5.4";
                attribute :>> title = "designing the software in detail";
                attribute :>> normativeStrength = "shall";
                part iec62304Clause5_4_1 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-4-1"; }
                    attribute :>> clauseNumber = "5.4.1";
                    attribute :>> title = "breaking software items down into units";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause5_4_2 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-4-2"; }
                    attribute :>> clauseNumber = "5.4.2";
                    attribute :>> title = "the design of each unit";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause5_4_3 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-4-3"; }
                    attribute :>> clauseNumber = "5.4.3";
                    attribute :>> title = "interface design in detail";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause5_4_4 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-4-4"; }
                    attribute :>> clauseNumber = "5.4.4";
                    attribute :>> title = "checking the detailed design";
                    attribute :>> normativeStrength = "shall";
                }
            }
            part iec62304Clause5_5 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-IEC-62304-5-5"; }
                attribute :>> clauseNumber = "5.5";
                attribute :>> title = "coding and checking units";
                attribute :>> normativeStrength = "shall";
                part iec62304Clause5_5_1 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-5-1"; }
                    attribute :>> clauseNumber = "5.5.1";
                    attribute :>> title = "coding each unit";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause5_5_2 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-5-2"; }
                    attribute :>> clauseNumber = "5.5.2";
                    attribute :>> title = "how units are checked";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause5_5_3 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-5-3"; }
                    attribute :>> clauseNumber = "5.5.3";
                    attribute :>> title = "criteria a unit must pass";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause5_5_4 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-5-4"; }
                    attribute :>> clauseNumber = "5.5.4";
                    attribute :>> title = "further criteria for units";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause5_5_5 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-5-5"; }
                    attribute :>> clauseNumber = "5.5.5";
                    attribute :>> title = "checking each unit";
                    attribute :>> normativeStrength = "shall";
                }
            }
            part iec62304Clause5_6 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-IEC-62304-5-6"; }
                attribute :>> clauseNumber = "5.6";
                attribute :>> title = "combining units and testing them together";
                attribute :>> normativeStrength = "shall";
                part iec62304Clause5_6_1 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-6-1"; }
                    attribute :>> clauseNumber = "5.6.1";
                    attribute :>> title = "combining units as planned";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause5_6_2 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-6-2"; }
                    attribute :>> clauseNumber = "5.6.2";
                    attribute :>> title = "checking that the combination was done as planned";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause5_6_3 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-6-3"; }
                    attribute :>> clauseNumber = "5.6.3";
                    attribute :>> title = "testing the combined software";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause5_6_4 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-6-4"; }
                    attribute :>> clauseNumber = "5.6.4";
                    attribute :>> title = "what integration tests cover";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause5_6_5 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-6-5"; }
                    attribute :>> clauseNumber = "5.6.5";
                    attribute :>> title = "assessing the integration test procedures";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause5_6_6 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-6-6"; }
                    attribute :>> clauseNumber = "5.6.6";
                    attribute :>> title = "re-running tests after changes during integration";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause5_6_7 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-6-7"; }
                    attribute :>> clauseNumber = "5.6.7";
                    attribute :>> title = "what an integration test record holds";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause5_6_8 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-6-8"; }
                    attribute :>> clauseNumber = "5.6.8";
                    attribute :>> title = "handling problems found during integration";
                    attribute :>> normativeStrength = "shall";
                }
            }
            part iec62304Clause5_7 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-IEC-62304-5-7"; }
                attribute :>> clauseNumber = "5.7";
                attribute :>> title = "testing the whole software system";
                attribute :>> normativeStrength = "shall";
                part iec62304Clause5_7_1 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-7-1"; }
                    attribute :>> clauseNumber = "5.7.1";
                    attribute :>> title = "tests that cover each software requirement";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause5_7_2 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-7-2"; }
                    attribute :>> clauseNumber = "5.7.2";
                    attribute :>> title = "handling problems found during system testing";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause5_7_3 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-7-3"; }
                    attribute :>> clauseNumber = "5.7.3";
                    attribute :>> title = "testing again after a change";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause5_7_4 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-7-4"; }
                    attribute :>> clauseNumber = "5.7.4";
                    attribute :>> title = "assessing the system test results";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause5_7_5 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-7-5"; }
                    attribute :>> clauseNumber = "5.7.5";
                    attribute :>> title = "what system test records hold";
                    attribute :>> normativeStrength = "shall";
                }
            }
            part iec62304Clause5_8 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-IEC-62304-5-8"; }
                attribute :>> clauseNumber = "5.8";
                attribute :>> title = "releasing the software";
                attribute :>> normativeStrength = "shall";
                part iec62304Clause5_8_1 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-8-1"; }
                    attribute :>> clauseNumber = "5.8.1";
                    attribute :>> title = "confirming that verification is finished";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause5_8_2 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-8-2"; }
                    attribute :>> clauseNumber = "5.8.2";
                    attribute :>> title = "recording the known anomalies left at release";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause5_8_3 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-8-3"; }
                    attribute :>> clauseNumber = "5.8.3";
                    attribute :>> title = "judging the known anomalies left at release";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause5_8_4 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-8-4"; }
                    attribute :>> clauseNumber = "5.8.4";
                    attribute :>> title = "recording which version is released";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause5_8_5 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-8-5"; }
                    attribute :>> clauseNumber = "5.8.5";
                    attribute :>> title = "recording how the release was built";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause5_8_6 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-8-6"; }
                    attribute :>> clauseNumber = "5.8.6";
                    attribute :>> title = "confirming that all planned work is done";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause5_8_7 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-8-7"; }
                    attribute :>> clauseNumber = "5.8.7";
                    attribute :>> title = "keeping released software for later retrieval";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause5_8_8 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-5-8-8"; }
                    attribute :>> clauseNumber = "5.8.8";
                    attribute :>> title = "delivering the release intact";
                    attribute :>> normativeStrength = "shall";
                }
            }
        }
        part iec62304Clause6 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-IEC-62304-6"; }
            attribute :>> clauseNumber = "6";
            attribute :>> title = "maintaining released software";
            attribute :>> normativeStrength = "shall";
            part iec62304Clause6_1 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-IEC-62304-6-1"; }
                attribute :>> clauseNumber = "6.1";
                attribute :>> title = "a plan for maintenance";
                attribute :>> normativeStrength = "shall";
            }
            part iec62304Clause6_2 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-IEC-62304-6-2"; }
                attribute :>> clauseNumber = "6.2";
                attribute :>> title = "analysing problems and requests for change";
                attribute :>> normativeStrength = "shall";
                part iec62304Clause6_2_1 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-6-2-1"; }
                    attribute :>> clauseNumber = "6.2.1";
                    attribute :>> title = "feedback from the field";
                    attribute :>> normativeStrength = "shall";
                    part iec62304Clause6_2_1_1 : StandardClause {
                        @MemoIdentity { :>> providedId = "STD-IEC-62304-6-2-1-1"; }
                        attribute :>> clauseNumber = "6.2.1.1";
                        attribute :>> title = "watching for feedback";
                        attribute :>> normativeStrength = "shall";
                    }
                    part iec62304Clause6_2_1_2 : StandardClause {
                        @MemoIdentity { :>> providedId = "STD-IEC-62304-6-2-1-2"; }
                        attribute :>> clauseNumber = "6.2.1.2";
                        attribute :>> title = "recording and assessing feedback";
                        attribute :>> normativeStrength = "shall";
                    }
                    part iec62304Clause6_2_1_3 : StandardClause {
                        @MemoIdentity { :>> providedId = "STD-IEC-62304-6-2-1-3"; }
                        attribute :>> clauseNumber = "6.2.1.3";
                        attribute :>> title = "assessing problem reports for their effect on safety";
                        attribute :>> normativeStrength = "shall";
                    }
                }
                part iec62304Clause6_2_2 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-6-2-2"; }
                    attribute :>> clauseNumber = "6.2.2";
                    attribute :>> title = "handling problems found during maintenance";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause6_2_3 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-6-2-3"; }
                    attribute :>> clauseNumber = "6.2.3";
                    attribute :>> title = "examining requests for change";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause6_2_4 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-6-2-4"; }
                    attribute :>> clauseNumber = "6.2.4";
                    attribute :>> title = "approving requests for change";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause6_2_5 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-6-2-5"; }
                    attribute :>> clauseNumber = "6.2.5";
                    attribute :>> title = "informing users and regulators";
                    attribute :>> normativeStrength = "shall";
                }
            }
            part iec62304Clause6_3 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-IEC-62304-6-3"; }
                attribute :>> clauseNumber = "6.3";
                attribute :>> title = "making modifications";
                attribute :>> normativeStrength = "shall";
                part iec62304Clause6_3_1 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-6-3-1"; }
                    attribute :>> clauseNumber = "6.3.1";
                    attribute :>> title = "making changes through the defined process";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause6_3_2 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-6-3-2"; }
                    attribute :>> clauseNumber = "6.3.2";
                    attribute :>> title = "releasing the changed software again";
                    attribute :>> normativeStrength = "shall";
                }
            }
        }
        part iec62304Clause7 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-IEC-62304-7"; }
            attribute :>> clauseNumber = "7";
            attribute :>> title = "managing software risk";
            attribute :>> normativeStrength = "shall";
            part iec62304Clause7_1 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-IEC-62304-7-1"; }
                attribute :>> clauseNumber = "7.1";
                attribute :>> title = "how software can contribute to hazardous situations";
                attribute :>> normativeStrength = "shall";
                part iec62304Clause7_1_1 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-7-1-1"; }
                    attribute :>> clauseNumber = "7.1.1";
                    attribute :>> title = "the software items that can contribute to a hazardous situation";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause7_1_2 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-7-1-2"; }
                    attribute :>> clauseNumber = "7.1.2";
                    attribute :>> title = "possible causes of that contribution";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause7_1_3 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-7-1-3"; }
                    attribute :>> clauseNumber = "7.1.3";
                    attribute :>> title = "reviewing the known anomalies of SOUP";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause7_1_4 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-7-1-4"; }
                    attribute :>> clauseNumber = "7.1.4";
                    attribute :>> title = "recording the causes found";
                    attribute :>> normativeStrength = "shall";
                }
            }
            part iec62304Clause7_2 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-IEC-62304-7-2"; }
                attribute :>> clauseNumber = "7.2";
                attribute :>> title = "controls for software-related risk";
                attribute :>> normativeStrength = "shall";
                part iec62304Clause7_2_1 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-7-2-1"; }
                    attribute :>> clauseNumber = "7.2.1";
                    attribute :>> title = "choosing the risk control measures";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause7_2_2 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-7-2-2"; }
                    attribute :>> clauseNumber = "7.2.2";
                    attribute :>> title = "controls realised in software";
                    attribute :>> normativeStrength = "shall";
                }
            }
            part iec62304Clause7_3 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-IEC-62304-7-3"; }
                attribute :>> clauseNumber = "7.3";
                attribute :>> title = "checking the risk control measures";
                attribute :>> normativeStrength = "shall";
                part iec62304Clause7_3_1 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-7-3-1"; }
                    attribute :>> clauseNumber = "7.3.1";
                    attribute :>> title = "showing that each risk control measure works";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause7_3_3 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-7-3-3"; }
                    attribute :>> clauseNumber = "7.3.3";
                    attribute :>> title = "tracing hazards to causes, controls and their verification";
                    attribute :>> normativeStrength = "shall";
                }
            }
            part iec62304Clause7_4 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-IEC-62304-7-4"; }
                attribute :>> clauseNumber = "7.4";
                attribute :>> title = "risk work for software changes";
                attribute :>> normativeStrength = "shall";
                part iec62304Clause7_4_1 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-7-4-1"; }
                    attribute :>> clauseNumber = "7.4.1";
                    attribute :>> title = "the safety effect of a software change";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause7_4_2 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-7-4-2"; }
                    attribute :>> clauseNumber = "7.4.2";
                    attribute :>> title = "the effect of a change on existing risk controls";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause7_4_3 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-7-4-3"; }
                    attribute :>> clauseNumber = "7.4.3";
                    attribute :>> title = "risk work prompted by those analyses";
                    attribute :>> normativeStrength = "shall";
                }
            }
        }
        part iec62304Clause8 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-IEC-62304-8"; }
            attribute :>> clauseNumber = "8";
            attribute :>> title = "managing the software configuration";
            attribute :>> normativeStrength = "shall";
            part iec62304Clause8_1 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-IEC-62304-8-1"; }
                attribute :>> clauseNumber = "8.1";
                attribute :>> title = "naming and versioning what is under control";
                attribute :>> normativeStrength = "shall";
                part iec62304Clause8_1_1 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-8-1-1"; }
                    attribute :>> clauseNumber = "8.1.1";
                    attribute :>> title = "a scheme for identifying items and their versions";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause8_1_2 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-8-1-2"; }
                    attribute :>> clauseNumber = "8.1.2";
                    attribute :>> title = "identifying each SOUP item";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause8_1_3 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-8-1-3"; }
                    attribute :>> clauseNumber = "8.1.3";
                    attribute :>> title = "identifying the documents that describe the system configuration";
                    attribute :>> normativeStrength = "shall";
                }
            }
            part iec62304Clause8_2 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-IEC-62304-8-2"; }
                attribute :>> clauseNumber = "8.2";
                attribute :>> title = "controlling changes";
                attribute :>> normativeStrength = "shall";
                part iec62304Clause8_2_1 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-8-2-1"; }
                    attribute :>> clauseNumber = "8.2.1";
                    attribute :>> title = "approving requests to change";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause8_2_2 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-8-2-2"; }
                    attribute :>> clauseNumber = "8.2.2";
                    attribute :>> title = "making approved changes";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause8_2_3 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-8-2-3"; }
                    attribute :>> clauseNumber = "8.2.3";
                    attribute :>> title = "checking changes";
                    attribute :>> normativeStrength = "shall";
                }
                part iec62304Clause8_2_4 : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-IEC-62304-8-2-4"; }
                    attribute :>> clauseNumber = "8.2.4";
                    attribute :>> title = "tracing each change";
                    attribute :>> normativeStrength = "shall";
                }
            }
            part iec62304Clause8_3 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-IEC-62304-8-3"; }
                attribute :>> clauseNumber = "8.3";
                attribute :>> title = "recording the state of configuration items";
                attribute :>> normativeStrength = "shall";
            }
        }
        part iec62304Clause9 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-IEC-62304-9"; }
            attribute :>> clauseNumber = "9";
            attribute :>> title = "resolving software problems";
            attribute :>> normativeStrength = "shall";
            part iec62304Clause9_1 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-IEC-62304-9-1"; }
                attribute :>> clauseNumber = "9.1";
                attribute :>> title = "writing up problem reports";
                attribute :>> normativeStrength = "shall";
            }
            part iec62304Clause9_2 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-IEC-62304-9-2"; }
                attribute :>> clauseNumber = "9.2";
                attribute :>> title = "looking into a problem";
                attribute :>> normativeStrength = "shall";
            }
            part iec62304Clause9_3 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-IEC-62304-9-3"; }
                attribute :>> clauseNumber = "9.3";
                attribute :>> title = "telling the parties concerned";
                attribute :>> normativeStrength = "shall";
            }
            part iec62304Clause9_4 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-IEC-62304-9-4"; }
                attribute :>> clauseNumber = "9.4";
                attribute :>> title = "making the fix through change control";
                attribute :>> normativeStrength = "shall";
            }
            part iec62304Clause9_5 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-IEC-62304-9-5"; }
                attribute :>> clauseNumber = "9.5";
                attribute :>> title = "keeping the problem records";
                attribute :>> normativeStrength = "shall";
            }
            part iec62304Clause9_6 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-IEC-62304-9-6"; }
                attribute :>> clauseNumber = "9.6";
                attribute :>> title = "looking for trends across problems";
                attribute :>> normativeStrength = "shall";
            }
            part iec62304Clause9_7 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-IEC-62304-9-7"; }
                attribute :>> clauseNumber = "9.7";
                attribute :>> title = "checking that a problem is resolved";
                attribute :>> normativeStrength = "shall";
            }
            part iec62304Clause9_8 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-IEC-62304-9-8"; }
                attribute :>> clauseNumber = "9.8";
                attribute :>> title = "what test documentation holds";
                attribute :>> normativeStrength = "shall";
            }
        }
    }

    // ── 4 General requirements ───────────────────────────────────────────

    // ── 5 Software development process ───────────────────────────────────

    // ── 6-9 Supporting processes ─────────────────────────────────────────

    // ── Containment ──────────────────────────────────────────────────────
    // The existing Composes relation, standard → clause → sub-clause. There
    // is no clause-specific composition type: whole/part decomposition is
    // already one relation in MEMO.

}
