package memo_rules_ontology_logical {
    private import ScalarValues::*;
    private import memo_core_consistency_rules::*;
    private import memo_core_enumerations_core::*;
    private import memo_core_elements::*;
    private import memo_artifacts_standards_traceability::EnforcesClause;
    private import memo_artifacts_standards_iec_62366_1::*;
    private import memo_artifacts_standards_iso_13485::*;
    private import memo_artifacts_standards_iec_62304::*;

    constraint def ModelDeclaresSystemRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-084"; }
        // Tailorable, not an invariant: a library or a model that only extends another has no
        // system of its own, and its method says so with a rationale.
        attribute tailoring = RuleTailoringKind::methodology;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Model";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "A model declares at least one System (a part def that specializes System). A workspace is the closure of what is linked to the definition of a System, so a model with only a usage typed by System, or none, has no workspace: nothing can be scoped, and every element is Unassigned.";
        attribute predicateExpression = "allOfKind('System')->exists(isDefinition == 'true')";
        constraint { true }
    }
    // ─── Where systems are declared ─────────────────────────────
    //
    // A model's systems are its products, and a workspace starts at a system's definition. All of
    // them are defined in one package, so one file lists every product and system of systems the
    // model has. A package is declared in exactly one file, so comparing packages compares files.
    // Their usages, subsystems, components and connections stay in the packages that describe them.
    // A System a SystemOfSystems uses as a constituent is exempt: it is released on its own, and a
    // pinned build lays each system's folder from that system's own commit (robot-cell-family), so
    // its definition belongs with the rest of that system.
    // The System and SystemOfSystems extents are compared separately: both kinds specialize
    // LogicalComponent, so neither extent holds the other. A usage carries no `isDefinition`, so
    // the test is `!= 'true'`, never `== 'false'`.
    constraint def SystemDefinitionsInOnePackageRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-106"; }
        attribute tailoring = RuleTailoringKind::methodology;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "System";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "Every System and SystemOfSystems definition of a model is declared in one package, so one file lists the products the model describes. A System that a SystemOfSystems uses as a constituent is the exception: it is developed and released on its own, so its definition stays in its own package with the rest of that system. Usages, subsystems, components and connections stay in the packages that describe them and import that package.";
        attribute predicateExpression = "isDefinition != 'true' or typedUsages->exists(owningType->exists(conformsTo(SystemOfSystems))) or (allOfKind('System')->forAll(isDefinition != 'true' or typedUsages->exists(owningType->exists(conformsTo(SystemOfSystems))) or package == subject.package) and allOfKind('SystemOfSystems')->forAll(isDefinition != 'true' or package == subject.package))";
        constraint { true }
    }
    // A usage typed by the System or SystemOfSystems kind itself states a system the model never
    // defines. It is valid SysML, but no workspace starts at it and nothing else can be typed by it.
    constraint def SystemUsageHasDefinitionRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-107"; }
        attribute tailoring = RuleTailoringKind::methodology;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "System";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "A system is defined before it is used: a part typed by System itself names a product the model never defines, so no workspace starts at it. Declare a part def that specializes System and type the usage by it.";
        attribute predicateExpression = "isDefinition == 'true' or usageType != 'System'";
        constraint { true }
    }
    constraint def SystemOfSystemsUsageHasDefinitionRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-108"; }
        attribute tailoring = RuleTailoringKind::methodology;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "SystemOfSystems";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "A system of systems is defined before it is used: a part typed by SystemOfSystems itself names a system of systems the model never defines, so no workspace starts at it. Declare a part def that specializes SystemOfSystems and type the usage by it.";
        attribute predicateExpression = "isDefinition == 'true' or usageType != 'SystemOfSystems'";
        constraint { true }
    }
    // ─── Use case scope ─────────────────────────────────────────
    //
    // The level of a use case is its declared type (`ClinicalUseCase`, `OperationalUseCase`), and
    // CR-ONT-093 keeps it in agreement with the subject (`hasSubject`). Rule 085 reads the subject
    // for what it says about composition, not for the level. A use case with no subject
    // is judged by no rule on the subject.

    constraint def SosUseCaseIncludesSystemUseCaseRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-085"; }
        attribute tailoring = RuleTailoringKind::methodology;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "UseCase";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "A use case whose subject is a system of systems is made of what its systems do: it includes at least one use case whose subject is a system.";
        attribute predicateExpression = "not(downstream(hasSubject)->exists(conformsTo(SystemOfSystems))) or downstream(includesStep)->exists(downstream(hasSubject)->exists(conformsTo(System)))";
        constraint { true }
    }
    constraint def NestedPartConnectedRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "AR-IBD-001"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        // Internal-block connectivity is a structural-architecture concern, so
        // the subject is the structural component — not every MemoPart. UI
        // elements, captured evidence, and review comments nest in compositions
        // without ever bearing a connector, and judging them produced warnings
        // no modeller could act on. The engine reads this value; narrowing or
        // widening the rule happens here, not in TypeScript.
        attribute appliesTo = "LogicalComponent";
        attribute evaluator = "architecture";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "A structural part nested inside another part should expose at least one modeled interface connector. Passive or intentionally isolated parts may retain this warning with an explicit modelling rationale.";
        attribute predicateExpression = "hasConnectorInComposition";
        // Graph-aware structural rule, evaluated by Memo Architect's rule
        // engine: it lifts port endpoints to their owning part, ignores
        // composition/trace/deployment links, and includes a connected child's
        // containing assemblies. The generic KerML expression evaluator cannot
        // represent that transitive containment query.
        constraint { true }
    }
    constraint def BoundaryCrossingDelegatesThroughPortRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "AR-IBD-002"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "LogicalComponent";
        attribute evaluator = "architecture";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "A connector between a part nested inside a container and a part outside that container should cross the container boundary through a delegate port and a `bind` connector rather than piercing the container directly.";
        attribute predicateExpression = "boundaryCrossingDelegatesThroughPort";
        constraint { true }
    }
    constraint def PerformsPerformerKindRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-068"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Model";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "What performs a function is what carries it out: a component, an actor, or an action made of it. A state, a behavior tree and a tree node only say when it runs, which is InvokesFunction: write `entry`, `do` or `exit` in the state, or connect the tree leaf to the function.";
        attribute predicateExpression = "sourcesOf(performs)->forAll(conformsTo(MemoPart) or (construct == 'action' and not(conformsTo(BehaviorTree) or conformsTo(BehaviorTreeNode))) or construct == 'verification')";
        constraint { true }
    }
    constraint def LogicalComponentPlacedRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-109"; }
        attribute tailoring = RuleTailoringKind::methodology;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "LogicalComponent";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "The logical architecture is one tree: every logical component is a part of a system or of another logical component, up to the system. A component declared on its own belongs to no system, so nothing reads it as part of the architecture. Place it under the part it belongs to.";
        attribute predicateExpression = "isDefinition == 'true' or conformsTo(System) or conformsTo(SystemOfSystems) or conformsTo(VirtualSystem) or upstream(composes)->exists(conformsTo(LogicalComponent))";
        attribute fix = RuleFixKind::placeUnder;
        constraint { true }
    }
    // Containment read from the part held, so the finding is on what has to move. A system of
    // systems holds systems; nothing else holds a system or a system of systems, though both are
    // logical components and CR-ONT-078 lets a logical component hold logical components. A
    // reference holds nothing: a virtual system names its systems by `ref part`, which leaves
    // each system where it is.
    // A variant is not held: it is one choice of what its variation is (a surgical platform's
    // laparoscopic tower or robot), so a variation's variants are left alone.
    constraint def SystemHeldBySystemOfSystemsRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-121"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "LogicalComponent";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "A system, a system of systems or a virtual system is held only by a system of systems. A component that holds a system makes the system a part of the component, the wrong way round. A reference (a virtual system's `ref part`) holds nothing, so it is left alone.";
        attribute subjectCondition = "conformsTo(System) or conformsTo(SystemOfSystems) or conformsTo(VirtualSystem)";
        attribute predicateExpression = "isReference == 'true' or owningType->forAll(isVariation == 'true' or not(conformsTo(LogicalComponent)) or conformsTo(SystemOfSystems))";
        attribute fix = RuleFixKind::placeUnder;
        constraint { true }
    }
    // What a virtual system holds, read from the part held as CR-ONT-121 is: references to
    // systems and other virtual systems, never a part of its own. A system it owned would be
    // taken out of the structure it belongs to, and a component in it belongs to no system that
    // is built. Ports are not parts, so a port its systems share at its boundary is left alone.
    constraint def VirtualSystemHoldsSystemsRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-123"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "MemoPart";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "A virtual system names systems and other virtual systems by reference (`ref part`), and owns no part. Each system keeps its one place in the structure; a subsystem or component belongs to one of the systems, not to the group.";
        attribute predicateExpression = "isDefinition == 'true' or owningType->forAll(not(conformsTo(VirtualSystem))) or (isReference == 'true' and (conformsTo(System) or conformsTo(VirtualSystem)))";
        attribute fix = RuleFixKind::placeUnder;
        constraint { true }
    }
    constraint def LogicalContainsLogicalRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-078"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "LogicalComponent";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "The logical hierarchy decomposes into logical components, their states and behavior trees, and isolation or fault-containment boundaries. A logical component containing a software module or a physical part is realization — the implementation element refines the logical one, it is not part of it.";
        attribute predicateExpression = "downstream(composes)->forAll(construct == 'port' or construct == 'package' or construct == 'state' or conformsTo(LogicalComponent) or conformsTo(BehaviorTree) or conformsTo(BehaviorTreeNode) or conformsTo(IsolationBoundary) or conformsTo(FaultContainmentRegion))";
        constraint { true }
    }
    constraint def NestedSystemViewHasOnePartRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-150"; }
        attribute tailoring = RuleTailoringKind::methodology;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "MemoNestedSystemView";
        attribute evaluator = "views";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "A nested system view opens one system or part level by level. A view linked to no part has no top level to open, so it draws nothing.";
        attribute predicateExpression = "linkedToOnePart";
        constraint { true }
    }

    constraint def BehaviorTreeViewHasOneTreeRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-151"; }
        attribute tailoring = RuleTailoringKind::methodology;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "MemoBehaviorTreeView";
        attribute evaluator = "views";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "A behavior tree view draws one tree from its root. A view linked to no tree has no root to start from, so it draws nothing.";
        attribute predicateExpression = "linkedToOneBehaviorTree";
        constraint { true }
    }
    constraint def InternalSystemActivityPerformsAFunctionRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-096"; }
        attribute tailoring = RuleTailoringKind::methodology;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "ScenarioStep";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "An activity that a system built by this organisation performs reaches level 3 by performing what carries it out: a functional flow, or one system function when one is enough. An external system, a competitor's or a legacy platform, has no level 3 here and is not asked.";
        attribute predicateExpression = "not(upstream(performs)->exists((conformsTo(System) or conformsTo(SystemOfSystems)) and attributes.origin != 'SystemOriginKind::external')) or downstream(performs)->exists(conformsTo(SystemFunction) or conformsTo(FunctionalFlow))";
        constraint { true }
    }

    constraint def InvokesFunctionSourceRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-142"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Model";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "A function is invoked by a state, or by an action or condition node of a behavior tree. A component does not invoke its function, it performs it, and a control or decorator node only decides which of its children runs.";
        attribute predicateExpression = "sourcesOf(invokesFunction)->forAll(construct == 'state' or conformsTo(BehaviorTreeActionNode) or conformsTo(BehaviorTreeConditionNode))";
        constraint { true }
    }

    // `downstream` reaches every level below, so the nodes directly inside are the ones
    // `composes` joins to the subject that have it above them.
    // A project definition may leave its children to its usages, and a usage of one may have
    // them from its definition, so neither is asked for a child; each may still have too many.
    constraint def BehaviorTreeChildrenRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-143"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "MemoAction";
        attribute subjectCondition = "conformsTo(BehaviorTree) or conformsTo(BehaviorTreeNode)";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "A behavior tree has one root node, a control node has one child or more, and a decorator has exactly one. An action, a condition and a subtree node have none.";
        attribute predicateExpression = "(conformsTo(BehaviorTreeControlNode) and ((isDefinition == 'true' or attributes.usageType != kind) or downstream(composes)->exists(conformsTo(BehaviorTreeNode)))) or ((conformsTo(BehaviorTree) or conformsTo(BehaviorTreeDecoratorNode)) and (composes->select(conformsTo(BehaviorTreeNode) and upstream(composes)->exists(id == subject.id))->size() == 1 or ((isDefinition == 'true' or attributes.usageType != kind) and composes->select(conformsTo(BehaviorTreeNode) and upstream(composes)->exists(id == subject.id))->isEmpty()))) or ((conformsTo(BehaviorTreeActionNode) or conformsTo(BehaviorTreeConditionNode) or conformsTo(BehaviorTreeSubTree)) and not(downstream(composes)->exists(conformsTo(BehaviorTreeNode))))";
        constraint { true }
    }
}
