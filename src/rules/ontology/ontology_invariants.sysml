// Ontology conformance invariants. Same native pattern as memo_rules_closure:
// `constraint def` bodies with declarative rule metadata
// (`predicateExpression`) evaluated by the external constraint engine.
// Structural invariants (endpoint existence, cycle freedom) are expressed over
// the typed relations — typed references make them checkable.
//
// Operational levels (CR-ONT-093..103). A use case and a workflow are each
// declared at a level by their type: `ClinicalUseCase` and `ClinicalWorkflow`
// are level 1 (clinical, no product, no likelihood, success probability or cost), `OperationalUseCase` and
// `OperationalWorkflow` level 2 (one variant of a platform, which carries
// those numbers). 093 keeps a use case's type and subject in agreement, 103 a
// workflow's type and the use case it `realizesUseCase`, 139 the type of a scenario
// and of a step with what holds it. The level of a step is
// the type of the workflow it sits in, reached from the step by `composes` (a
// step nested in a scenario) or through the scenario that `performs` it (a step
// declared once and used in several); a step outside any workflow has no level
// and is judged by no level rule. Each rule reads a type and the `performs` and
// `realizes` edges the builder already produces. Rule 101, that every variant
// of a `TradeStudy` refines every step compared, reads the study's `hasSubject`
// edges: its subject is the alternatives it analyses. The one-currency rule
// (098) counts the project's `CurrencyUnit` declarations: a unit declared at
// package level is built as a model element, as ISQ and SI declare theirs.
package memo_rules_ontology {
    private import ScalarValues::*;

    private import memo_core_consistency_rules::*;
    private import memo_core_enumerations::*;

    private import memo_core_common::*;
    private import memo_artifacts_standards_traceability::EnforcesClause;
    private import memo_artifacts_standards_iec_62366_1::*;
    private import memo_artifacts_standards_iso_13485::*;
    private import memo_artifacts_standards_iec_62304::*;
    // ─── Structure ───────────────────────────────────────────────────────

    constraint def ContainmentAcyclicRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-001"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Model";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "Containment/composition relations (Composes) must form no cycles.";
        attribute predicateExpression = "acyclic(composes)";
        constraint { true }
    }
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
    // ─── Release selections ────────────────────────────────────
    //
    // A release record selects features (`#SelectsFeature`), and through them the variants that realize
    // them (`#RealizesFeature`, variant to feature). The rules read a record's selection by navigation;
    // `selectRelease` (memo-tools `model/variability.ts`) is the same join in code and a test holds the
    // two equal. `upstream` / `downstream` are transitive and directed; the bare relation name is one
    // hop in both directions, which is what the symmetric `excludesFeature` needs (a transitive reading
    // would make A and C exclusive because each excludes B).

    constraint def ReleaseSelectsProposedVariantRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-088"; }
        attribute tailoring = RuleTailoringKind::methodology;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "ReleaseRecord";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "An approved or released record contains what it selects. A feature whose variant is still proposed has no approved design behind it, so a record that has passed approval cannot select it. A record with no status, or one still being drafted, is not judged.";
        attribute predicateExpression = "not(attributes.status == 'ElementStatusKind::approved' or attributes.status == 'ElementStatusKind::released') or downstream(selectsFeature)->forAll(upstream(realizesFeature)->forAll(attributes.status != 'ElementStatusKind::proposed'))";
        constraint { true }
    }
    constraint def ReleaseSelectionConsistentRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-089"; }
        // An invariant: requires and excludes are the family's own declarations, and a selection that
        // breaks them contradicts the model, whatever the record's status.
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "ReleaseRecord";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "A record selects a set of features that satisfies the family's rules: every feature a selected feature requires is selected too, and no two selected features exclude each other.";
        attribute predicateExpression = "downstream(selectsFeature)->forAll(downstream(requiresFeature)->forAll(upstream(selectsFeature)->exists(id == subject.id)) and excludesFeature->forAll(upstream(selectsFeature)->forAll(id != subject.id)))";
        constraint { true }
    }
    // Every variation point of the item a record is a release of is resolved to ONE variant, and no
    // variation point anywhere has two. Two halves, one rule:
    //   at most one  -- any record, any status: a record that selects the features of two variants
    //                   of one point describes no product. Needs no item.
    //   exactly one  -- an approved or released record that is `#ReleaseOf` an item: each variation
    //                   point the item owns (`composes`, transitive, so an SoS record judges the
    //                   points of the SoS and each system record those of its own system; ownership
    //                   does not cross typing) has one selected variant. A draft is allowed to be
    //                   unfinished, as in CR-ONT-088.
    // Not asked of the exactly-one half: a point none of whose variants realizes a feature (a
    // release can neither select nor drop its variants, so it cannot resolve it), a point owned by
    // a variant the record does not select (it is not in the product), and a record with no
    // `#ReleaseOf` (no item to judge, a limit; the at-most-one half still runs).
    // `selectRelease` (memo-tools `model/variability.ts`) is the same definition in code and a test
    // holds the two equal. Limit: `variant` is followed transitively, so a variant that is itself a
    // variation point counts its own variants against its parent's.
    constraint def ReleaseSelectsOneVariantRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-090"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "ReleaseRecord";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "A variation point is one choice. A record that selects the features of two of its variants builds both, and an approved or released record of an item that selects none of a variation point's variants builds neither, so it describes no single product.";
        attribute predicateExpression = "downstream(selectsFeature)->forAll(upstream(realizesFeature)->forAll(upstream(variant)->forAll(downstream(variant)->select(downstream(realizesFeature)->exists(upstream(selectsFeature)->exists(id == subject.id)))->size() <= 1))) and (not(attributes.status == 'ElementStatusKind::approved' or attributes.status == 'ElementStatusKind::released') or downstream(releaseOf)->forAll(downstream(composes)->select(attributes.isVariation == 'true')->forAll(not(downstream(variant)->exists(downstream(realizesFeature)->notEmpty())) or upstream(composes)->exists(upstream(variant)->notEmpty() and downstream(realizesFeature)->notEmpty() and not(downstream(realizesFeature)->exists(upstream(selectsFeature)->exists(id == subject.id)))) or downstream(variant)->select(downstream(realizesFeature)->exists(upstream(selectsFeature)->exists(id == subject.id)))->size() == 1)))";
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

    // ─── Direction is written on the ports, and an exchange has to agree with them ──
    //
    // A port says `in` or `out` (or `inout`), and a `~` conjugates it. That is
    // the only place direction is written. These two rules check the exchange
    // against its ports, so a contradiction cannot be written. Both judge only
    // ends that are ports with a stated direction; a port that says none is not
    // judged.
    constraint def BindingEndsAgreeInDirectionRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "AR-EXCH-001"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "MemoPort";
        attribute evaluator = "architecture";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "A binding makes its two ports one connection point, so they have the direction between them: a boundary port bound to a port of a nested part passes the same direction through. A binding of an in port to an out port joins things that cannot be the same point.";
        attribute predicateExpression = "bindEndsAgreeInDirection";
        // The generic expression evaluator reads a port's attributes, not its stated direction and
        // conjugation, so a function computes the predicate (as for AR-IBD-001).
        constraint { true }
    }
    constraint def ExchangeLeavesOutEntersInRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "AR-EXCH-002"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "MemoPort";
        attribute evaluator = "architecture";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "An interface or a flow between two ports carries its content from the one to the other, so it leaves a port that sends (out or inout) and enters one that receives (in or inout). An exchange that leaves an in port or enters an out port contradicts the ports it joins.";
        attribute predicateExpression = "exchangeLeavesOutEntersIn";
        constraint { true }
    }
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

    // ─── Assurance coverage ──────────────────────────────────────────────

    // A hazard is analysed for a design: through the trace links (`isTrace`), in either direction,
    // it reaches a function or a part of one of the system's trees, by a risk control implemented
    // there, a requirement satisfied there, a failure mode of a part. Being scoped to a system
    // (`ScopedTo`) says which system's analysis it is in, not what in the design it concerns, so it
    // does not count. No standard clause is recorded: ISO 14971's subclause was not confirmed
    // against the standard's text.
    constraint def HazardReachesSystemRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-120"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Hazard";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "A hazard is tied through its trace links (such as HazardArisesIn, Causes, HasFailureMode, or Mitigates) to a function, operational activity/scenario, or part — not directly to a system. MEMO follows the transitive graph from the function or activity to its system.";
        attribute predicateExpression = "traced()->exists(conformsTo(MemoFunction) or conformsTo(ScenarioStep) or conformsTo(Scenario) or conformsTo(Workflow) or conformsTo(LogicalComponent) or conformsTo(SoftwareElement) or conformsTo(PhysicalElement))";
        constraint { true }
    }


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
    constraint def CriticalTaskValidatedRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-041"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::required;
        // To confirm: inferred from the clause scope; the FDA human-factors
        // guidance it also cites is not in the library yet. The criticality
        // test lives in the predicate alone, so catastrophic tasks are in
        // scope. `testedByUsability` is the relation the human-factors package
        // declares for exactly this link.
        attribute appliesTo = "ScenarioStep";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "Critical tasks (criticality high or catastrophic) must trace to usability validation (FDA HF guidance; IEC 62366-1 summative evaluation).";
        attribute predicateExpression = "not(criticality == 'high' or criticality == 'catastrophic') or testedByUsability->size() >= 1 or validates->size() >= 1";
        constraint { true }
    }
    #EnforcesClause dependency from CriticalTaskValidatedRule to iec62366_1::iec62366_1Clause5::iec62366_1Clause5_9;
    constraint def UseErrorTracesToHazardRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-042"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::required;
        // To confirm: inferred from the clause scope; confirm.
        attribute appliesTo = "UseError";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "Safety-relevant use errors (severity serious or worse) must trace to a hazard.";
        attribute predicateExpression = "not(severity == 'serious' or severity == 'critical' or severity == 'catastrophic') or causes->size() >= 1 or tracesRisk->size() >= 1";
        constraint { true }
    }
    #EnforcesClause dependency from UseErrorTracesToHazardRule to iec62366_1::iec62366_1Clause5::iec62366_1Clause5_3;
    // ─── Relation end conformance ─────────────────────────────
    //
    // These rules carry the constraints on `connection def` ends that a type
    // cannot state: KerML forbids a port or a behaviour from specializing a
    // part-based type, so a `MemoPart`-typed end would force every endpoint to
    // be a part. See the note on metaclass-neutral ends in
    // memo_core_relationships.
    //
    // Each rule states its end's constraint, in the one vocabulary that spans
    // the metaclasses:
    //
    // * `conformsTo(Base)` — SysML specialization against a MEMO base. This
    // works within a metaclass. * `construct == 'action' | 'port' | 'state' |
    // …` — the SysML METACLASS. No MEMO base can say this, because the bases
    // are per-metaclass by construction; a type-based end could only ever admit
    // one of them.
    //
    // Subject scope is `Model`, following CR-ONT-001: a statement about the ends
    // of a relation quantifies over its LINKS, not over elements of one kind, so
    // no per-element subject can reach it. The cost is that a violation names
    // the rule and not the offending link; the rationale text names the relation
    // and the admissible types so the report is still actionable.

    constraint def SatisfiedBySourceKindRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-060"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Model";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "Only a requirement or a need is satisfied by something. The source end of SatisfiedBy must conform to MemoRequirementElement.";
        attribute predicateExpression = "sourcesOf(satisfiedBy)->forAll(conformsTo(MemoRequirementElement))";
        constraint { true }
    }
    constraint def SatisfiedByTargetKindRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-061"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Model";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "A requirement is satisfied by a designed part, a behaviour, or a port. Never by another requirement or by a document.";
        attribute predicateExpression = "targetsOf(satisfiedBy)->forAll(conformsTo(MemoPart) or construct == 'action' or construct == 'port')";
        constraint { true }
    }
    constraint def VerifiedByTargetKindRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-062"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Model";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "A verification case verifies a requirement, a risk control, an architecture element, a behaviour, or a port — something a test can be run against. Not a view, not an evidence record.";
        attribute predicateExpression = "sourcesOf(verifiedBy)->forAll(conformsTo(MemoPart) or construct == 'requirement' or construct == 'action' or construct == 'port')";
        constraint { true }
    }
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
    constraint def AllocatedToTargetKindRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-064"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Model";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "A function is allocated to a part — including a system or actor — as ARCADIA System Analysis requires; a functional exchange is allocated to the interface that carries it: a component exchange, as ARCADIA allocates one, or an implementation interface such as a ROS topic, which carries one hop of a signal's path.";
        attribute predicateExpression = "targetsOf(allocatedTo)->forAll(conformsTo(MemoPart) or conformsTo(MemoInterface))";
        constraint { true }
    }
    constraint def ComposesParentKindRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-065"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Model";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "A whole in a decomposition is a part, a behaviour, a state machine, a use case with what belongs to it alone, or an item made of items, as data is made of its parts. A requirement does not compose anything.";
        attribute predicateExpression = "sourcesOf(composes)->forAll(conformsTo(MemoPart) or construct == 'action' or construct == 'state' or construct == 'item' or construct == 'use case')";
        constraint { true }
    }
    constraint def ComposesChildKindRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-066"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Model";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "A part in a decomposition is a part, a behaviour, a state, a port, or an item — a component owns its ports, a workflow owns its steps, and data owns its parts.";
        attribute predicateExpression = "targetsOf(composes)->forAll(conformsTo(MemoPart) or construct == 'action' or construct == 'state' or construct == 'port' or construct == 'item')";
        constraint { true }
    }
    constraint def PrecedesEndKindRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-067"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Model";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "Precedence orders things that happen: parts or behaviours, at both ends.";
        attribute predicateExpression = "sourcesOf(precedes)->forAll(conformsTo(MemoPart) or construct == 'action') and targetsOf(precedes)->forAll(conformsTo(MemoPart) or construct == 'action')";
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
    constraint def BindsToInterfaceEndKindRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-070"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Model";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "A port binds to an interface. The bound end is an interface definition, which the former InterfaceElement-typed end could not hold at all — Interface specializes MemoInterface, an interface def, not a part.";
        attribute predicateExpression = "sourcesOf(bindsToInterface)->forAll(conformsTo(InterfaceElement) or construct == 'port') and targetsOf(bindsToInterface)->forAll(conformsTo(InterfaceElement) or construct == 'interface' or construct == 'port')";
        constraint { true }
    }
    constraint def CrossesTrustBoundaryEndKindRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-071"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Model";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "A boundary is a boundary element or a port; what crosses it is an asset, an item, or an exchange: an interface or a flow.";
        attribute predicateExpression = "sourcesOf(crossesTrustBoundary)->forAll(conformsTo(InterfaceElement) or construct == 'port') and targetsOf(crossesTrustBoundary)->forAll(conformsTo(MemoPart) or construct == 'item' or construct == 'interface' or construct == 'flow')";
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

    // The data flow (packages/tools/src/model/data-flow.ts): a function says what it
    // operates on through its `in` and `out` item parameters, and an output feeds an
    // input when its type, or a part of it at any depth, is the input's type or a form
    // of it. Links are worked out from the types; a written flow says which output
    // where several could. The six rules below read that data flow.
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

    // The predicate here named three features that do not exist — `variantKind`,
    // `baseScenario`, `variationPoint` — so it could never fail, and a rule that
    // cannot fail is coverage on paper only. `baseScenario` is the one the
    // scenario def deliberately refused: "a nominal/alternate pair are scenarios
    // of the same workflow, distinguished by scenarioKind — no baseScenario
    // back-ref". The base of an alternate IS the nominal scenario of its
    // workflow, so the rule asks the containment that already expresses it.
    constraint def AlternateScenarioHasBaseRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-043"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Scenario";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "An alternate scenario is a variation of a nominal path, so it belongs to a workflow that has one. An alternate with no nominal sibling is either a workflow with no happy path or a scenario filed under the wrong parent.";
        // A nominal scenario usually says nothing: `nominal` is the default on
        // the definition, and a default is not written onto every usage. So the
        // sibling test is "not alternate", and `conformsTo` keeps it from being
        // satisfied by an ordinary step of the same workflow.
        //
        // The base may be found three ways, and the workflow sibling is only
        // the first. A use case is what a main scenario and its extensions
        // vary from, so an alternate realizing a use case that a nominal
        // scenario also realizes has its base, whichever workflow holds each
        // (gpca-pump files its alarm responses in a workflow of their own). A
        // scenario with no workflow at all has its package as its parent, so
        // its siblings are the package's other workflow-less scenarios.
        attribute predicateExpression = "not(scenarioKind == 'alternate') or composes.composes->exists(conformsTo(Scenario) and scenarioKind != 'alternate') or downstream(realizes).realizes->exists(conformsTo(Scenario) and scenarioKind != 'alternate') or (upstream(composes)->isEmpty() and allOfKind('Scenario')->exists(package == subject.package and scenarioKind != 'alternate' and upstream(composes)->isEmpty()))";
        constraint { true }
    }

    // ─── Assurance-trace warnings ────────────────────────────────────────
    // A WARNING, not an error: it describes a trace graph that is suspicious
    // rather than invalid, and a regulated model has legitimate exceptions. It
    // reads `upstream` / `downstream` because the bare relation name is
    // bidirectional.
    //
    // A trace is not redundant when one element satisfies both a requirement
    // and one derived from it: a `derive` does not make its source satisfied,
    // and a response-time requirement derived from "select a drug from the
    // library" says nothing about whether the selector lets you select one.

    constraint def DerivationGapRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-080"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "MemoRequirementElement";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "A requirement that others derive from should itself be justified. If nothing is upstream of it and it is not a stakeholder need, the derivation chain dead-ends at an unexplained requirement — the gap an assessor asks about first. Needs are the legitimate roots, so they are exempt by type rather than by convention.";
        attribute predicateExpression = "downstream(derivesFrom)->isEmpty() or upstream(derivesFrom)->notEmpty() or conformsTo(MemoNeed)";
        constraint { true }
    }

    // ─── Causes ─────────────────────────────────────────────────────────
    //
    // Causes' ends are untyped because its CauseKind spans parts and items
    // (memo_fmea.sysml). These carry what the types cannot.

    constraint def CausesCauseKindRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-082"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Model";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "A cause is a risk-chain element (a failure mode, failure cause, hazard cause or fault-tree event) or a part that originates one (a component, a use error), never a clinical Benefit. A requirement or a behaviour causes nothing.";
        attribute predicateExpression = "sourcesOf(causes)->forAll(conformsTo(RiskItem) or (conformsTo(MemoPart) and not(conformsTo(Benefit))))";
        constraint { true }
    }
    constraint def CausesEffectKindRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-083"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Model";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "An effect is a link in a risk chain, or the fault-tree event a component originates. Not a component, not a requirement.";
        attribute predicateExpression = "targetsOf(causes)->forAll(conformsTo(RiskItem) or conformsTo(FaultTreeNode))";
        constraint { true }
    }

    // ─── Views and viewpoints ───────────────────────────────────────────

    // ISO 42010 conformance is many-to-many, but never empty: `MemoView.viewpointDefinition` is `[1..*]`. A view
    // that traces to a viewpoint is filed under it in Architect; one that traces to none has nowhere to be found.
    constraint def ViewTracesToViewpointRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-092"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "MemoView";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "Every view traces to at least one viewpoint (ISO/IEC/IEEE 42010): the viewpoint says what the view is for and who reads it. A view with none cannot be filed under a viewpoint, so Architect lists it as uncategorised.";
        attribute predicateExpression = "attributes.viewpointDefinition != ''";
        constraint { true }

    }

    // ─── A block diagram belongs to one part ─────────────────────────────
    //
    // The link is `subjectElement` on the view, and it names one part: for a
    // block definition diagram the root of the tree, for an internal block
    // diagram the part whose inside is shown. The other parts drawn are what
    // the view exposes and are not linked one by one. A part beside it, such as
    // an external system at the boundary, is drawn the same way and is not a
    // second link. A view that states none and exposes one part, with or without
    // that part's contents, is linked to that part. A part is a usage or a
    // definition. A package is not a link: what it holds changes, and a reader
    // who opens the part cannot find the diagram. Each of these rules judges the views whose closest notation
    // is its `appliesTo`, so a parametric view is judged by neither.
    constraint def InternalBlockViewHasOnePartRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-147"; }
        attribute tailoring = RuleTailoringKind::methodology;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "MemoInternalBlockView";
        attribute evaluator = "views";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "An internal block diagram shows the inside of one part. A diagram linked to no part floats: nobody who opens the part finds it.";
        attribute predicateExpression = "linkedToOnePart";
        constraint { true }
    }
    constraint def BlockDefinitionViewHasOnePartRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-148"; }
        attribute tailoring = RuleTailoringKind::methodology;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "MemoBlockDefinitionView";
        attribute evaluator = "views";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "A block definition diagram shows what one part is made of. A diagram linked to no part floats: nobody who opens the part finds it. A tree of functions is a functional tree view.";
        attribute predicateExpression = "linkedToOnePart";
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

    // ─── A part is declared once ─────────────────────────────────────────
    //
    // Two parts with one name and one type are the same part declared twice
    // when they sit in the same whole, or when one of them sits in none. They
    // are not when both are usages of one definition the model declares, when a
    // relationship joins them (a component and what realizes it), or when each
    // sits in a whole of its own (a fan in each of two cabinets).
    constraint def PartIsDeclaredOnceRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-149"; }
        attribute tailoring = RuleTailoringKind::methodology;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "MemoPart";
        attribute evaluator = "parts";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "A part is declared once and used where it is needed. A second declaration of the same part takes its own connections, allocations and requirements, so each of the two is incomplete and they drift apart. Use the first one, or give both a shared definition.";
        attribute predicateExpression = "declaredOnce";
        constraint { true }
    }

    // ─── Operational levels (see the header) ─────────────────────────────

    constraint def UseCaseSubjectIsAtALevelRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-093"; }
        attribute tailoring = RuleTailoringKind::methodology;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "UseCase";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "A use case is declared at a level, and its subject agrees: a clinical use case has an operational entity (the care team, the setting) as its subject, an operational use case a system or a system of systems. A use case of neither type does not say whether it may name a product or carry a number, and a subject of the other level makes the declared type false.";
        attribute predicateExpression = "(conformsTo(ClinicalUseCase) and downstream(hasSubject)->forAll(conformsTo(OperationalEntity))) or (conformsTo(OperationalUseCase) and downstream(hasSubject)->forAll(conformsTo(System) or conformsTo(SystemOfSystems)))";
        constraint { true }
    }
    constraint def LevelOneStepCarriesNoSuccessProbabilityRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-094"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "ScenarioStep";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "How likely a step is to succeed depends on the system it is done with, so a step of a level-1 workflow carries no success probability; it is set on the level-2 activity that refines it. A level-1 step may state its typical time and difficulty: those describe the work, and only the level-2 values are rolled up.";
        attribute predicateExpression = "attributes.plannedSuccessProbability == '' or not((upstream(composes)->exists(conformsTo(ClinicalWorkflow)) or upstream(performs)->exists(upstream(composes)->exists(conformsTo(ClinicalWorkflow))) or upstream(composes)->exists(upstream(performs)->exists(upstream(composes)->exists(conformsTo(ClinicalWorkflow)))) or upstream(variant)->exists(upstream(composes)->exists(conformsTo(ClinicalWorkflow)) or upstream(performs)->exists(upstream(composes)->exists(conformsTo(ClinicalWorkflow))) or upstream(composes)->exists(upstream(performs)->exists(upstream(composes)->exists(conformsTo(ClinicalWorkflow)))))))";
        constraint { true }
    }
    constraint def RealizerOfLevelOneStepIsLevelTwoRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-095"; }
        attribute tailoring = RuleTailoringKind::methodology;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "ScenarioStep";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "Whatever refines a level-1 step is itself at level 2: a level-1 step refined by another level-1 step, or by an activity of no workflow at all, skips the level that names the variant.";
        attribute predicateExpression = "not(downstream(realizes)->exists((upstream(composes)->exists(conformsTo(ClinicalWorkflow)) or upstream(performs)->exists(upstream(composes)->exists(conformsTo(ClinicalWorkflow))) or upstream(composes)->exists(upstream(performs)->exists(upstream(composes)->exists(conformsTo(ClinicalWorkflow)))) or upstream(variant)->exists(upstream(composes)->exists(conformsTo(ClinicalWorkflow)) or upstream(performs)->exists(upstream(composes)->exists(conformsTo(ClinicalWorkflow))) or upstream(composes)->exists(upstream(performs)->exists(upstream(composes)->exists(conformsTo(ClinicalWorkflow)))))))) or (upstream(composes)->exists(conformsTo(OperationalWorkflow)) or upstream(performs)->exists(upstream(composes)->exists(conformsTo(OperationalWorkflow))) or upstream(composes)->exists(upstream(performs)->exists(upstream(composes)->exists(conformsTo(OperationalWorkflow)))) or upstream(variant)->exists(upstream(composes)->exists(conformsTo(OperationalWorkflow)) or upstream(performs)->exists(upstream(composes)->exists(conformsTo(OperationalWorkflow))) or upstream(composes)->exists(upstream(performs)->exists(upstream(composes)->exists(conformsTo(OperationalWorkflow))))))";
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
    constraint def FunctionIsNotPerformedFromLevelOneRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-097"; }
        attribute tailoring = RuleTailoringKind::methodology;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "MemoAction";
        attribute subjectCondition = "conformsTo(SystemFunction) or conformsTo(FunctionalFlow)";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "A system function or a functional flow is performed from a level-2 activity or from a step of a functional flow, never from a level-1 step: level 1 names no product, and a function is what a product does.";
        attribute predicateExpression = "upstream(performs)->forAll(not(conformsTo(ScenarioStep) and (upstream(composes)->exists(conformsTo(ClinicalWorkflow)) or upstream(performs)->exists(upstream(composes)->exists(conformsTo(ClinicalWorkflow))) or upstream(composes)->exists(upstream(performs)->exists(upstream(composes)->exists(conformsTo(ClinicalWorkflow)))) or upstream(variant)->exists(upstream(composes)->exists(conformsTo(ClinicalWorkflow)) or upstream(performs)->exists(upstream(composes)->exists(conformsTo(ClinicalWorkflow))) or upstream(composes)->exists(upstream(performs)->exists(upstream(composes)->exists(conformsTo(ClinicalWorkflow))))))))";
        constraint { true }
    }
    constraint def ProjectDeclaresOneCurrencyRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-098"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Model";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "A project states every amount in one currency, declared once as a currency unit. No conversion between currencies is modelled, so two currency units make every sum across them meaningless.";
        attribute predicateExpression = "allOfKind('CurrencyUnit')->size() <= 1";
        constraint { true }
    }
    constraint def LevelOneScenarioCarriesNoLikelihoodRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-099"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Scenario";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "How likely a path is differs by platform (a robot and a laparoscopic tower do not convert to open at the same rate), so a scenario of a level-1 workflow carries no likelihood; it is set on the level-2 scenario of each variant.";
        attribute predicateExpression = "attributes.likelihood == '' or not(upstream(composes)->exists(conformsTo(ClinicalWorkflow)))";
        constraint { true }
    }
    constraint def LevelOneWorkflowCarriesNoCostRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-100"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Workflow";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "What a procedure costs apart from its activities (set-up, capital per case) depends on the platform, so a level-1 workflow carries no per-procedure cost; it is set on the workflow of each level-2 variant.";
        attribute predicateExpression = "attributes.perProcedureCost == '' or not(conformsTo(ClinicalWorkflow))";
        constraint { true }
    }
    constraint def TradeStudyVariantRefinesEveryStepRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-101"; }
        attribute tailoring = RuleTailoringKind::methodology;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Workflow";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "Every alternative of a trade study refines every level-1 step that any alternative of it refines, whether its activities are nested in its scenarios or performed by them. An alternative with a step missing reads as zero time and zero cost for it, so the study would prefer it for doing less.";
        attribute predicateExpression = "not(upstream(hasSubject)->exists(attributes.usageType == 'TradeStudy')) or upstream(hasSubject)->select(attributes.usageType == 'TradeStudy')->forAll(downstream(hasSubject)->forAll(downstream(composes)->forAll(downstream(realizes)->forAll(upstream(realizes)->exists(upstream(composes)->exists(id == subject.id) or upstream(performs)->exists(upstream(composes)->exists(id == subject.id))))) and downstream(composes)->forAll(downstream(performs)->forAll(downstream(realizes)->forAll(upstream(realizes)->exists(upstream(composes)->exists(id == subject.id) or upstream(performs)->exists(upstream(composes)->exists(id == subject.id))))))))";
        constraint { true }
    }
    constraint def WorkflowOwnsNoStepsOutsideScenariosRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-102"; }
        attribute tailoring = RuleTailoringKind::methodology;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "ScenarioStep";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "A workflow is the analysis of a use case (its equipment, environment and needs); the steps that carry it out are the tasks of a use scenario (IEC 62366-1 5.4). A step owned by the workflow itself belongs to no scenario, so it has no path it is on and no order among the others.";
        attribute predicateExpression = "not(upstream(composes)->exists(conformsTo(Workflow))) or upstream(composes)->exists(conformsTo(Scenario))";
        constraint { true }
    }
    constraint def WorkflowStatesTheConditionsRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-138"; }
        attribute tailoring = RuleTailoringKind::methodology;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Scenario";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "What starts the work, what must hold before and after it and what comes out are the workflow's, stated once for all its scenarios. The nominal scenario is the series of steps that leads from one to the other, so it states none of them: written twice, they can disagree. An alternate states only what differs for it, such as the trigger that makes the team leave the nominal path or another ending.";
        attribute predicateExpression = "scenarioKind == 'alternate' or not(upstream(composes)->exists(conformsTo(Workflow))) or (attributes.trigger == '' and attributes.preCondition == '' and attributes.expectedResult == '' and attributes.postCondition == '')";
        constraint { true }
    }
    constraint def WorkflowRealizesUseCaseOfItsLevelRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-103"; }
        attribute tailoring = RuleTailoringKind::methodology;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Workflow";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "A workflow is the analysis of a use case and is at its level: a clinical workflow realizes a clinical use case, an operational workflow an operational use case, and a test workflow organizes verification scenarios. A workflow of the wrong level would carry a number the use case it serves may not, or hide a product from the baseline every variant is compared against.";
        attribute predicateExpression = "conformsTo(TestWorkflow) or (conformsTo(ClinicalWorkflow) and downstream(realizesUseCase)->forAll(conformsTo(ClinicalUseCase))) or (conformsTo(OperationalWorkflow) and downstream(realizesUseCase)->forAll(conformsTo(OperationalUseCase)))";
        constraint { true }
    }
    constraint def ScenarioAndStepAreAtTheirLevelRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-139"; }
        attribute tailoring = RuleTailoringKind::methodology;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "MemoAction";
        attribute subjectCondition = "conformsTo(Scenario) or conformsTo(ScenarioStep)";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "A clinical workflow has clinical scenarios, and those have clinical steps. An operational workflow has operative scenarios, and those have operative actions. The only way from the clinical level to the operational one is a clinical step that an operational workflow refines, so an operative scenario in a clinical workflow, or a clinical step in an operative scenario, joins two levels where there is no link.";
        attribute predicateExpression = "not(conformsTo(ClinicalScenario) and upstream(composes)->exists(conformsTo(OperationalWorkflow))) and not(conformsTo(OperativeScenario) and upstream(composes)->exists(conformsTo(ClinicalWorkflow))) and not(conformsTo(ClinicalStep) and (upstream(composes)->exists(conformsTo(OperativeScenario) or conformsTo(OperativeAction)) or upstream(performs)->exists(conformsTo(OperativeScenario)))) and not(conformsTo(OperativeAction) and (upstream(composes)->exists(conformsTo(ClinicalScenario) or conformsTo(ClinicalStep)) or upstream(performs)->exists(conformsTo(ClinicalScenario))))";
        constraint { true }
    }
    constraint def OperationalWorkflowRefinesAClinicalStepRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-140"; }
        attribute tailoring = RuleTailoringKind::methodology;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "OperationalWorkflow";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "An operational workflow is how one clinical step is done with a system, so what it refines is a clinical step. A workflow that refines a whole clinical workflow or a clinical scenario skips the step, and hides which steps the system takes part in. A clinical step that no operational workflow refines is complete: no system takes part in it.";
        attribute predicateExpression = "downstream(realizes)->forAll(not(conformsTo(ClinicalWorkflow) or conformsTo(ClinicalScenario) or conformsTo(ClinicalUseCase)))";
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
    #EnforcesClause dependency from WorkflowOwnsNoStepsOutsideScenariosRule to iec62366_1::iec62366_1Clause5::iec62366_1Clause5_4;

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
}
