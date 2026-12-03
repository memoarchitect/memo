# Release notes

Versioned under [semantic versioning](https://semver.org/). Before 1.0 a breaking change to the ontology raises the minor number; any other release raises the patch. Every release is tagged in the repository. The notes for all three packages are also on [memoarchitect.com/releases.html](https://memoarchitect.com/releases.html).

## Unreleased

## 0.25.0

Breaking.

- **Breaking.** `BuildsInto`'s source end is any `SoftwareElement`, IEC 62304's software item, and is named `softwareItem` (was `module : SoftwareModule`). A runtime software component can now be built into a deployment unit. A model that redefines the end by name renames it.
- **Added.** `RuleFixKind` and a rule's optional `fix`: the action that clears a finding, one of Place under, Allocate to…, Realize by…, Make precise, Yes / No, or Create and link. Architect offers it on the finding. A rule with no fix offers to open the element.
- **Added.** A rule's optional `subjectCondition`: an expression that narrows the rule's subjects before its predicate is judged. A subject it leaves out is neither passed nor failed.
- **Fixed.** `CR-MED-022` and `CR-MED-023` judged a step of a functional flow as a function of its own. A step that subsets a function is that function: it is no subject of either rule, and a function chained only through its steps' successions is in a chain. A function under a system's `FunctionalRoot` counts as allocated to that system.
- **Fixed.** `CR-ONT-011` accepts a software component that realizes a logical component (`RealizedBy`), as well as one that realizes a module definition.
- **Changed.** `CR-ONT-032` asks for the contact's nature and duration only when `patientContact` is true. An unanswered `patientContact` is the new `CR-ONT-116`, a warning whose fix is Yes / No.
- **Added.** `CR-ONT-117` and `CR-ONT-118`: a software or hardware part below its root realizes a logical component. `CR-ONT-117` traces to IEC 62304 5.3.1. `CR-ONT-112` accepts a composite logical component that is realized through its parts.
- **Added.** `CR-ONT-119`: a connection between two implementation items is an interface typed by an interface def. An untyped `connect` there is reported, with Make precise as its fix. It traces to IEC 62304 5.3.2.
- **Added.** `CR-ONT-120`: a hazard reaches a function, logical component or implementation item through trace links. Being scoped to a system does not count. No ISO 14971 clause is cited, because none was confirmed against the standard's text.
- **Added.** `CR-ONT-121` and `CR-ONT-122`: a system is never held by a logical component other than a system of systems, and a UI element is never held by the software tree. A variant is not held: a system variation's variants are left alone.
- **Removed.** `CR-MED-050`: an interface's direction is stated by its ports' native direction, which the language checks.
- **Fixed.** `CR-ONT-091` judges a step of a safety-critical function however the step is written, typed or by subsetting alone.
- **Changed.** `CR-ONT-106` exempts a system that a system of systems uses as a constituent. Such a system is released on its own, and a pinned build lays its folder from its own commit, so its definition stays in its own package. robot-cell-family no longer reports it, and its `robot-platform` package is vendored instead of linked, so the example can be copied.
- **Added.** `KindRendering` in `memo_rendering.sysml`: the colour a kind is drawn in, given once to each family root (requirements, operational, functional, logical, interfaces, software, hardware, user interface, deployment, risk, cybersecurity, human factors, verification) and inherited by every subtype. A project may declare its own to recolour a kind.
- **Changed.** The `LayerRendering` colours now match the kind families they hold (Operational teal, Functional orange, Logical violet, Software amber, Hardware slate, Safety red, Verification green).
- **Added.** `CR-ONT-109`: every logical component is a part of a system or of another logical component, up to the system. A component declared on its own is reported as a warning, which a methodology can tailor; the fix is to place it under the part it belongs to. Several examples declare logical components outside their system and now report it.
- **Added.** `CR-ONT-110` and `CR-ONT-111`: every software part, and every physical part, is a part of another of its family, up to a root that realizes the system (`RealizedBy`). A part declared on its own is reported as a tailorable warning. UI elements are not judged by the software rule (they belong to the user interface's structure), nor processing nodes and memory devices by the hardware rule (deployment places them).
- **Added.** `CR-ONT-113` and `CR-ONT-114` (assurance): a software deployment unit is deployed to a processing node, and a software module is built into a unit, itself or through the module it is part of. gpca builds six of its eight modules into its firmware image and now reports the other two. `CR-ONT-115` (tailorable warning): a processing node or memory device is part of a physical element or hosted by one; a cloud server is exempt.
- **Added.** `MethodLayer.placedBy`: the allocations that place a layer's elements when nesting does not. Realization declares `hostedBy`, `deploysTo` and `buildsInto`, and names its workbench `"architecture"`.
- **Fixed.** The deployment package said a rule checks that software deploys only to capable nodes; none does, and the comment now says what is checked.
- **Added.** `CR-ONT-112` (assurance): each logical component below the system is realized by something built. gpca realizes its pump as a whole, so its five subsystems report it.
- **Added.** `MethodLayer.treeKinds`: the families a layer nests apart, each its own tree. Implementation declares hardware (`PhysicalElement`) and software (`SoftwareElement`).
- **Added.** The Logical and Implementation method layers name their workbench (`workbench = "architecture"`), so Architect opens each on the layer's read view.
- **Added.** Each extension package states the name it is shown by in `@MemoIdentity` (`ROS 2`, `Containers`, `Messaging`, `Cloud`, `Clinical`, `Anatomy`, `AADL`). Architect's sidebar lists the extensions a model uses by these names.

## 0.24.0

Breaking.

- **Changed.** A method task's `taskAllocationKind` is now `taskAllocationKinds`, a list. The Functional tree task lists where a system function may be allocated (`System`, `SystemOfSystems`, `LogicalComponent`); the realization task lists where a component function goes (`SoftwareComponent`, `HardwareComponent`), no longer `LogicalComponent`. A methodology that sets the old attribute stops compiling: rename it and give it a list.

## 0.23.0

Breaking.

- **Renamed.** The middle operational level is **Operational**, Arcadia's Operational Analysis. The clinical level, a product-independent procedure, sits above it. `SystemUseCase` is now `OperationalUseCase` and `SystemWorkflow` is now `OperationalWorkflow`. The abstract parent that was `OperationalWorkflow` is now `Workflow`. The method task's `taskLevel` is `"operational"` and its label "Operational". A model that types an element by an old name stops compiling: rename the type.
- **Removed.** A workflow's `entryCondition` and `completionCondition`. A workflow is a set of alternative paths, and each path, the scenario, says where it starts and ends with `preCondition` and `postCondition`. Move a workflow's values to its usual-path scenario.
- **Added.** `CR-ONT-106`: a model's `System` and `SystemOfSystems` definitions are in one package. `CR-ONT-107` and `CR-ONT-108`: no usage is typed by `System` or `SystemOfSystems` itself. All three are tailorable warnings.
- **Added.** The method is data. `MethodLayer` and `MethodWorkTask` declare each layer of the method map and the guided tasks in it, with `MethodAxisKind` and `MethodTaskKind`, and MEMO's method declares its own. `FunctionalRoot` is a typed dependency from a `System` or `SystemOfSystems` to the one top-level function its function tree grows from.
- **Added.** A view's layout styles labels: a port's name and a connector's label take `textColor`, `fontSize` and `fontWeight`, any label can read bottom to top (`MemoLayoutTextOrientation`), and `manualLabel` keeps a label where a person placed it.

## 0.22.0

Breaking.

- **Added.** Every definition carries its readable name as `@MemoIdentity { :>> label = …; }` (`SoftwareRequirement` is "Software requirement"). Tools show that label for the kind, and the declared name where a definition states none.
- **Removed.** The concern definitions' `name` and `description` attributes are gone. A model that sets either stops compiling: the name is the label and the description is `doc`. Nothing in MEMO read either attribute.

## 0.21.0

Breaking.

- **Removed.** `FunctionalAction`, `ActivityAction`, `ActivityFlow` and `ActivityFlowKind`. A step of the functional layer is a function: a `SystemFunction` or `ComponentFunction`, and in a route a step of a `FunctionalFlow` that subsets the function it performs (`action step :> fnX;`). Control flow is a native `succession` and object flow a native `flow`. `ActivityAction`'s `actionKind` and `outputDescription` are already on every function, its `wcetMs` belongs on the `SoftwareComponent` that runs it, and its `safetyRelevant` is the function's `criticality`. A model that types an action by one of them stops compiling: `gpca-pump` moved its infusion delivery steps onto its functions as chain FC-004.
- **Added.** `CR-ONT-105`: a logical component may be the target of `realizes` only from another logical component. Logical to implementation is `allocation : RealizedBy`, logical component first.
- **Documentation.** The first-model tutorial is rebuilt from a model that compiles, and each section says what `memo validate` reports. The ontology overview, layer figures, relationship figures and reference-area cards are generated from `src/` and checked against it, so they name only definitions and relationships the ontology declares.

## 0.20.3

- No ontology changes. The version moves with `@memoarchitect/tools` and `@memoarchitect/architect`, which pin it exactly.

## 0.20.2

- No ontology changes. The version moves with `@memoarchitect/tools` and `@memoarchitect/architect`, which pin it exactly.

## 0.20.1

- No ontology changes. The version moves with `@memoarchitect/tools` and `@memoarchitect/architect`, which pin it exactly.

## 0.20.0

- **Removed.** `minValue` and `maxValue` leave `MemoItem` and `PhysicalFlow`. They were strings, and a range is a constraint on the type of the attribute that holds the value. A model that sets them stops compiling: give the item an attribute of a value type that asserts the range, as `gpca-pump` now does with `InfusionRateSetting`.
- **Removed.** `signalRange` leaves `PhysicalInterface`, for the same reason.
- **Changed.** `PhysicalInterface.bitRateBps` is a `BinaryDigitRateValue` and no longer a string. A model that sets it writes a quantity.
- **Added.** `CR-ONT-104` warns when either end of a functional exchange is in no behaviour.

## 0.19.0

- **Fixed.** `MemoLayoutEdge::route` is `nonunique`. A right-angle route repeats a coordinate at every bend, which a compiler that enforces uniqueness rejected, so a saved connector route could stop the model compiling.
- **Added.** `MemoActor`, a concrete actor that specializes `OperationalParticipant`, for an actor that is not the device's user, such as a threat. `actor` is a SysML keyword, hence the prefix. An organization, an external system or a device stays an `OperationalEntity`.
- **Added.** `OperationalEntityKind::organization`, for an organization that is not a regulator, such as a hospital or a manufacturer.
- **Changed.** `ThreatActor` specializes `MemoActor`. Its own `actorKind : ThreatActorKind` is renamed `threatActorKind`, because the inherited `actorKind` names a user role. A model that sets `actorKind` on a threat actor must write `threatActorKind`.

## 0.18.0

- **Removed.** `statement` leaves `MemoRequirementElement`, so requirements and needs no longer have it. A requirement's text is native `doc`, which SysML defines as its text. A model that sets `attribute :>> statement` stops compiling: write `doc /* … */` instead, and where an element has both, compare them first. ReqIF imports write `doc`.
- **Changed.** `memo::*` also brings in `memo_core_stdlib_quantities`, `memo_core_stdlib_money` and `memo_core_stdlib_analysis`.
- **Added.** An automatic route is stored in typed fields on `MemoLayoutEdge` and `MemoLayoutPort`, and routing settings on `MemoLayout`, so routing a diagram no longer writes JSON into the view. An anonymous connection's id comes from what it connects, so adding a connection does not move a saved route. A layout saved earlier keeps its anonymous routes only if re-keyed; automatic routing replaces them otherwise.
- **Removed.** `MemoLink` is no longer referenced anywhere in the ontology: a native `dependency` is the general relation when no specific one applies.
- **Added.** A relation declares whether it is a trace with `isTrace`: the links to a requirement, a risk, a verification, a standard or a controlled document.
- **Fixed.** `CR-ONT-074` no longer asks a definition to be allocated: its usages are.
- **Fixed.** `CR-ONT-075` accepts a function step inside a `FunctionalFlow`. Before, the flow that owns the step counted against it.
- **Docs.** Examples and tutorials write a connection as `connect a to b`, which binds by position, and are tidied. Ontology comments state what is true now and no longer narrate what changed.

## 0.17.1

- **Fixed.** `FinishTime`'s parameter is `activity`, not the KerML keyword `step`, which OpenSysML read as the keyword and so could not compile the ontology. Every project failed to build under OpenSysML on 0.17.0.

## 0.17.0

- **Operational levels are declared types.** `ClinicalUseCase` and `SystemUseCase` specialize `UseCase`; `ClinicalWorkflow` and `SystemWorkflow` specialize `OperationalWorkflow`; both bases are now abstract, so a model that types a use case or workflow by the base must pick a level. `CR-ONT-093` now keeps a use case's type and subject in agreement, `CR-ONT-094` to `100` read the workflow's type, and new `CR-ONT-103` keeps a workflow at the level of the use case it realizes. A new Clinical workflow viewpoint (`VP-CLINWF`) holds the level-1 flows; the Clinical viewpoint stays clinical evidence. The clinical extension's `ClinicalProcedureWorkflow` specializes `ClinicalWorkflow`. Short ids keep their families.
- **`UseCaseKind::clinical` is now `UseCaseKind::care`.** The domain member shared a word with the new `ClinicalUseCase` level type. A model that sets `useCaseKind = UseCaseKind::clinical` must say `UseCaseKind::care`.
- **Removed.** `recoveryPathSummary`, `timingConstraints`, `WorkflowControlNode` and `Transforms` leave the workflow ontology. A scenario's control flow is SysML's own, an alternate scenario states a recovery path, and an ISQ duration sits on the step. A model that uses one fails to compile.
- **Added.** `CR-ONT-102`: a step under a workflow must sit in a scenario (IEC 62366-1 5.4). `MemoLayoutEdge.attachment` is one token for a connector's ends; a saved route is good only for the ends it was drawn between.
- **Changed.** A scenario's time in the operational roll-up is its longest path, so a fork takes its longest branch. The clinical extension's procedure workflow is placed in the Model Explorer's operational group. The gastric-bypass functional workflow view moves to the functional viewpoint.
- **Docs.** Step-by-step figures for the nine remaining ontology layer pages.

## 0.16.5

- No change to the ontology. The version is raised so the three products keep one number: `@memoarchitect/tools` 0.16.5 and `@memoarchitect/architect` 0.16.5 pin this release.

## 0.16.4

- **Operational levels.** A use case is at the level of its subject: an operational entity is level 1 (clinical, no number), a system or system of systems is level 2 (one variant of a platform, which carries every number). Rules `CR-ONT-093` to `101`: a use case's subject is at a level; a level-1 step, scenario and workflow carry no planned number, likelihood or cost; whatever refines a level-1 step is level 2; an activity an internal system performs performs a function; a function is not performed from level 1; a project declares one currency; every alternative of a trade study refines every step the others refine.
- **Money and resources.** `memo_core_stdlib_money` (`MoneyValue`, `CurrencyUnit`, `CostRateValue`): money is a quantity, in the one currency a project declares. `MemoResource` (abstract) carries `capacityCostRate` and `unitCost`; `User` and `WorkflowResource` specialize it. `WorkflowResource` has a `ResourceKind` and a numeric `quantity`, and `reprocessingDuration`.
- **Activities and roll-ups.** `OperativeAction` gains `instruments`, `targets` and `plannedSuccessProbability`; `OperativeScenario` gains `likelihood`; `OperationalWorkflow` gains `perProcedureCost`. `memo_architecture_operational_rollups` derives cost, duration and success of a scenario and a procedure from them. `memo_core_stdlib_analysis` re-exports the trade-study library.
- **Workflow, scenario, use case.** An operational workflow is a part, the analysis of one body of work (use context, environment, entry and completion); its scenarios hold the steps. A `Need` names the workflow it arises in and whether current practice meets it.
- **Anatomy.** The anatomy extension: human anatomy from FMA 5.1.0, selected per project and generated into the project's own library. The clinical extension brings it in.
- **Removed.** `WorkflowStateKind` and `workflowState` (variants and a trade study say it), `WorkflowResource.resolvedProduct` (specialization says which product), `TaskDifficultyAssessment.expectedDuration` (planned time is on the activity), and the clinical extension's `bodySiteCode` and `typicalDuration`. A model that sets one fails to compile.
- **Changed.** A function link from a chain step to an operational activity is a `perform` in the activity. The retired operational names are out of the docs.

## 0.16.2

- **Every view traces to a viewpoint.** New rule `CR-ONT-092`: a view that traces to no viewpoint is an error. The shipped examples keep a view under the viewpoint it traces to, or under `viewpoints/shared/` when it traces to several.
- **ISO 14971.** Rules over clauses 5.2, 5.3 and 7.4; `WeighedAgainst` links a benefit to a risk and places neither in a workspace of its own. `TestRun` records one execution of a verification case. `MC-001` makes a model's own constraints a tailorable rule.
- **Added.** `NavigatesTo` (a UI element to the screen it opens); a function and a scenario carry a precondition and a postcondition; `isConnector` on a relation; a regulated device has an intended use and is used with other devices; `partNumber` and `revision` on a part.
- **Changed.** Measurable attributes are ISQ quantities (durations, frequencies, storage capacity, voltage, current); a function's output summary is `outputDescription`; an exchange has no direction of its own, and `AR-EXCH-001` and `AR-EXCH-002` hold it to its ports.
- **Removed.** `SoftwareSystem.version`, `ModeConfiguration.activeElement`, `regulatoryRegime` (a model's regimes are its `RegulatedDevice` jurisdictions), `UseCase.standalone`, and the rules `CR-ONT-086` and `CR-ONT-087`.

## 0.16.0

- No ontology change. The version moves with MEMO Tools and Architect, which now support SysIDE 1.0.

## 0.15.3

- **Matrix views and system scope.** Matrix view defs for traceability matrices and DSMs, with the system a matrix is about; `ScopedTo` ties an item to the scope of one system; `System` and `SystemOfSystems` state their origin (built by this organisation or by others).
- **Risk estimates.** The ISO 14971 chain is independent elements linked by `EstimatedFor`, not owned; `Risk` states `residualProbabilityEstimate`, `residualSeverityEstimate` and `residualBenefitRiskRequired`.

## 0.15.2

No change to the ontology; released with tools and Architect 0.15.2, which pin it.

## 0.15.1

- **`MemoKind` marks a definition that extends the ontology.** `@MemoKind { :>> idPrefix = "AFS"; }` on a `part def` gives that definition, and what is typed by it, its own display-id family (`AFS-1`). Without it, a project definition is a model element and its ids take the family of the ontology kind it descends from. Tools 0.15.1 reads the marker; before it, every project definition minted a family from the first word of its own name.

## 0.15.0 (experimental release)

This release adds support for the OpenSysML compiler alongside SysIDE. The OpenSysML path is new and has had less use. The next version will be more stable.

### Breaking

- **A methodology selects packages by importing them; the inclusion lists are gone.** `includedLayer` and `includedModule` are removed from `MethodologyDefinition`, `ResolvedMethodology` and `ProjectMethodBinding`, and so is `includedExtension`, which an earlier 0.14.0 change had added. What a methodology selects is what the package declaring it **publicly imports**, followed through public imports transitively; a project adds packages the same way, by publicly importing them in the package that declares its binding. A private import selects nothing. A misspelled package is an import the compiler rejects, so the `unavailable-module`, `unavailable-layer` and `missing-extension` diagnostics are gone with the lists. Each architecture layer is now a package that publicly imports every package in the layer (`memo_architecture_operational`, `…_functional`, `…_logical`, `…_implementation`, `…_realization`). The extension methodologies (`rosExtensionMethod`, `cloudExtensionMethod`, …, in `memo_extension_<name>_methodology`) are deleted: an extension is brought in by importing its facade, `memo_extension_<name>`, which publicly imports the extension's packages and the extensions it builds on — `ros` now publicly imports messaging and container. A package declares at most one methodology, because the package is the selection.
  To move a methodology, replace `attribute :>> includedLayer = ("memo_architecture_logical", …);` and `attribute :>> includedModule = ("memo_rules_closure", …);` with `public import memo_architecture_logical::*;` and `public import memo_rules_closure::*;` in its package. To move a binding, replace `ref :>> includedExtension = rosExtensionMethod;` and its `private import memo_extension_ros_methodology::rosExtensionMethod;` with `public import memo_extension_ros::*;` in the binding's package, and an `includedModule` string the same way. A model that still writes the attributes no longer compiles, which is the point: they named packages by string beside the import that already did.

- **A methodology selects standards, artifact kinds and viewpoints by type.** `includedStandard` and `includedViewpoint` are references to a `RegulatoryStandard` and a `MemoViewpoint`, and `includedArtifactKind` is typed by `ArtifactKind`. They were strings, and a string that names nothing selects nothing without a word: the GPCA methodology listed ISO 14155, IEC 62366, IEC 60601-1 and a "RiskManagementPlan" that the ontology does not declare. Write `ref :>> includedStandard = (iso14971, iec62304);` and import the elements. A compiler that resolves names (SysIDE, as `memo build` runs) now reports a misspelling as a reference error. (Modules and layers are now selected by import; see above.)

- **ROS: one statement of each fact.** `RosReliabilityKind` and `RosQosProfile.reliability` are gone: reliability is the port's `deliverySemantics` (best effort is at-most-once, reliable is at-least-once), which a port could previously contradict. `RosServiceClient.timeoutMs` is gone; the timeout belongs to the interface (`timeoutMs`). `RosTopicInterface` defaults `direction` to `output`, so a topic usage no longer repeats it.

- **`Interface` is abstract.** Type an interface as `LogicalInterface`, `SoftwareInterface` or `PhysicalInterface`. The hardware-signal fields (`electricalStandard`, `nominalVoltageV`, `nominalCurrentA`, `bitRateBps`, `signalRange`) moved to `PhysicalInterface` and the API fields (`apiStyle`, `schemaReference`) to `SoftwareInterface`. `directionality` is gone (`direction` already said it) and the free-text `signaling` and `signalKind` are replaced by `signalingKind`. `LogicalInterface` now specializes `Interface`.

- **`SoftwareItem` is `DataItem`; `SBOMComponent` is `SBOMEntry`.** The item family is exchanged or stored data, so it no longer borrows IEC 62304's term for a program part. `SBOMEntry` is now a `part def` that references a `SoftwareElement`, its `license` and `hash` are `licenseExpression` and `checksum` (the spelling `OTSSoftwareModule` uses), and `SbomFormatKind` moved with it. `SBOMComponent` is gone; `AffectsSBOMComponent` and `MonitorsSBOMComponent` are `AffectsSBOMEntry` and `MonitorsSBOMEntry`.

- **SOUP is a type.** `ModuleKind::soup` and the `soupVersion`, `soupVendor`, `knownAnomalies`, `riskAcceptance` and `soupClassification` attributes of `SoftwareModule` are gone. Type the module `SOUPSoftwareModule` (`supplier`, `version`, `knownAnomalies`, `riskAcceptance`, `soupClassification`), or `OTSSoftwareModule` for off-the-shelf software, which specializes it (IEC 62304 §3.29 counts off-the-shelf software as SOUP) and adds `licenseExpression`, `packageUrl` and `checksum`. CR-MED-015, 016 and 017 apply to `SOUPSoftwareModule` and so to every OTS module; CR-MED-016 reads `version` and `supplier`. The SOUP DHF templates list both types instead of filtering on a module kind that no longer resolved.
  To move, replace `part x : SoftwareModule { attribute :>> moduleKind = ModuleKind::soup; attribute :>> soupVendor = ...; attribute :>> soupVersion = ...; }` with `part x : SOUPSoftwareModule { attribute :>> supplier = ...; attribute :>> version = ...; }` (or `OTSSoftwareModule`).

- **A rule traces to a clause by a dependency.** The trace was a `ref enforces` member of the rule. It is now `#EnforcesClause dependency from <Rule> to <clause>, <clause>;`, written beside the rule. A rule may name several clauses or none.
  To move, replace each `ref enforces : StandardClause[1..*] = a.b.c;` with the dependency, spell the clause with `::`, and import `memo_artifacts_standards_traceability::EnforcesClause`. The previous form is tagged `pre-typed-rule-clause-relation`.

- **One project skeleton.** The manifest's `templates` map and `init.defaultTemplate` are replaced by `init.template: ./templates/default`, and the `samd`, `infusion-pump`, `monitoring-device` and `connected-device` starters are removed. Start from an example instead (`memo-architect init --example <id>`). A manifest in the old form is rejected by tools 0.14.0.

### Fixed

- **Versions agree.** A methodology's `version` (0.6.5, 0.7.0, 0.1) and the clinical extension's package version (0.6.1) sat far behind the 0.13 product. They carry the product version now, and `version:check` covers every methodology and extension descriptor, so they cannot drift again.

### Added

- **One KPAR per extension.** `memo build` produced a single `memo-extensions` archive holding every extension, so ROS could not be shipped or depended on without clinical and AADL. Each extension is now `memo-extension-<name>`, declaring the base and the extensions its source imports (ROS declares messaging and container). `memo-extensions` is no longer built.

- **Cybersecurity: product security and threat intelligence.** `ThreatActor`, `AttackTechnique` (an external framework's identifier), `AttackPath`, `SecurityProperty`, `CybersecurityAssumption`, `SBOMEntry`, `SecurityFinding`, `PostmarketProcess` and `CyberRiskAssessment` (inherent or residual, without copying the risk), thirteen relations that link them (`ExposesAsset`, `UsesAttackTechnique`, `IdentifiesVulnerability`, `AssessesCyberRisk`, ...), and `cveReference` and `vulnerabilityDisposition` on a vulnerability. Additive: no existing model changes. From a proposal against 0.11.2, merged onto 0.13.2.
- **One interface per layer.** `Interface` is abstract and holds what every interface states (what crosses, direction, timing, safety and security). `LogicalInterface`, `SoftwareInterface` and the new `PhysicalInterface` each add only what their layer can say, so a hardware link is no longer described with software API fields or the reverse. `PhysicalInterface` adds `signalingKind` (analog, digital, discrete, pulse, power transfer), `mediumKind` and the electrical descriptors, and hardware gets its own `PhysicalFlow`. The cable or connector that carries a link is a part related by `ConnectionBinding`.
- **Security assessment and OTS software.** `SecurityAssessmentCase` is a verification case whose method is penetration test, SAST, DAST or SCA; it produces a `SecurityAssessmentReport` (`ProducesEvidence`), which holds its `SecurityFinding`s. `SecurityFinding` replaces `PenTestFinding` from the same release, and its status type is `SecurityFindingStatusKind`. `SOUPSoftwareModule`, `OTSSoftwareModule`, `OTSSoftwareComponent`; `SoftwareBillOfMaterials`.

- **Rule obligation.** Every rule states `required`, `recommended` or `bestPractice` (`RuleObligationKind`). Rules that trace to a clause start `required`; the rest start `recommended`. A rule that states no severity takes `error`, `warning` or `info` from it.
