package memo_assurance_requirements {
    private import ScalarValues::*;

    private import memo_core_elements::*;
    private import memo_core_enumerations_core::*;
    private import memo_core_enumerations_standards::*;
    private import memo_core_enumerations_requirements::*;
    // StakeholderNeed and the needs hierarchy now live in memo_assurance_requirements_needs.
    private import memo_assurance_requirements_needs::*;

    // Declared in core. The name here is kept for the models that use it.
    public import memo_core_elements::RiskDriver;

    // What a requirement is about: the system, the software, the hardware, or
    // the instructions for use. One axis, and the members are its values.
    //
    // The design-control ROLE — input versus output,
    // ISO 13485 §7.3.3/§7.3.4 — is a different axis and is not here: multiplied
    // into the subject, a requirement could not say "software" without also
    // committing to a role. A role, if a project needs one, is its own
    // attribute.
    //
    // The instructions for use are neither hardware nor software: the device
    // satisfies such a requirement with words rather than with a part or a
    // module, and it is verified by reviewing the IFU rather than by testing a
    // build (EU MDR Annex I §23.4, ISO 20417, IEC 62366-1 §7.2).
    enum def RequirementTypeKind {
        enum userNeed;
        enum system;
        enum software;
        enum soup;
        enum hardware;
        enum firmware;
        enum security;
        enum usability;
        enum ifu;
        enum labeling;
        enum regulatory;
    }

    // Executable requirements (SysML v2 native):
    // - Use `assume constraint { ... }` inside a Requirement to state the operating envelope
    //   or precondition under which the requirement applies (if false, the requirement is
    //   not applicable rather than failed).
    // - Use `require constraint { ... }` to state the checkable quantitative predicate that
    //   MEMO evaluates against bound model values alongside `satisfy` traceability.
    requirement def Requirement specializes MemoRequirementElement {
        @MemoIdentity { :>> label = "Requirement"; }
        attribute requirementType : RequirementTypeKind;
        attribute sourceKind : RequirementSourceKind;
        attribute concernKind : ConcernKind;
        // Editorial state is the inherited `status : ElementStatusKind` — the
        // one status vocabulary in MEMO. Whether a requirement is implemented,
        // verified, or validated is read from its Realizes / VerifiedBy /
        // Validates links, not restated here.
        attribute acceptanceCriteria : String;
        // The parts of the statement in words: what it is about, who is involved, what it takes for granted and
        // what it promises. Where a tool should check them, write a `subject`, an `assume constraint` or a
        // `require constraint`.
        attribute subjectDescription : String[0..1];
        attribute actorDescription : String[0..1];
        attribute assumptionSummary : String[0..1];
        attribute guaranteeSummary : String[0..1];
        // Authoring notation. `notation` selects the syntactic discipline the
        // `doc` follows; the slot attributes below carry the parsed clauses
        // so tools can lint pattern conformance and render either style.
        attribute notation : RequirementNotationKind;
        attribute earsPattern : EarsPatternKind;   // applies when notation = ears
        attribute obligation : ObligationKind;      // shall/should/will (RFC 2119, SOPHIST legal-obligation)
        attribute conditionClause : String;         // EARS When/While/If/Where or SOPHIST condition clause
        attribute systemResponse : String;          // the "shall <system response>" predicate
        // software requirement / specification (IEC 62304)
        attribute safetyClass : SafetyClassKind[0..1];
        // hardware requirement
        attribute electricalSafetyRelevant : Boolean;
        // design-control specification (ISO 13485 design output)
        attribute specificationDomain : String;
        attribute sourceFolder : String;
    }
    // Named constant defined by a source requirements document (e.g. CriSys
    // GPCA App. A.4) and referenced from requirement statements.
    part def SystemConstant specializes MemoPart {
        @MemoIdentity { :>> label = "System constant"; }
        attribute symbol : String;          // identifier as written in the source, e.g. "Tolerance_Max const"
        attribute unit : String;
        attribute valueType : String;
        attribute constantValue : String;   // empty when the source leaves the value open
        attribute valueCondition : String;  // constraints on the value stated by the source
    }
    // One row of a notification/alarm action table (e.g. CriSys GPCA REQ 59):
    // a named notification, its priority, and the actions the system must take.
    part def NotificationSpec specializes MemoPart {
        @MemoIdentity { :>> label = "Notification spec"; }
        attribute priority : NotificationPriorityKind;
        attribute visualNotification : Boolean;
        attribute audioNotification : Boolean;
        attribute inhibitInfusion : Boolean;
        attribute inhibitSquareBolus : Boolean;
        attribute inhibitPatientBolus : Boolean;
        attribute stopBolus : Boolean;
    }
}
