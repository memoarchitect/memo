package memo_rules_ontology_functional {
    private import ScalarValues::*;
    private import memo_core_consistency_rules::*;
    private import memo_core_enumerations_core::*;
    private import memo_core_elements::*;
    private import memo_artifacts_standards_traceability::EnforcesClause;
    private import memo_artifacts_standards_iec_62366_1::*;
    private import memo_artifacts_standards_iso_13485::*;
    private import memo_artifacts_standards_iec_62304::*;

    constraint def SafetyCriticalFunctionVerifiedRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-040"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::required;
        // To confirm: inferred from the clause scope; confirm.
        attribute appliesTo = "MemoFunction";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "Safety-critical functions (criticality high or catastrophic) must trace to at least one verification case.";
        attribute predicateExpression = "not(criticality == 'high' or criticality == 'catastrophic') or verifiedBy->size() >= 1";
        constraint { true }
    }
    #EnforcesClause dependency from SafetyCriticalFunctionVerifiedRule to iso13485::iso13485Clause7::iso13485Clause7_3::iso13485Clause7_3_6;
    // A flow's step is its own position of a function (`action step :> fn;`), and evidence is scoped to
    // the position: a test of the function, or of another step, does not count for it. So a step whose
    // function is safety-critical needs a verification case of its own. The step reaches its function
    // through the `subsets` edge. A step is written typed (`: SystemFunction :> fn`) or by subsetting alone;
    // both are action usages, and only a step is a subject.
    constraint def SafetyCriticalStepVerifiedRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-091"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "ActionUsage";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "A step of a flow whose function is safety-critical (criticality high or catastrophic) must trace to a verification case of its own; a test of the function or of another step does not cover it.";
        attribute subjectCondition = "downstream(subsets)->exists(conformsTo(MemoFunction))";
        attribute predicateExpression = "not(downstream(subsets)->exists(criticality == 'high' or criticality == 'catastrophic')) or verifiedBy->size() >= 1";
        attribute fix = RuleFixKind::createAndLink;
        constraint { true }
    }
    #EnforcesClause dependency from SafetyCriticalStepVerifiedRule to iso13485::iso13485Clause7::iso13485Clause7_3::iso13485Clause7_3_6;
    constraint def AllocatedToSourceKindRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-063"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Model";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "Allocation runs from a function or a behaviour to where it runs. The source end of AllocatedTo is a part, an action, or a functional exchange (allocated to a component exchange, as ARCADIA allocates one).";
        attribute predicateExpression = "sourcesOf(allocatedTo)->forAll(conformsTo(MemoPart) or construct == 'action' or conformsTo(FunctionalExchange))";
        constraint { true }
    }

    // ─── The functional chain ────────────────────────────────────────────
    //
    // What makes ComponentFunction a definition of its own rather than an enum
    // member on SystemFunction. An enum value cannot change a multiplicity, and
    // "answerable to exactly one component" is the whole content of the concept.

    constraint def ComponentFunctionAllocatedRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-074"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "ComponentFunction";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "A component function is the responsibility of exactly one component, and AllocatedTo is what names it. A component function allocated nowhere is a responsibility nobody has accepted; one allocated twice is a responsibility nobody owns. A system-level responsibility with no single owner is a SystemFunction, which allows that. A definition is a type and is not allocated; its usages are.";
        attribute predicateExpression = "isDefinition == 'true' or allocatedTo->size() == 1";
        constraint { true }
    }
    constraint def FunctionDecomposesIntoFunctionsRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-075"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "MemoFunction";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "The functional chain decomposes functions into functions. A function composed of a component, or owned by one, is confusing allocation with decomposition — the component is named by AllocatedTo, never by Composes. A functional flow and its scenarios are behaviour, not components: a function step inside one is decomposition.";
        attribute predicateExpression = "composes->forAll(conformsTo(MemoFunction) or conformsTo(FunctionalFlow) or conformsTo(FunctionalScenario) or conformsTo(FunctionalStep) or kind == 'ForkNode' or kind == 'JoinNode' or kind == 'DecisionNode' or kind == 'MergeNode')";
        constraint { true }
    }

    // A functional exchange moves something between two functions. This asks
    // that both ends sit in some behaviour: performed by an action or contained
    // in one. It is weaker than "a scenario walks it", which the model cannot
    // tell apart from a function nested in another function.
    //
    // `warning` and `assurance`: a method that models the exchanges first and
    // the scenarios later tailors it.
    constraint def ExchangeEndsInBehaviourRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-104"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "FunctionalExchange";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "Both ends of a functional exchange should be in a behaviour. An exchange with an end that no action performs or contains cannot be reached by walking one.";
        attribute predicateExpression = "sourceEnd->forAll(upstream(performs)->exists(construct == 'action') or upstream(composes)->exists(construct == 'action')) and targetEnd->forAll(upstream(performs)->exists(construct == 'action') or upstream(composes)->exists(construct == 'action'))";
        constraint { true }
    }

    // An item that leaves one part and arrives at another crosses something: an
    // interface, a topic, a bus, a cable. Allocating the exchange to that link is
    // what lets a reader follow an item from source to sink across parts, and
    // account its latency against what carries it. Asked only where both ends are
    // allocated to parts and the parts differ, so an exchange inside one part, or
    // a path not yet allocated, is not judged.
    //
    // `warning` and `assurance`: a method that allocates functions before it
    // designs the links between parts tailors it.
    constraint def CrossPartExchangeCarriedRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-130"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "FunctionalExchange";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "An exchange between functions allocated to different parts crosses a link between those parts, and is allocated to it. With no link named, the item's path from source to sink breaks at this exchange, and nothing carries its latency or integrity budget.";
        attribute subjectCondition = "sourceEnd->exists(allocatedTo->notEmpty()) and targetEnd->exists(allocatedTo->notEmpty()) and not(subject.sourceEnd.allocatedTo->intersects(subject.targetEnd.allocatedTo))";
        attribute predicateExpression = "allocatedTo->notEmpty()";
        constraint { true }
    }
    constraint def FunctionalFlowOwnsItsStepsInScenariosRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-141"; }
        attribute tailoring = RuleTailoringKind::methodology;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "FunctionalStep";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "A functional flow has functional scenarios, and the steps are theirs, as they are at the clinical and operational levels. A functional step owned by the flow itself is on no named path, so an alternate has nothing to differ from.";
        attribute predicateExpression = "not(upstream(composes)->exists(conformsTo(FunctionalFlow))) or upstream(composes)->exists(conformsTo(FunctionalScenario))";
        constraint { true }
    }

    // The data flow (packages/tools/src/model/data-flow.ts): a function says what it
    // operates on through its `in` and `out` item parameters, and an output feeds an
    // input when its type, or a part of it at any depth, is the input's type or a form
    // of it. Links are worked out from the types; a written flow says which output
    // where several could. The rules below read that data flow, and so do CR-ONT-136 (implementation) and
    // CR-ONT-137 (realization).
    //
    // An input that no output feeds.
    constraint def DataInputFedRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-132"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Model";
        attribute evaluator = "dataflow";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "A function takes data in only if something gives it: an output of the same type, or of a type that contains it, or a flow into it. An input nothing feeds is a gap in the data flow, or data from outside the functions modelled.";
        attribute predicateExpression = "dataFlowHolds";
        constraint { true }
    }

    // An input that two or more outputs could feed by type, with no written flow
    // saying which.
    constraint def DataProducerUnambiguousRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-133"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Model";
        attribute evaluator = "dataflow";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "Where two outputs could each feed an input by type, the model does not say which one does. A flow into the input names it.";
        attribute predicateExpression = "dataFlowHolds";
        constraint { true }
    }

    // A link worked out from types between functions on different parts, where no
    // interface or connection joins those parts. CR-ONT-130 asks the same of a
    // written flow, which can be allocated to what carries it.
    constraint def DataCrossPartCarriedRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-134"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Model";
        attribute evaluator = "dataflow";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "A data link worked out between functions on different parts crosses something between those parts. With no interface or connection between them, nothing carries it.";
        attribute predicateExpression = "dataFlowHolds";
        constraint { true }
    }

    // A functional flow orders functions; the data flow says what each needs. A step
    // ordered before the step that gives it its data contradicts it.
    constraint def StepOrderRespectsDataRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-135"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Model";
        attribute evaluator = "dataflow";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "A step cannot run before the data it takes exists. A functional flow that orders a step before the step giving it its data contradicts the data flow.";
        attribute predicateExpression = "dataFlowHolds";
        constraint { true }
    }
}
