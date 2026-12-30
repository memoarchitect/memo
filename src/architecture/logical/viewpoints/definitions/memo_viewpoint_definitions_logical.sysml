package memo_viewpoints_definitions_logical {
    private import ScalarValues::*;
    private import memo_core_elements::*;
    private import memo_core_enumerations_core::*;
    private import memo_core_enumerations_diagrams::*;
    private import memo_core_enumerations_logical::*;
    private import memo_core_dimensions::*;
    private import memo_core_terminology::*;
    private import memo_core_relationships::*;
    private import memo_viewpoints_stakeholders_concerns::*;
    private import memo_viewpoints_definitions_diagrams::*;

    /**
     * A system or part opened level by level: the parts it holds, their ports
     * and connections, and the way down into each part. The levels follow
     * containment and `RealizedBy`, so a system leads to the hardware and
     * software that realize it.
     *
     * The view states the part and, when wanted, one structure. The drawing is
     * worked out from the model each time, so the view exposes nothing else
     * and keeps no layout. Use `MemoInternalBlockView` for a drawing that is
     * arranged by hand.
     */
    view def MemoNestedSystemView :> MemoDiagramView {
        @MemoIdentity { :>> label = "Nested System view"; }
        attribute :>> diagramKind = MemoDiagramKind::internalBlock;
        attribute :>> viewKind = DiagramViewKind::interconnection;
        attribute :>> presentationKind = PresentationKind::internalDiagram;
        attribute :>> permittedRelationshipKinds default = ("Composes", "interface", "MemoInterface", "LogicalConnector", "flow", "connect", "connection", "bind", "binding", "IndependentOf");
        /**
         * The system or part at the top. Every nested system view has exactly
         * one: `ref :>> subjectElement = pump;`. To start at a part
         * definition, expose that definition and nothing beside it
         * (CR-ONT-150).
         */
        ref part :>> subjectElement : MemoPart[1];
        /** The one structure to show. All of them when unstated. */
        attribute nestedStructure : NestedStructureKind[0..1];
    }

    /**
     * One behavior tree: its root at the top, the children of each node from
     * left to right in the order they are ticked, and the functions its
     * leaves invoke.
     *
     * The view states the tree. The drawing is worked out from the model each
     * time, so the view exposes nothing else and keeps no layout.
     */
    view def MemoBehaviorTreeView :> MemoDiagramView {
        @MemoIdentity { :>> label = "Behavior Tree view"; }
        attribute :>> diagramKind = MemoDiagramKind::'tree';
        attribute :>> viewKind = DiagramViewKind::general;
        attribute :>> presentationKind = PresentationKind::behaviorTree;
        attribute :>> permittedRelationshipKinds default = ("Composes", "Specialization", "Subsets");
        /**
         * The `BehaviorTree` the view draws. Every behavior tree view has
         * exactly one: `ref :>> subjectElement = pump.recover;`. To draw a
         * tree definition, expose that definition and nothing beside it
         * (CR-ONT-151).
         */
        ref action :>> subjectElement : MemoAction[1];
    }
}
