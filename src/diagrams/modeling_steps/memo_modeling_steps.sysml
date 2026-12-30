package memo_modeling_steps {
    private import ScalarValues::*;

    private import memo_core_elements::*;
    private import memo_core_enumerations_core::*;
    private import memo_core_relationships::*;   // MemoTypedDependency
    private import memo_viewpoints_stakeholders_concerns::MemoStakeholder;
    private import memo_viewpoints_definitions_diagrams::MemoViewpoint;

    // A step of building the model ("Connect the components"), done by a modeling role. The steps of the work the
    // system is used for are ScenarioSteps, in the operational layer.
    //
    // Each layer and discipline declares its own steps, and a methodology uses them by importing their package
    // publicly. A methodology that names a `baseMethodology` adds its steps to that one's.
    // Order is `first <step> then <step>;`, within a level. It is the RECOMMENDED
    // order and says which step feeds which; it never holds a step back. Teams work
    // each layer independently and link their work as the other side appears.
    //
    // What makes a step DONE is stated, not assumed, in two parts
    // judged apart:
    //   own work  every `outputKinds` kind has an element in the workspace, and every
    //             rule the step `#DoneWhen`s has a subject there and no finding on it;
    //   links     every rule the step `#LinkedWhen`s has no finding. A link rule with
    //             no subject yet waits for the step that produces its subjects: that
    //             is another team's work, not this one's.
    // A step that states none of these has no done criterion and is never reported as done.
    //
    // A step is read by people as its `@MemoIdentity` label, a verb phrase ("Connect the components");
    // `objectiveDescription` says how it is done and `exitCriteria` when. Its row on the method map is
    // the `MethodLayer` that names its `stage`.
    action def ModelingStep :> MemoAction {
        @MemoIdentity { :>> label = "Modeling step"; }
        attribute stage : WorkflowStageKind;
        attribute objectiveDescription : String;
        attribute entryCriteria : String;
        attribute exitCriteria : String;
        // Where the step is worked: on the system of systems, or on one system.
        attribute level : MethodLevelKind[0..1];
        // Who does it. A usage name from the stakeholders the viewpoints bind.
        ref role : MemoStakeholder[0..1];
        // Kind names, as `visibleKinds` of a viewpoint are: a value cannot reference a
        // definition. A kind the ontology does not declare is a finding of the selector
        // vocabulary check, not a silent step that can never be done.
        attribute inputKinds : String[0..*];
        attribute outputKinds : String[0..*];
        // The viewpoint that opens this step in the Guide. (`viewpoint` is a SysML keyword.)
        ref guideViewpoint : MemoViewpoint[0..1];
    }

    // A row of the method map: a layer of the architecture, or an assurance discipline. Its label is
    // what the map calls it ("Logical"), its doc the question it answers ("How the system will work").
    // Rows are listed in the order the methodology imports them, each side apart. A row holds the steps
    // whose `stage` it names, at whichever level is being worked, numbered in their order: a
    // step names its stage, never its row, so the grouping has one authority. The row's viewpoints are
    // the ones its views are made in, in the order they are offered.
    enum def MethodTaskKind {
        enum decomposition;
        enum sequence;
        enum realization;
    }
    part def MethodWorkTask :> MemoPart {
        attribute taskKind : MethodTaskKind;
        attribute primary : Boolean;
        attribute taskSubjectKind : String;
        attribute taskReferenceKind : String[0..1];
        attribute taskLevel : String[0..1];
        attribute taskWorkflowKind : String[0..1];
        attribute taskScenarioKind : String[0..1];
        attribute taskStepKind : String[0..1];
        attribute taskImplementationKind : String[0..1];
        // The kinds the task's work is allocated to: where a system function, or the component
        // function realizing it, may go. Read by Guided Pathways; never listed in TypeScript.
        attribute taskAllocationKinds : String[0..*];
        attribute taskRelationshipKind : String[0..1];
        attribute objectiveDescription : String;
        attribute reviewDescription : String;
        ref taskViewpoint : MemoViewpoint[0..1];
    }

    part def MethodLayer :> MemoPart {
        attribute workbench : String[0..1];
        ref workTasks : MethodWorkTask[0..*];
        attribute axis : MethodAxisKind;
        attribute stages : WorkflowStageKind[1..*];
        ref layerViewpoints : MemoViewpoint[0..*];
        // Kinds worked in this row, including their specializations; independent of step completion criteria.
        attribute elementKinds : String[0..*];
        // The families this layer nests apart, each its own tree (Implementation: hardware, software). None: one tree.
        attribute treeKinds : String[0..*];
        // The allocations that place this layer's elements, when nesting does not (Realization: a unit is placed by
        // deploying it to a node). Its read view shows each target holding its sources. None: placed by nesting.
        attribute placedBy : String[0..*];
        // For a discipline: the standard it is worked to, as the map writes it ("ISO 14971").
        attribute standardReference : String[0..1];
        // For a discipline: how its work links to the layers, as one line.
        attribute linkDescription : String[0..1];
        // True when its work often exists already in another tool and is imported (CSV, ReqIF), per system;
        // a re-import flags the links to review.
        attribute importable : Boolean[0..1];
    }

    // What a later package adds to a row it does not own: work, kinds and viewpoints. Clinical adds the clinical
    // procedures to the operational row. Its work is listed before the row's own.
    part def MethodLayerExtension :> MemoPart {
        ref extendedLayer : MethodLayer;
        ref workTasks : MethodWorkTask[0..*];
        attribute elementKinds : String[0..*];
        ref layerViewpoints : MemoViewpoint[0..*];
    }

    metadata def DoneWhen :> MemoTypedDependency {
        doc /* `#DoneWhen dependency from <step> to <rule>, <rule>;` The step's own work is done when each of these rules has a subject in the workspace and no finding on it. */
        @MemoIdentity { :>> label = "Done when"; }
    }

    metadata def LinkedWhen :> MemoTypedDependency {
        doc /* `#LinkedWhen dependency from <step> to <rule>, <rule>;` Each rule is a link from this step's work to another layer's. The links are made when each rule has no finding; a rule with no subject yet is waiting for the step that produces them. */
        @MemoIdentity { :>> label = "Linked when"; }
    }
}
