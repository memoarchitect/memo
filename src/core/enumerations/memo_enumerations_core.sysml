package memo_core_enumerations_core {
    private import ScalarValues::*;

    enum def ConcernKind {
        enum safety;
        enum usability;
        enum cybersecurity;
        enum performance;
        enum interoperability;
        enum reliability;
        enum privacy;
        enum regulatory;
        enum clinical;
    }
    enum def InterfaceKind {
        enum data;
        enum control;
        enum analogSignal;
        enum digitalSignal;
        enum power;
        enum network;
        enum api;
        enum userInteraction;
        enum notification;
        enum logging;
        enum mechanical;
        enum fluidic;
    }
    // Direction of a flow across a boundary.
    //
    // A port usage says `in` / `out` / `inout` natively, which is the
    // language's own spelling and the only one a conforming tool reads. This
    // enum is for constructs that are not ports and so cannot use the keyword:
    //
    //   Interface.direction / .directionality   (interface def)
    //   LogicalConnector.direction              (connection def)
    //   OperationalInteraction.direction        (part def)
    enum def DirectionKind {
        enum input;
        enum output;
        enum inputOutput;
    }
    enum def CriticalityKind {
        enum low;
        enum medium;
        enum high;
        enum catastrophic;
    }
    enum def LifecycleStateKind {
        enum concept;
        enum development;
        enum released;
        enum maintenance;
        enum obsolete;
    }
    enum def ArtifactKind {
        enum plan;
        enum requirementSpecification;
        enum architectureDescription;
        enum softwareDesignDescription;
        enum riskRecord;
        enum traceMatrix;
        enum testProtocol;
        enum testReport;
        enum evidenceRecord;
        enum cybersecurityAssessment;
        enum threatModel;
        enum usabilityEngineeringReport;
        enum clinicalSafetyReport;
        enum failureModeEffectsAnalysis;
        enum soupList;
        enum designInputPlan;
        enum designOutputPlan;
        enum softwareDevelopmentPlan;
        enum labelingSpecification;
        enum designHistoryFileIndex;
        enum designChangeLog;
    }

    enum def DiagramViewKind {
        enum general;
        enum interconnection;
        enum actionflow;
        enum statetransition;
        enum sequence;
        enum grid;
        enum browser;
        enum geometry;
    }
    enum def RuleStrengthKind {
        enum optional;
        enum recommended;
        enum required;
        enum forbidden;
    }
    enum def RulePredicateKind {
        enum requireRelationship;
        enum conditionalRequireRelationship;
        enum requireAttribute;
        enum uniqueAttribute;
        enum cardinalityCheck;
        enum coverageCheck;
    }
    enum def RuleSeverityKind {
        enum error;
        enum warning;
        enum info;
    }
    enum def RuleCategoryKind {
        enum closure;
        enum coverage;
        enum lifecycle;
        enum crossLayer;
        enum quantitative;
    }
    // How far a methodology may tailor a rule. `invariant` rules hold the
    // ontology's own consistency and may only change in an ontology release;
    // `assurance` and `methodology` rules may be disabled or replaced through
    // an explicit RulePolicy carrying rationale and authority.
    enum def RuleTailoringKind {
        enum invariant;
        enum assurance;
        enum methodology;
    }
    // Why a rule exists. `modelling` rules keep a model well formed whatever the
    // product is. `medicalDevice` rules exist because a medical-device standard or
    // guidance asks for the thing they check, and each should say which clause it
    // enforces (`#EnforcesClause dependency from <rule> to <clause>`). `organisation` rules are a user's own.
    enum def RuleDomainKind {
        enum modelling;
        enum medicalDevice;
        enum organisation;
    }
    // How firmly the rule's source asks for what it checks, separate from the
    // severity a finding carries and from how far the rule may be tailored. A
    // `required` rule enforces a clause that says "shall"; a `recommended` one a
    // clause that says "should", or a practice the ontology holds as sound;
    // `bestPractice` is advice with no clause behind it. A rule that states no
    // severity takes one from this: error, warning, info.
    enum def RuleObligationKind {
        enum required;
        enum recommended;
        enum bestPractice;
    }
    // The one action a finding offers to clear itself, from those Architect
    // has. A rule that names none offers to open the element.
    enum def RuleFixKind {
        enum placeUnder;
        enum allocateTo;
        enum realizeBy;
        enum makePrecise;
        enum yesNo;
        enum createAndLink;
    }
    // How a relation places elements in a workspace; see
    // memo_core_relationships_workspace_membership.
    enum def WorkspaceMembershipKind {
        enum sourceFollowsTarget;
        enum targetFollowsSource;
        enum neither;
    }
    enum def RuleDispositionKind {
        enum enabled;
        enum disabled;
        enum replaced;
    }
    // Whether a methodology's inclusion lists are the whole selection or a
    // deliberate subset. An empty list under `explicit` selects nothing; it
    // never means "everything". `allAvailable` is the only way to say "all",
    // and it is always deliberate. (SysML v2 reserves `all`, so the literal is
    // spelled `allAvailable`.)
    enum def ScopeModeKind {
        enum allAvailable;
        enum explicit;
    }
    enum def WorkflowStageKind {
        enum context;
        enum requirements;
        enum behavior;
        enum architecture;
        enum interfaces;
        enum risk;
        enum verificationStage;
        enum evidence;
        enum documents;
        // The stages of the default method's steps, beyond the six above.
        enum operational;
        enum functional;
        enum logical;
        enum physical;
        // How the system is built, in software, hardware and its user interface.
        enum implementation;
        // How it is assembled and deployed.
        enum realization;
        enum humanFactors;
        enum security;
        enum release;
    }
    // The level a method step is worked at: the system of systems, or one system.
    enum def MethodLevelKind {
        enum systemOfSystems;
        enum system;
    }
    // The two sides of the method map: the architecture, from intent to realization, and the
    // assurance disciplines that work across every layer of it.
    enum def MethodAxisKind {
        enum architecture;
        enum assurance;
    }
    enum def ViewOutputKind {
        enum diagram;
        enum table;
        enum matrix;
        enum documentSection;
        enum dashboard;
    }

    enum def PresentationKind {
        enum blockDiagram;
        enum contextDiagram;
        enum internalDiagram;
        enum activityDiagram;
        enum stateDiagram;
        enum behaviorTree;
        enum sequenceDiagram;
        enum riskTable;
        enum traceMatrix;
        enum narrativeSection;
        // A captured screen with its regions drawn over it — the presentation
        // of the geometry view kind.
        enum screenLayout;
        enum custom;
    }
    // ISO 14971 severity of harm — distinct from the general-purpose
    // CriticalityKind used elsewhere for architecture/software criticality.
    enum def SeverityKind {
        enum negligible;
        enum minor;
        enum serious;
        enum critical;
        enum catastrophic;
    }
    // Lifecycle of a review remark on a model element. `rejected` is a closed
    // state with a stated reason, not a deletion: a design review that
    // considered a point and declined it is a record the DHF wants to keep.
    enum def CommentStatusKind {
        enum open;
        enum acknowledged;
        enum addressed;
        enum resolved;
        enum rejected;
    }
}
