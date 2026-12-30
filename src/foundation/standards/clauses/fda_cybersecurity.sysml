// FDA guidance — "Cybersecurity in Medical Devices: Quality Management System
// Considerations and Content of Premarket Submissions" (February 2026).
//
// The names here carry no year. A new edition changes `edition`, and a model
// that links to these clauses keeps its links.
//
// Guidance, not a consensus standard, so every clause here carries
// normativeStrength = "informative": FDA guidance describes current thinking
// and is not binding. It is modelled as a RegulatoryStandard all the same,
// because a submission traces to it exactly the way it traces to IEC 62304 —
// the traceability question is identical, only the enforceability differs, and
// that difference is data on the clause rather than a second mechanism.
//
// Reference granularity is the guidance's own lettered section structure (IV,
// V.A, …), not a decimal clause numbering — this document has none.
package memo_artifacts_standards_fda_cybersecurity {
    private import ScalarValues::*;
    private import memo_core_enumerations_documents::*;
    private import memo_core_relationships::*;
    private import memo_artifacts_standards_traceability::*;

    private import memo_core_elements::*;

    part fdaCybersecurity : RegulatoryStandard {
        @MemoIdentity { :>> providedId = "STD-FDA-CYBER"; }
        attribute :>> designation = "FDA Cybersecurity Guidance";
        attribute :>> edition = "2026-02";
        attribute :>> issuer = "FDA";
        attribute :>> appliesToRegime = (RegulatoryRegimeKind::FDA_510k, RegulatoryRegimeKind::FDA_PMA);
        part fdaCyberSection4 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-FDA-CYBER-IV"; :>> label = "FDACyberSectionIV"; }
            attribute :>> clauseNumber = "IV";
            attribute :>> title = "general cybersecurity principles";
            attribute :>> normativeStrength = "informative";
        }
        part fdaCyberSection5 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-FDA-CYBER-V"; :>> label = "FDACyberSectionV"; }
            attribute :>> clauseNumber = "V";
            attribute :>> title = "secure product development framework";
            attribute :>> normativeStrength = "informative";
            part fdaCyberSection5A : StandardClause {
                @MemoIdentity { :>> providedId = "STD-FDA-CYBER-V-A"; :>> label = "FDACyberSectionVA"; }
                attribute :>> clauseNumber = "V.A";
                attribute :>> title = "security risk management";
                attribute :>> normativeStrength = "informative";
            }
            part fdaCyberSection5B : StandardClause {
                @MemoIdentity { :>> providedId = "STD-FDA-CYBER-V-B"; :>> label = "FDACyberSectionVB"; }
                attribute :>> clauseNumber = "V.B";
                attribute :>> title = "security architecture";
                attribute :>> normativeStrength = "informative";
            }
            part fdaCyberSection5C : StandardClause {
                @MemoIdentity { :>> providedId = "STD-FDA-CYBER-V-C"; :>> label = "FDACyberSectionVC"; }
                attribute :>> clauseNumber = "V.C";
                attribute :>> title = "cybersecurity testing";
                attribute :>> normativeStrength = "informative";
            }
        }
        part fdaCyberSection6 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-FDA-CYBER-VI"; :>> label = "FDACyberSectionVI"; }
            attribute :>> clauseNumber = "VI";
            attribute :>> title = "cybersecurity transparency and vulnerability management";
            attribute :>> normativeStrength = "informative";
        }
        part fdaCyberSection7 : StandardClause {
            @MemoIdentity { :>> providedId = "STD-FDA-CYBER-VII"; :>> label = "FDACyberSectionVII"; }
            attribute :>> clauseNumber = "VII";
            attribute :>> title = "cyber devices under section 524B of the FD&C Act";
            attribute :>> normativeStrength = "informative";
        }
    }
}
