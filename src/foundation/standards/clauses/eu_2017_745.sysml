// Regulation (EU) 2017/745 on medical devices (the EU MDR).
//
// Only the articles and annex sections that a MEMO document template cites are
// represented. An annex section is numbered with its annex, such as
// "Annex I §23.1", because the same section number exists in several annexes.
// `title` is a MEMO-AUTHORED scope phrase, not the wording of the Regulation.
package memo_artifacts_standards_eu_2017_745 {
    private import ScalarValues::*;
    private import memo_core_enumerations_documents::*;
    private import memo_core_relationships::*;
    private import memo_artifacts_standards_traceability::*;

    private import memo_core_elements::*;

    part euMdr : RegulatoryStandard {
        @MemoIdentity { :>> providedId = "STD-EU-MDR"; }
        attribute :>> designation = "Regulation (EU) 2017/745";
        attribute :>> issuer = "European Parliament and Council";
        attribute :>> appliesToRegime = (RegulatoryRegimeKind::CE, RegulatoryRegimeKind::MDR);
        part euMdrArticle8 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-EU-MDR-ART-8"; }
            attribute :>> clauseNumber = "Article 8";
            attribute :>> title = "showing conformity through harmonised standards";
            attribute :>> normativeStrength = "shall";
        }
        part euMdrArticle9 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-EU-MDR-ART-9"; }
            attribute :>> clauseNumber = "Article 9";
            attribute :>> title = "following the common specifications of the Commission";
            attribute :>> normativeStrength = "shall";
        }
        part euMdrArticle19 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-EU-MDR-ART-19"; }
            attribute :>> clauseNumber = "Article 19";
            attribute :>> title = "the manufacturer's declaration that the device conforms";
            attribute :>> normativeStrength = "shall";
        }
        part euMdrArticle61 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-EU-MDR-ART-61"; }
            attribute :>> clauseNumber = "Article 61";
            attribute :>> title = "planning, doing and recording the clinical evaluation";
            attribute :>> normativeStrength = "shall";
        }
        part euMdrArticle83 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-EU-MDR-ART-83"; }
            attribute :>> clauseNumber = "Article 83";
            attribute :>> title = "a system that follows the device after it is placed on the market";
            attribute :>> normativeStrength = "shall";
        }
        part euMdrArticle84 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-EU-MDR-ART-84"; }
            attribute :>> clauseNumber = "Article 84";
            attribute :>> title = "the plan for post-market surveillance";
            attribute :>> normativeStrength = "shall";
        }
        part euMdrArticle86 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-EU-MDR-ART-86"; }
            attribute :>> clauseNumber = "Article 86";
            attribute :>> title = "the periodic report on safety, benefit and risk";
            attribute :>> normativeStrength = "shall";
        }
        part euMdrArticle88 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-EU-MDR-ART-88"; }
            attribute :>> clauseNumber = "Article 88";
            attribute :>> title = "reporting a significant rise in less serious incidents";
            attribute :>> normativeStrength = "shall";
        }
        part euMdrAnnexI : StandardClause {
            @MemoIdentity { :>> providedId = "STD-EU-MDR-ANN-I"; }
            attribute :>> clauseNumber = "Annex I";
            attribute :>> title = "safety and performance that every device must reach";
            attribute :>> normativeStrength = "shall";
            part euMdrAnnexI_23_1 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-EU-MDR-ANN-I-23-1"; }
                attribute :>> clauseNumber = "Annex I §23.1";
                attribute :>> title = "what applies to all information supplied with the device";
                attribute :>> normativeStrength = "shall";
                part euMdrAnnexI_23_1a : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-EU-MDR-ANN-I-23-1-A"; }
                    attribute :>> clauseNumber = "Annex I §23.1(a)";
                    attribute :>> title = "information that suits the device and that its users understand";
                    attribute :>> normativeStrength = "shall";
                }
            }
            part euMdrAnnexI_23_2 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-EU-MDR-ANN-I-23-2"; }
                attribute :>> clauseNumber = "Annex I §23.2";
                attribute :>> title = "what the label shows";
                attribute :>> normativeStrength = "shall";
            }
            part euMdrAnnexI_23_3 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-EU-MDR-ANN-I-23-3"; }
                attribute :>> clauseNumber = "Annex I §23.3";
                attribute :>> title = "what the sterile packaging shows";
                attribute :>> normativeStrength = "shall";
            }
            part euMdrAnnexI_23_4 : StandardClause {
                @MemoIdentity { :>> providedId = "STD-EU-MDR-ANN-I-23-4"; }
                attribute :>> clauseNumber = "Annex I §23.4";
                attribute :>> title = "what the instructions for use contain";
                attribute :>> normativeStrength = "shall";
                part euMdrAnnexI_23_4j : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-EU-MDR-ANN-I-23-4-J"; }
                    attribute :>> clauseNumber = "Annex I §23.4(j)";
                    attribute :>> title = "facilities, training and qualifications that users need";
                    attribute :>> normativeStrength = "shall";
                }
                part euMdrAnnexI_23_4k : StandardClause {
                    @MemoIdentity { :>> providedId = "STD-EU-MDR-ANN-I-23-4-K"; }
                    attribute :>> clauseNumber = "Annex I §23.4(k)";
                    attribute :>> title = "checking the installation, and keeping the device in good condition";
                    attribute :>> normativeStrength = "shall";
                }
            }
        }
        part euMdrAnnexII_4 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-EU-MDR-ANN-II-4"; }
            attribute :>> clauseNumber = "Annex II §4";
            attribute :>> title = "evidence for each safety and performance requirement";
            attribute :>> normativeStrength = "shall";
        }
        part euMdrAnnexII_6_1 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-EU-MDR-ANN-II-6-1"; }
            attribute :>> clauseNumber = "Annex II §6.1";
            attribute :>> title = "pre-clinical and clinical data in the technical documentation";
            attribute :>> normativeStrength = "shall";
        }
        part euMdrAnnexIII_1_1 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-EU-MDR-ANN-III-1-1"; }
            attribute :>> clauseNumber = "Annex III §1.1";
            attribute :>> title = "content of the post-market surveillance plan";
            attribute :>> normativeStrength = "shall";
        }
        part euMdrAnnexIII_1_2 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-EU-MDR-ANN-III-1-2"; }
            attribute :>> clauseNumber = "Annex III §1.2";
            attribute :>> title = "the periodic safety update report and the surveillance report";
            attribute :>> normativeStrength = "shall";
        }
        part euMdrAnnexIV : StandardClause {
            @MemoIdentity { :>> providedId = "STD-EU-MDR-ANN-IV"; }
            attribute :>> clauseNumber = "Annex IV";
            attribute :>> title = "content of the declaration of conformity";
            attribute :>> normativeStrength = "shall";
        }
        part euMdrAnnexXIV_A : StandardClause {
            @MemoIdentity { :>> providedId = "STD-EU-MDR-ANN-XIV-A"; }
            attribute :>> clauseNumber = "Annex XIV Part A";
            attribute :>> title = "how a clinical evaluation is done";
            attribute :>> normativeStrength = "shall";
        }
        part euMdrAnnexXIV_B : StandardClause {
            @MemoIdentity { :>> providedId = "STD-EU-MDR-ANN-XIV-B"; }
            attribute :>> clauseNumber = "Annex XIV Part B";
            attribute :>> title = "clinical follow-up after the device is on the market";
            attribute :>> normativeStrength = "shall";
        }
    }
}
