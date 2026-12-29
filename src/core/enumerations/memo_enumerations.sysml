package memo_core_enumerations {
    private import ScalarValues::*;

    // Where a legend gets the value it colours by, when that value is not
    // stored on the element at all but derived from the model.
    enum def LegendSourceKind {
        // Depth in the view's own composition hierarchy: the root is 0, its
        // parts 1, theirs 2. This is what "L0 / L1 / L2" actually means, and
        // the tree already computes it — reading it back out of an id string
        // would make a naming convention load-bearing and break the moment
        // something is renamed or re-parented.
        enum hierarchyDepth;
        // The element's ontology kind, which is a field rather than an
        // attribute — and on a block definition diagram it is usually the only
        // thing worth colouring by, since definitions carry few attributes.
        enum elementKind;
    }

    // What a legend colours. The values are SysML's own usage keywords, so a
    // renderer matches an element's construct directly rather than translating
    // a private vocabulary into one.
    enum def LegendScopeKind {
        // Plural, because `part`, `item`, `port`, `action` and `connection` are
        // SysML keywords and cannot name an enum literal. The renderer maps
        // each to the construct it scopes.
        enum parts;
        enum items;
        enum ports;
        enum actions;
        enum connections;
    }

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
    enum def RequirementSourceKind {
        enum stakeholderNeed;
        enum risk;
        enum designDecision;
        enum changeRequest;
        enum sourceDocument;
        enum extension;
    }
    // Notification/alarm priority as used by source requirement documents
    // (e.g. CriSys GPCA REQ 59 action table: High/Med/Low).
    enum def NotificationPriorityKind {
        enum high;
        enum medium;
        enum low;
    }
    enum def RequirementNotationKind {
        enum freeText;
        enum ears;
        enum sophist;
        enum formalConstraint;
    }
    enum def EarsPatternKind {
        enum ubiquitous;
        enum eventDriven;
        enum stateDriven;
        enum optionalFeature;
        enum unwantedBehavior;
        enum complex;
    }
    enum def ObligationKind {
        enum shall;
        enum should;
        enum will;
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
    // How a physical interface encodes what it carries. InterfaceKind says
    // WHAT crosses (data, control, power); this says HOW the signal is
    // represented, which decides what has to be specified about it:
    enum def SignalingKind {
        doc /* Continuous value: the quantity IS the information (a 0.5-4.5 V
             * sensor output, a 4-20 mA loop). Needs a range, accuracy and
             * noise bound. */
        enum analog;
        doc /* Encoded symbols: the information is bits, serial or parallel,
             * framed by a protocol (SPI, CAN, Ethernet). Needs a protocol,
             * a bit rate and a logic level. */
        enum digital;
        doc /* One level means one of two states (a switch contact, an
             * enable line). Needs a logic level and a debounce, not a
             * protocol. */
        enum discrete;
        doc /* The information is in the timing of edges: PWM duty, step and
             * direction, frequency output. Needs a frequency range and a
             * resolution. */
        enum pulse;
        doc /* Power transfer, not signalling: the quantity is delivered for
             * its energy. Needs a rating, not a protocol. */
        enum powerTransfer;
    }
    // The physical medium a hardware connection runs over.
    enum def PhysicalMediumKind {
        enum electrical;
        enum fluidic;
        enum pneumatic;
        enum mechanical;
        enum optical;
        enum acoustic;
        enum thermal;
        enum radioFrequency;
    }
    // AADL (SAE AS5506) port category. Distinct from InterfaceKind, which says
    // WHAT crosses a port; this says HOW it is delivered, and the difference is
    // safety-relevant: when a deadline is missed a `data` port overwrites the
    // last sample and loses it, while an `event` or `eventData` port queues,
    // and a queue that outgrows its bound is a different failure with a
    // different mitigation. MEMO carried the distinction on items and not on
    // ports, so neither failure could be argued about at the boundary where it
    // happens.
    enum def PortCategoryKind {
        doc /* Sampled. The reader sees the most recent value; a missed
             * deadline drops a sample and never blocks. */
        enum data;
        doc /* Queued signal with no payload. A missed deadline grows the
             * queue; overflow is the failure to bound.
             *
             * Quoted because `event` is reserved in SysML v2 — the same
             * treatment GovernKind's `'use'` already gets. AADL's word is kept
             * rather than paraphrased to `queued`: it is the term the standard
             * and every AADL tool use, and a renamed one would not survive a
             * round trip. */
        enum 'event';
        doc /* Queued signal carrying a payload — the queueing semantics of
             * `event` with the value of `data`. */
        enum eventData;
    }
    enum def FlowKind {
        enum information;
        enum command;
        enum status;
        enum telemetry;
        enum alarm;
        enum configuration;
        enum measurement;
        enum audit;
        enum power;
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
    enum def SafetyClassKind {
        enum none;
        enum A;
        enum B;
        enum C;
    }
    enum def ComplexityKind {
        enum low;
        enum medium;
        enum high;
        enum complex;
    }
    enum def LifecycleStateKind {
        enum concept;
        enum development;
        enum released;
        enum maintenance;
        enum obsolete;
    }
    // How much of the product a test exercises, and where it is carried out: the protocol of a
    // verification case (FDA's recommended performance-testing information), not a record of a run.
    enum def TestLevelKind {
        enum unit;
        enum integration;
        enum subassembly;
        enum system;
        enum systemWithAccessories;
    }
    enum def TestCategoryKind {
        enum software;
        enum hardware;
        enum firmware;
        enum system;
        enum systemOfSystems;
        enum mechanical;
        enum electrical;
        enum cybersecurity;
        enum usability;
        enum performance;
        enum reliability;
        enum regulatoryCompliance;
        enum other;
    }
    enum def TestEnvironmentKind {
        enum bench;
        enum inSilico;
        enum exVivo;
        enum cadaver;
        enum animal;
        enum clinical;
    }
    enum def MemoVerificationMethodKind {
        enum inspection;
        enum analytical;
        enum demonstration;
        enum test;
        enum simulation;
        enum formalProof;
        enum modelChecking;
    }
    // The submission regime a model targets, and the regimes a standard has
    // standing in. This is the axis that decides which clauses a model is
    // required to claim: `required(model)` is the clauses of every standard
    // whose `appliesToRegime` intersects the regimes the model's
    // ModelMethodBinding declares.
    //
    // The members are spelled as the regulatory designations themselves rather
    // than in the lowerCamel convention the rest of this file uses. All 44 DHF
    // templates already carry these exact strings in `required_for`, and any
    // transformation between the enum and those arrays would be a hardcoded
    // spelling map in TypeScript — the one thing the standards axis exists to
    // avoid. One vocabulary, one spelling, declared here.
    enum def RegulatoryRegimeKind {
        enum CE;
        enum MDR;
        enum UKCA;
        enum FDA_510k;
        enum FDA_PMA;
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
    enum def RiskControlKind {
        enum inherentSafeDesign;
        enum protectiveMeasure;
        enum informationForSafety;
        enum alarm;
        enum interlock;
        enum monitoring;
        enum plausibilityCheck;
    }
    enum def HazardTypeKind {
        enum drugDeliveryError;
        enum energyExposure;
        enum informationError;
        enum mechanicalFailure;
        enum biologicalContamination;
        enum softwareAnomaly;
        enum useError;
        enum environmentalHazard;
    }
    // Cause-source categories for hazard causal trees. Mirrors the
    // cause-source tables of the FDA GIIP hazard taxonomy (Zhang et al.
    // 2010, Tables 2-9) and the section headings of the GIP Hazard
    // Analysis v1.0 (Arney et al. 2009, section 2.4.1-2.4.8).
    enum def CauseSourceKind {
        enum operational;
        enum environmental;
        enum electrical;
        enum hardware;
        enum software;
        enum mechanical;
        enum biologicalChemical;
        enum usageCause;
    }
    // The eight standard SysML v2 view kinds (spec taxonomy). Every
    // diagram view resolves to exactly one of these (Epic KK).
    // How much of an interconnection drawing's port and connector detail is
    // shown. Declared on the view, because how much detail a drawing carries
    // is part of what the drawing IS — a summary IBD and a fully expanded one
    // answer different questions about the same elements.
    // `everything` and `hidden`, not `all` and `none`: both of those are SysML
    // keywords and a literal cannot be named one — the same reason
    // LegendScopeKind is plural. The renderer maps each to the display mode it
    // names.
    enum def PortDisplayKind {
        enum everything;
        enum ports;
        enum hidden;
    }

    enum def ConnectionDisplayKind {
        enum summary;
        enum everything;
        enum hidden;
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
    enum def DocumentViewKind {
        enum DHF;
        enum SDD;
        enum RMF;
        enum VV;
        enum architectureDescription;
        enum cybersecurityAssessment;
        enum threatModel;
        enum clinical;
        enum usability;
    }
    enum def SchedulingPolicyKind {
        enum nonRealTime;
        enum roundRobin;
        enum fixedPriorityPreemptive;
        enum rateMonotonic;
        enum deadlineMonotonic;
        enum EDF;
    }
    enum def BehaviorPropertyKind {
        enum stateInvariant;
        enum transitionRule;
        enum temporalProperty;
        enum safetyProperty;
        enum livenessProperty;
        enum assumption;
        enum guarantee;
    }
    enum def InterfaceItemKind {
        enum data;
        enum command;
        enum signal;
        enum 'event';
        enum material;
        enum energy;
        enum fluid;
        enum mechanicalForce;
    }
    enum def PropertyLanguageKind {
        enum naturalLanguage;
        enum pseudoFormal;
        enum agreeLike;
        enum ltlLike;
        enum ctlLike;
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
    // The first six are STRIDE. `privacyLoss` and `supplyChain` are MEMO's own.
    enum def ThreatCategoryKind {
        enum spoofing;
        enum tampering;
        enum repudiation;
        enum informationDisclosure;
        enum denialOfService;
        enum elevationOfPrivilege;
        enum privacyLoss;
        enum supplyChain;
    }
    enum def CyberControlKind {
        enum prevent;
        enum detect;
        enum respond;
        enum recover;
        enum hardening;
        enum monitoring;
        enum authentication;
        enum authorization;
        enum encryption;
        enum integrityProtection;
        enum audit;
        enum updateMechanism;
    }
    enum def AssetKind {
        enum data;
        enum credential;
        enum configuration;
        enum software;
        enum hardware;
        enum networkConnection;
        enum auditRecord;
        enum safetyCriticalFunction;
    }
    // How much an asset needs confidentiality, integrity or availability
    // protection. A rating, not prose, so assets can be compared and a rule
    // can select the ones whose integrity need is high.
    enum def SecurityNeedKind {
        enum low;
        enum medium;
        enum high;
        enum veryHigh;
    }
    enum def ViewOutputKind {
        enum diagram;
        enum table;
        enum matrix;
        enum documentSection;
        enum dashboard;
    }
    // Which parts a nested system view keeps. Hardware and software open on what
    // realizes the part. A view that states none keeps all three.
    enum def NestedStructureKind {
        // `LogicalComponent` and its specializations.
        enum logical;
        // `PhysicalElement` and its specializations.
        enum hardware;
        // `SoftwareElement` and its specializations.
        enum software;
    }

    // The drawing family is independent of the standard SysML view kind.
    enum def MemoDiagramKind {
        enum 'context';
        enum 'activity';
        enum 'tree';
        enum internalBlock;
        enum 'sequence';
        enum stateMachine;
        enum 'general';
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
    enum def DeploymentKind {
        enum native;
        enum containerized;
        enum cloudHosted;
        enum embedded;
        enum partitioned;
    }
    // Which side of a system context diagram a participant belongs on.
    // Animate and inanimate are kept apart because they are governed
    // differently: a human participant carries training and use-error
    // considerations (IEC 62366-1), an external system carries interface and
    // interoperability ones.
    enum def ContextSideKind {
        // A human who interacts with the device (IEC 62366-1 intended user).
        enum 'actor';
        // An inanimate external system, device, or supply the device exchanges with.
        enum externalSystem;
        // The setting the device sits inside (IEC 62366-1 3.20 use environment).
        enum environment;
        // A condition the context imposes rather than a thing it connects to —
        // regulatory, clinical, or operational limits on use.
        enum 'constraint';
    }
    enum def ActorKind {
        enum patient;
        enum clinician;
        enum caregiver;
        enum technician;
        enum administrator;
    }
    enum def ValidationMethodKind {
        enum clinicalTrial;
        enum summativeUsabilityTest;
        enum comparativeStudy;
        enum benchmarkTest;
        enum simulatedUse;
    }
    enum def OperationalEntityKind {
        enum human;
        enum externalSystem;
        enum environmentalEntity;
        enum regulatoryBody;
        // An organization that is not a regulator: a hospital, a care team, a manufacturer.
        enum organization;
        enum device;
        enum informationArtifact;
    }
    enum def FunctionalFlowKind {
        enum nominal;
        enum error;
        enum degraded;
        enum alarm;
        enum startup;
        enum shutdown;
        enum calibration;
    }
    enum def ProcessingNodeKind {
        enum CPU;
        enum GPU;
        enum microcontroller;
        enum FPGA;
        enum SoC;
        enum gateway;
        enum cloudServer;
        enum edgeDevice;
        enum DSP;
    }
    enum def FailureModeKind {
        enum lossOfFunction;
        enum degradedFunction;
        enum unintendedFunction;
        enum intermittentFunction;
        enum prematureFunction;
        enum delayedFunction;
    }
    enum def FailureEffectLevelKind {
        enum local;
        enum nextHigher;
        enum endEffect;
    }
    enum def FailureCauseCategoryKind {
        enum design;
        enum manufacturing;
        enum material;
        enum wear;
        enum misuse;
        enum environmental;
        enum software;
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
    // Qualitative likelihood of occurrence (ISO 14971 / AAMI TIR style
    // Likert scale), used wherever a hazard, failure, or fault-tree event
    // carries a qualitative occurrence estimate rather than a measured rate.
    enum def ProbabilityKind {
        enum incredible;
        enum improbable;
        enum remote;
        enum occasional;
        enum probable;
        enum frequent;
    }
    // Qualitative ability to detect a failure/threat before it causes harm —
    // used for FMEA detection ratings and cybersecurity detectability.
    enum def DetectionKind {
        enum high;
        enum moderate;
        enum low;
        enum none;
    }
    // ISO 14971 clause 3.14/8 risk acceptability decision.
    enum def RiskAcceptabilityKind {
        enum acceptable;
        enum alarp;
        enum unacceptable;
    }
    enum def DetectionMethodKind {
        enum inspection;
        enum testing;
        enum monitoring;
        enum alarm;
        enum userReport;
        enum selfDiagnostic;
        enum periodicMaintenance;
    }
    enum def FMEAActionKind {
        enum designChange;
        enum processChange;
        enum verificationActivity;
        enum labeling;
        enum training;
        enum monitoring;
    }
    enum def FaultTreeEventKind {
        enum topEvent;
        enum intermediateEvent;
        enum basicEvent;
        enum undevelopedEvent;
        enum houseEvent;
        enum externalEvent;
        enum conditionalEvent;
    }
    enum def FaultTreeGateKind {
        enum andGate;
        enum orGate;
        enum kOfNGate;
        enum xorGate;
        enum inhibitGate;
        enum priorityAndGate;
    }
    enum def DesignDecisionStatusKind {
        enum proposed;
        enum accepted;
        enum superseded;
        enum rejected;
    }
    enum def RiskControlImplementationKind {
        enum hardwareDesign;
        enum softwareDesign;
        enum labeling;
        enum training;
        enum proceduralControl;
    }
    enum def ActionKind {
        enum transform;
        enum validate;
        enum route;
        enum store;
        enum present;
        enum actuate;
        enum sense;
        enum compute;
        enum filtering;
        enum encrypt;
        enum authenticate;
    }
    enum def MessageKind {
        enum synchronous;
        enum asynchronous;
        enum reply;
        enum create;
        enum destroy;
        enum timeout;
    }
    enum def TimingConstraintKind {
        enum deadline;
        enum period;
        enum jitter;
        enum latency;
        enum separation;
        enum burstInterval;
    }
    enum def HAZOPGuideWordKind {
        enum no;
        enum more;
        enum less;
        enum asWellAs;
        enum partOf;
        enum reverse;
        enum other;
        enum early;
        enum late;
        enum before;
        enum subsequent;
    }
    enum def ChangeTypeKind {
        enum corrective;
        enum preventive;
        enum enhancement;
        enum regulatoryDriven;
    }
    enum def UseErrorCategoryKind {
        enum perception;
        enum cognition;
        enum actionCategory;
        enum memoryRecall;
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
