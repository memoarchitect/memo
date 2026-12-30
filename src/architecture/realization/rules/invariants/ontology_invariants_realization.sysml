package memo_rules_ontology_realization {
    private import ScalarValues::*;
    private import memo_core_consistency_rules::*;
    private import memo_core_enumerations_core::*;
    private import memo_core_elements::*;
    private import memo_artifacts_standards_traceability::EnforcesClause;
    private import memo_artifacts_standards_iec_62366_1::*;
    private import memo_artifacts_standards_iso_13485::*;
    private import memo_artifacts_standards_iec_62304::*;

    // ─── Deployment and realization ──────────────────────────────────────

    constraint def RuntimeTracesToModuleRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-011"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "SoftwareComponent";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "Every runtime software component traces to what it realizes: a module-view definition (Realizes), or a logical component it realizes (Realized by).";
        attribute predicateExpression = "realizes->size() >= 1 or upstream(realizedBy)->exists(conformsTo(LogicalComponent))";
        attribute fix = RuleFixKind::realizeBy;
        constraint { true }
    }
    // The ontology declares one relation for a logical component and what realizes it:
    // `RealizedBy` in memo_architecture_realization_deployment. The general `#refinement`
    // stays for every other realization, so this rule keeps the logical case to one spelling.
    constraint def LogicalRealizedByAllocationRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-105"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "LogicalComponent";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "A logical component is allocated to the hardware or software that realizes it with RealizedBy, the logical component first. A #refinement dependency from an implementation element to a logical component says the same thing a second way, and the workspace places its ends differently.";
        attribute predicateExpression = "upstream(realizes)->forAll(conformsTo(LogicalComponent))";
        constraint { true }
    }
    constraint def SoftwareElementPlacedRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-110"; }
        attribute tailoring = RuleTailoringKind::methodology;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "SoftwareElement";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "The software architecture is one tree per system: every software part is a part of another software element, up to a root that realizes the system. A software part declared on its own belongs to no system, so nothing reads it as part of the product. Place it under the part it belongs to. A UI element is placed in the user interface's own structure, not here.";
        attribute predicateExpression = "isDefinition == 'true' or construct != 'part' or conformsTo(UIElement) or upstream(composes)->exists(conformsTo(SoftwareElement)) or upstream(realizedBy)->exists(conformsTo(System) or conformsTo(SystemOfSystems))";
        attribute fix = RuleFixKind::placeUnder;
        constraint { true }
    }
    constraint def PhysicalElementPlacedRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-111"; }
        attribute tailoring = RuleTailoringKind::methodology;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "PhysicalElement";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "The hardware architecture is one tree per system: every physical part is a part of another physical element, up to a root that realizes the system. A physical part declared on its own belongs to no system, so nothing reads it as part of the product. Place it under the part it belongs to. A processing node or memory device is placed by deployment, in Realization, not here.";
        attribute predicateExpression = "isDefinition == 'true' or construct != 'part' or conformsTo(ProcessingNode) or conformsTo(MemoryDevice) or upstream(composes)->exists(conformsTo(PhysicalElement)) or upstream(realizedBy)->exists(conformsTo(System) or conformsTo(SystemOfSystems))";
        attribute fix = RuleFixKind::placeUnder;
        constraint { true }
    }
    constraint def LogicalComponentRealizedRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-112"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "LogicalComponent";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "Each logical component is realized by something that is built: a software or physical part names it as what it realizes. A component nothing realizes is a responsibility no implementation carries. A component made of components is realized through them, and each of them is judged.";
        attribute predicateExpression = "isDefinition == 'true' or conformsTo(System) or conformsTo(SystemOfSystems) or conformsTo(VirtualSystem) or downstream(realizedBy)->notEmpty() or downstream(composes)->exists(conformsTo(LogicalComponent))";
        attribute fix = RuleFixKind::realizeBy;
        constraint { true }
    }
    // The other direction of CR-ONT-112: what is built carries a responsibility of the logical
    // architecture. Judged below a tree root (the root realizes the system itself), on parts
    // only: a port is judged with its part. A UI element is the user interface's, not the
    // software tree's.
    constraint def SoftwareElementRealizesRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-117"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "SoftwareElement";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "Each software item below its tree's root realizes a logical component: the architecture shows which part of the design every built item carries. One that realizes nothing is built for no stated reason. A component of a SOUP item is its supplier's structure, not the architecture's, and is not judged.";
        attribute subjectCondition = "isDefinition != 'true' and construct == 'part' and not(conformsTo(UIElement)) and not(conformsTo(SOUPSoftwareModule) and upstream(composes)->exists(conformsTo(SOUPSoftwareModule))) and upstream(composes)->exists(conformsTo(SoftwareElement))";
        attribute predicateExpression = "upstream(realizedBy)->exists(conformsTo(LogicalComponent))";
        attribute fix = RuleFixKind::realizeBy;
        constraint { true }
    }
    #EnforcesClause dependency from SoftwareElementRealizesRule to iec62304::iec62304Clause5::iec62304Clause5_3::iec62304Clause5_3_1;
    constraint def PhysicalElementRealizesRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-118"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "PhysicalElement";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "Each hardware item below its tree's root realizes a logical component: the architecture shows which part of the design every built item carries. One that realizes nothing is built for no stated reason.";
        attribute subjectCondition = "isDefinition != 'true' and construct == 'part' and upstream(composes)->exists(conformsTo(PhysicalElement))";
        attribute predicateExpression = "upstream(realizedBy)->exists(conformsTo(LogicalComponent))";
        attribute fix = RuleFixKind::realizeBy;
        constraint { true }
    }
    constraint def DeploymentUnitDeployedRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-113"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "SoftwareDeploymentUnit";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "Each software deployment unit is deployed on a processing node. A unit deployed nowhere is software the product ships without saying what it runs on.";
        attribute predicateExpression = "isDefinition == 'true' or construct != 'part' or downstream(deployedOn)->notEmpty()";
        attribute fix = RuleFixKind::allocateTo;
        constraint { true }
    }
    constraint def SoftwareModuleBuiltRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-114"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "SoftwareModule";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "Each software module is packaged in a deployment unit, itself or through the module it is part of: packaging a module packages its parts. A module packaged in nothing is code no released unit contains. A component of a SOUP item is judged with the item.";
        attribute subjectCondition = "not(conformsTo(SOUPSoftwareModule) and upstream(composes)->exists(conformsTo(SOUPSoftwareModule)))";
        attribute predicateExpression = "isDefinition == 'true' or construct != 'part' or downstream(packagedIn)->notEmpty() or upstream(composes)->exists(conformsTo(SoftwareModule) and downstream(packagedIn)->notEmpty())";
        attribute fix = RuleFixKind::allocateTo;
        constraint { true }
    }
    constraint def ExecutionPlatformPlacedRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-115"; }
        attribute tailoring = RuleTailoringKind::methodology;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "MemoPart";
        attribute subjectCondition = "conformsTo(ProcessingNode) or conformsTo(MemoryDevice) or conformsTo(RuntimeEnvironment)";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "A processing node or memory device is part of a physical element or contained by one (except a cloud server); a runtime environment runs on a processing node or another runtime environment via RunsOn. One that is neither is execution platform the product never says where it runs.";
        attribute predicateExpression = "isDefinition == 'true' or construct != 'part' or (conformsTo(RuntimeEnvironment) and downstream(runsOn)->exists(conformsTo(RuntimeEnvironment) or conformsTo(ProcessingNode))) or ((conformsTo(ProcessingNode) or conformsTo(MemoryDevice)) and (attributes.nodeKind == 'ProcessingNodeKind::cloudServer' or upstream(composes)->exists(conformsTo(PhysicalElement)) or upstream(containsPart)->exists(conformsTo(PhysicalElement))))";
        attribute fix = RuleFixKind::allocateTo;
        constraint { true }
    }

    // An end-to-end budget is a property of the path one piece of data
    // takes through the data flow, not of an order of functions: a functional
    // flow may include steps that exchange no data, and the same data path can be
    // walked by several functional flows. `endToEndLatencyBudgetMs` on a
    // FunctionalFlow is kept so existing models still read; this reports it so
    // the budget moves to an `EndToEndFlow` that names the data.
    constraint def FunctionalFlowBudgetOnDataPathRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-131"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "FunctionalFlow";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "An end-to-end budget on a functional flow is deprecated. State it as latencyBudgetMs on an EndToEndFlow that names the data whose path it bounds, from the function that first produces it to the one that last consumes it.";
        attribute predicateExpression = "endToEndLatencyBudgetMs == ''";
        constraint { true }
    }

    // ─── AADL execution & binding invariants (SAE AS5506) ────────────────

    constraint def SafetyThreadDeployedOnProcessorRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-124"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "SoftwareThread";
        attribute subjectCondition = "isDefinition != 'true' and construct == 'part' and (attributes.safetyClass == 'SafetyClassKind::B' or attributes.safetyClass == 'SafetyClassKind::C')";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "A safety-critical software thread (IEC 62304 Class B or C) must be bound via RunsOn to a ProcessingNode, directly, through stacked RuntimeEnvironments, or via its owning SoftwareProcess (SAE AS5506 §5.4, §11.3; ISO 14971).";
        attribute predicateExpression = "downstream(runsOn)->exists(conformsTo(ProcessingNode)) or upstream(composes)->exists(conformsTo(SoftwareProcess) and downstream(runsOn)->exists(conformsTo(ProcessingNode)))";
        attribute fix = RuleFixKind::allocateTo;
        constraint { true }
    }
    #EnforcesClause dependency from SafetyThreadDeployedOnProcessorRule to iec62304::iec62304Clause5::iec62304Clause5_3::iec62304Clause5_3_1;

    constraint def RunsOnSourceRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-127"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Model";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "RunsOn specializes AADL Actual_Processor_Binding (SAE AS5506 §11.3): its source must be a SoftwareComponent or RuntimeEnvironment.";
        attribute predicateExpression = "sourcesOf(runsOn)->forAll(conformsTo(SoftwareComponent) or conformsTo(RuntimeEnvironment))";
        constraint { true }
    }

    constraint def RunsOnTargetRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-128"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Model";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "RunsOn specializes AADL Actual_Processor_Binding (SAE AS5506 §11.3): its target must be a RuntimeEnvironment or ProcessingNode.";
        attribute predicateExpression = "targetsOf(runsOn)->forAll(conformsTo(RuntimeEnvironment) or conformsTo(ProcessingNode))";
        constraint { true }
    }

    // An end-to-end budget (EndToEndFlow) that is smaller than the sum of the
    // budgets of the written hops on its data path, where every hop has one.
    constraint def EndToEndBudgetMetByHopsRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-137"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Model";
        attribute evaluator = "dataflow";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "The hops on a data path take their budgets one after another. An end-to-end budget smaller than their sum cannot be met by meeting each.";
        attribute predicateExpression = "dataFlowHolds";
        constraint { true }
    }
}
