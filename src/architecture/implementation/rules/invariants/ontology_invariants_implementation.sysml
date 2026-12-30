package memo_rules_ontology_implementation {
    private import ScalarValues::*;
    private import memo_core_consistency_rules::*;
    private import memo_core_enumerations_core::*;
    private import memo_core_elements::*;
    private import memo_artifacts_standards_traceability::EnforcesClause;
    private import memo_artifacts_standards_iec_62366_1::*;
    private import memo_artifacts_standards_iso_13485::*;
    private import memo_artifacts_standards_iec_62304::*;

    constraint def PatientContactCharacterizedRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-032"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "PhysicalComponent";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "Patient-contact components must identify contact nature and duration (ISO 10993-1).";
        // Judged only when the answer is yes. An unstated answer is CR-ONT-116's: it is
        // not "no contact", and not yet a missing contact detail either.
        attribute predicateExpression = "patientContact != true or (contactNature != '' and contactDuration != '')";
        constraint { true }
    }
    // `patientContact` has no default: "not stated" must never read as "no contact". The
    // question is a finding of its own until it is answered. A warning on every layer: the
    // method can override a rule's severity, but not per layer, so it cannot be an error in
    // Realization alone.
    constraint def PatientContactStatedRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-116"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "PhysicalComponent";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "Say whether the part touches a patient. Biological evaluation starts from which parts contact the patient (ISO 10993-1), and an unstated answer is not a no.";
        attribute predicateExpression = "isDefinition == 'true' or patientContact == true or patientContact == false";
        attribute fix = RuleFixKind::yesNo;
        constraint { true }
    }

    // A ComponentExchange is an interface, so its ends are the ports it
    // connects, and `sourceEnd` / `targetEnd` are those elements. The compiler
    // does not check this: a compiler accepts a part at an interface end even
    // when the definition types the ends.
    constraint def ComponentExchangeSourceEndpointKindRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-072"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "ComponentExchange";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "A component exchange starts at a port. An exchange that starts at a component names no boundary, so nothing says where on the component it enters or leaves, and no port can carry its item type or direction.";
        attribute predicateExpression = "sourceEnd->size() == 1 and sourceEnd->forAll(construct == 'port')";
        constraint { true }
    }
    constraint def ComponentExchangeTargetEndpointKindRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-073"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "ComponentExchange";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "A component exchange ends at a port, on the same grounds as CR-ONT-072.";
        attribute predicateExpression = "targetEnd->size() == 1 and targetEnd->forAll(construct == 'port')";
        constraint { true }
    }

    // ── Containment stays inside one family ─────────────────────────────
    //
    // CR-ONT-075 above is this rule for functions; these are the same shape for
    // the other families. The invariant is FAMILY homogeneity, not type
    // homogeneity: a System containing a Subsystem containing a LogicalComponent
    // is correct decomposition even though all three types differ, and measured
    // 2026-08-18 only 1 of 68 containment edges had identical types at both
    // ends — a same-type rule would have rejected 98.5% of the corpus, the
    // ontology's own templates included.
    //
    // What they catch is containment CROSSING a family: a logical component
    // "containing" a software module is realization, and a hardware assembly
    // "containing" a function is allocation. Both have their own relation, and
    // writing them as containment loses the distinction.
    //
    // They read the `composes` edge, which the builder synthesizes from native
    // nesting. They read it DOWNSTREAM: a bare relation name navigates both
    // ways, so `composes` alone would reach the subject's own parent and report
    // one cross-family nesting twice. `downstream` is transitive, so the rule
    // reads as "the subtree stays in the family".
    //
    // Ports are exempt. A port is a boundary FEATURE of its owner, not a member
    // of its owner's family, and any element may carry one whatever family it
    // is in — CR-ONT-065/066 already govern what may sit at a containment end.
    // Without the exemption these rules reject `SoftwareModule composes
    // PhysicalPort`, which those rules accept, and the ontology contradicts
    // itself about a single edge.
    constraint def SoftwareContainsSoftwareRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-077"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "SoftwareElement";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "Software contains software, and the SEI Module and C&C views never contain each other: a SoftwareModule contains modules, subprograms, algorithms, data models, or configuration artifacts (never runtime components); a SoftwareProcess contains threads or runtime components (never modules or subprograms); and a SoftwareThread never contains a process.";
        attribute predicateExpression = "(not(conformsTo(SoftwareModule)) or downstream(composes)->forAll(construct == 'port' or construct == 'package' or conformsTo(SoftwareModule) or conformsTo(SoftwareSubprogram) or conformsTo(Algorithm) or conformsTo(DataModel) or conformsTo(ConfigurationArtifact))) and (not(conformsTo(SoftwareSubprogram)) or downstream(composes)->forAll(construct == 'port' or construct == 'package' or conformsTo(SoftwareSubprogram))) and (not(conformsTo(SoftwareComponent)) or downstream(composes)->forAll(construct == 'port' or construct == 'package' or conformsTo(SoftwareComponent))) and (not(conformsTo(SoftwareThread)) or downstream(composes)->forAll(construct == 'port' or construct == 'package' or not(conformsTo(SoftwareProcess)))) and downstream(composes)->forAll(construct == 'port' or construct == 'package' or conformsTo(SoftwareElement) or conformsTo(Algorithm) or conformsTo(DataModel) or conformsTo(ConfigurationArtifact))";
        constraint { true }
    }
    // A rough connection is a Logical statement ("these two talk"); between built items it has
    // to say how, with an interface def. The subject is the connection: an untyped one is a
    // ConnectionUsage, named or not. Each end is an implementation part, or a port of one. A
    // warning on every layer: the method overrides severity per rule, not per layer.
    constraint def ImplementationConnectionTypedRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-119"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "ConnectionUsage";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "A connection between two implementation items is an interface typed by an interface def, so what passes between them is specified. An untyped connection says only that they are connected.";
        attribute subjectCondition = "sourceEnd->exists(conformsTo(SoftwareElement) or conformsTo(PhysicalElement) or (construct == 'port' and owningType->exists(conformsTo(SoftwareElement) or conformsTo(PhysicalElement)))) and targetEnd->exists(conformsTo(SoftwareElement) or conformsTo(PhysicalElement) or (construct == 'port' and owningType->exists(conformsTo(SoftwareElement) or conformsTo(PhysicalElement))))";
        attribute predicateExpression = "construct == 'interface'";
        attribute fix = RuleFixKind::makePrecise;
        constraint { true }
    }
    #EnforcesClause dependency from ImplementationConnectionTypedRule to iec62304::iec62304Clause5::iec62304Clause5_3::iec62304Clause5_3_2;
    // A user interface is a family of its own: its elements sit in a UserInterface or in each
    // other, never in the software tree, though UIElement specializes SoftwareElement and so
    // passes CR-ONT-077.
    constraint def UIElementOutsideSoftwareTreeRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-122"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "UIElement";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "A user-interface element is placed in a user interface or in another user-interface element, not in the software tree.";
        attribute predicateExpression = "owningType->forAll(conformsTo(UIElement) or not(conformsTo(SoftwareElement)))";
        attribute fix = RuleFixKind::placeUnder;
        constraint { true }
    }
    constraint def PhysicalContainsPhysicalRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-079"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "PhysicalElement";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "An assembly contains physical things. PhysicalElement is the shared root the family gained for this rule — PhysicalAssembly and PhysicalComponent previously specialized MemoPart separately, which left no type meaning 'a physical thing' to name here.";
        attribute predicateExpression = "downstream(composes)->forAll(construct == 'port' or construct == 'package' or conformsTo(PhysicalElement))";
        constraint { true }
    }

    // An interface is the path between two ports; the flow over it is what
    // moves. This rule asks that a component exchange carries one: a flow
    // whose ends are the exchange's own two ports. The ends are compared as
    // elements (`intersects` matches exact ids), not as names.
    //
    // `assurance`, not `invariant`: whether every interface must declare its
    // transport is a method's call, and a method that models interfaces before
    // their flows may tailor it.
    constraint def ExchangeHasFlowRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-076"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "ComponentExchange";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "A component exchange is the connection between two ports; the flow is what crosses it. An exchange with no flow between its ports declares a path that nothing uses, so its timing and kind describe no transfer.";
        attribute predicateExpression = "linksOf(flow)->exists(sourceEnd->intersects(subject.sourceEnd) and targetEnd->intersects(subject.targetEnd))";
        constraint { true }
    }

    // The documents list the physical, the logical and the software ports of a system each in a table
    // of their own, by type.
    constraint def PortSaysWhatItIsRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-152"; }
        attribute tailoring = RuleTailoringKind::methodology;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "MemoPort";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "A port is a logical port of the design, or a physical or software port of what is built. A port whose type is none of the three is in no table of ports in the documents, so a reader does not see it.";
        attribute subjectCondition = "isDefinition != 'true'";
        attribute predicateExpression = "conformsTo(LogicalPort) or conformsTo(PhysicalPort) or conformsTo(SoftwarePort)";
        constraint { true }
    }

    constraint def PeriodicThreadTimingBudgetRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-125"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "SoftwareThread";
        attribute subjectCondition = "isDefinition != 'true' and construct == 'part' and (attributes.Dispatch_Protocol == 'Periodic' or attributes.Dispatch_Protocol == 'Supported_Dispatch_Protocols::Periodic' or attributes.Dispatch_Protocol == 'AADL_Project::Periodic' or attributes.Dispatch_Protocol == 'AADL_Project::Supported_Dispatch_Protocols::Periodic')";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "A periodic software thread must state both Period and Deadline (SAE AS5506 §5.4, Appendix A.3) so real-time schedulability can be verified.";
        attribute predicateExpression = "attributes.Period != '' and attributes.Deadline != ''";
        constraint { true }
    }

    constraint def SoftwareComponentCategoryRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-126"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "SoftwareComponent";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "A SoftwareComponent specializes AADL::Component and must carry a software AADL category (Process, Thread, ThreadGroup, Subprogram, SubprogramGroup, Data, or Abstract), never a hardware platform category such as Processor, Memory, Bus, Device, VirtualProcessor, or VirtualBus (SAE AS5506 §4.2, §5).";
        attribute predicateExpression = "attributes.category == '' or attributes.category == 'Process' or attributes.category == 'Thread' or attributes.category == 'ThreadGroup' or attributes.category == 'Subprogram' or attributes.category == 'SubprogramGroup' or attributes.category == 'Data' or attributes.category == 'Abstract' or attributes.category == 'ComponentCategory::Process' or attributes.category == 'ComponentCategory::Thread' or attributes.category == 'ComponentCategory::ThreadGroup' or attributes.category == 'ComponentCategory::Subprogram' or attributes.category == 'ComponentCategory::SubprogramGroup' or attributes.category == 'ComponentCategory::Data' or attributes.category == 'ComponentCategory::Abstract' or attributes.category == 'AADL::ComponentCategory::Process' or attributes.category == 'AADL::ComponentCategory::Thread' or attributes.category == 'AADL::ComponentCategory::ThreadGroup' or attributes.category == 'AADL::ComponentCategory::Subprogram' or attributes.category == 'AADL::ComponentCategory::SubprogramGroup' or attributes.category == 'AADL::ComponentCategory::Data' or attributes.category == 'AADL::ComponentCategory::Abstract'";
        constraint { true }
    }

    constraint def InLayerMemberKindRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-129"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Model";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "InLayer (SEI Layered Style) groups architectural components into a Layer without changing their containment tree: its source must be a LogicalComponent, SoftwareElement, or PhysicalElement.";
        attribute predicateExpression = "sourcesOf(inLayer)->forAll(conformsTo(LogicalComponent) or conformsTo(SoftwareElement) or conformsTo(PhysicalElement))";
        constraint { true }
    }

    constraint def LinkRateWithinPortsRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-144"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "PhysicalInterface";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "A link runs no faster than its slower end, so the bit rate of a physical interface is at most the maximum bit rate of each port it joins. A port or a link that states no rate is not judged.";
        attribute predicateExpression = "attributes.bitRateBps == '' or (sourceEnd->forAll(attributes.maximumBitRateBps == '' or attributes.maximumBitRateBps >= subject.attributes.bitRateBps) and targetEnd->forAll(attributes.maximumBitRateBps == '' or attributes.maximumBitRateBps >= subject.attributes.bitRateBps))";
        constraint { true }
    }

    constraint def LinkEndsSameSignalingRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-145"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "PhysicalInterface";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "A physical interface joins two ports that signal the same way: an analog port does not connect to a digital one without a converter between them, which is a part of its own. A port whose type does not say how it signals is not judged.";
        attribute predicateExpression = "(not(sourceEnd->exists(conformsTo(AnalogPort))) or targetEnd->forAll(conformsTo(AnalogPort) or (not(conformsTo(AnalogPort)) and not(conformsTo(DigitalPort)) and not(conformsTo(DiscretePort)) and not(conformsTo(PulsePort)) and not(conformsTo(PowerPort))))) and (not(sourceEnd->exists(conformsTo(DigitalPort))) or targetEnd->forAll(conformsTo(DigitalPort) or (not(conformsTo(AnalogPort)) and not(conformsTo(DigitalPort)) and not(conformsTo(DiscretePort)) and not(conformsTo(PulsePort)) and not(conformsTo(PowerPort))))) and (not(sourceEnd->exists(conformsTo(DiscretePort))) or targetEnd->forAll(conformsTo(DiscretePort) or (not(conformsTo(AnalogPort)) and not(conformsTo(DigitalPort)) and not(conformsTo(DiscretePort)) and not(conformsTo(PulsePort)) and not(conformsTo(PowerPort))))) and (not(sourceEnd->exists(conformsTo(PulsePort))) or targetEnd->forAll(conformsTo(PulsePort) or (not(conformsTo(AnalogPort)) and not(conformsTo(DigitalPort)) and not(conformsTo(DiscretePort)) and not(conformsTo(PulsePort)) and not(conformsTo(PowerPort))))) and (not(sourceEnd->exists(conformsTo(PowerPort))) or targetEnd->forAll(conformsTo(PowerPort) or (not(conformsTo(AnalogPort)) and not(conformsTo(DigitalPort)) and not(conformsTo(DiscretePort)) and not(conformsTo(PulsePort)) and not(conformsTo(PowerPort)))))";
        constraint { true }
    }

    constraint def LinkSignalingMatchesPortsRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-146"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "PhysicalInterface";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "The type of a port already says how it signals, so a physical interface that states a signaling kind states the same one as its ports.";
        attribute predicateExpression = "attributes.signalingKind == '' or ((attributes.signalingKind == 'analog' or not(sourceEnd->exists(conformsTo(AnalogPort)) or targetEnd->exists(conformsTo(AnalogPort)))) and (attributes.signalingKind == 'digital' or not(sourceEnd->exists(conformsTo(DigitalPort)) or targetEnd->exists(conformsTo(DigitalPort)))) and (attributes.signalingKind == 'discrete' or not(sourceEnd->exists(conformsTo(DiscretePort)) or targetEnd->exists(conformsTo(DiscretePort)))) and (attributes.signalingKind == 'pulse' or not(sourceEnd->exists(conformsTo(PulsePort)) or targetEnd->exists(conformsTo(PulsePort)))) and (attributes.signalingKind == 'powerTransfer' or not(sourceEnd->exists(conformsTo(PowerPort)) or targetEnd->exists(conformsTo(PowerPort)))))";
        constraint { true }
    }

    // A field of the carrying DataItem that a DataMapping says nothing of.
    constraint def DataMappingFieldMappedRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-136"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Model";
        attribute evaluator = "dataflow";
        attribute severity = RuleSeverityKind::info;
        attribute rationaleText = "A DataMapping says which field of the carrying data holds which part of the data it carries. A field it says nothing of is on the wire with a meaning the model does not state.";
        attribute predicateExpression = "dataFlowHolds";
        constraint { true }
    }
}
