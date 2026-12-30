package memo_viewpoints_rendering_logical {
    private import ScalarValues::*;
    private import memo_core_elements::*;
    private import memo_viewpoints_definitions_layout::MemoLayoutLineStyle;
    private import memo_viewpoints_rendering_diagrams::*;

    part layerLogicalRendering : LayerRendering {
        @MemoIdentity { :>> providedId = "LAYER-LOGICAL"; :>> label = "LogicalLayerRendering"; }
        attribute :>> layerId = "logical";
        attribute :>> layerLabel = "Logical";
        attribute :>> layerColor = "#00897B";
    }
    part kindStateMachineRendering : KindRendering { :>> kindName = "StateMachine"; :>> kindColor = "#1565C0"; }
    part kindModeConfigurationRendering : KindRendering { :>> kindName = "ModeConfiguration"; :>> kindColor = "#1565C0"; }
    part kindBehaviorTreeRendering : KindRendering { :>> kindName = "BehaviorTree"; :>> kindColor = "#1565C0"; }
    part kindBehaviorTreeNodeRendering : KindRendering { :>> kindName = "BehaviorTreeNode"; :>> kindColor = "#1565C0"; }
    part kindBehaviorTreeControlNodeRendering : KindRendering { :>> kindName = "BehaviorTreeControlNode"; :>> kindColor = "#1565C0"; }
    part kindBehaviorTreeDecoratorNodeRendering : KindRendering { :>> kindName = "BehaviorTreeDecoratorNode"; :>> kindColor = "#1565C0"; }
    part kindBehaviorTreeActionNodeRendering : KindRendering { :>> kindName = "BehaviorTreeActionNode"; :>> kindColor = "#1565C0"; }
    part kindBehaviorTreeConditionNodeRendering : KindRendering { :>> kindName = "BehaviorTreeConditionNode"; :>> kindColor = "#1565C0"; }
    part kindBehaviorTreeSubTreeRendering : KindRendering { :>> kindName = "BehaviorTreeSubTree"; :>> kindColor = "#1565C0"; }
    // Logical: systems, then the components they are made of
    part kindSystemRendering : KindRendering { :>> kindName = "System"; :>> kindColor = "#00796B"; }
    part kindSystemOfSystemsRendering : KindRendering { :>> kindName = "SystemOfSystems"; :>> kindColor = "#00796B"; }
    part kindVirtualSystemRendering : KindRendering { :>> kindName = "VirtualSystem"; :>> kindColor = "#00796B"; }
    part kindLogicalComponentRendering : KindRendering { :>> kindName = "LogicalComponent"; :>> kindColor = "#00897B"; }
    part kindComponentContainerRendering : KindRendering { :>> kindName = "ComponentContainer"; :>> kindColor = "#048578"; }
    part kindIsolationBoundaryRendering : KindRendering { :>> kindName = "IsolationBoundary"; :>> kindColor = "#048578"; }
    part kindFaultContainmentRegionRendering : KindRendering { :>> kindName = "FaultContainmentRegion"; :>> kindColor = "#048578"; }
    part kindLayerRendering : KindRendering { :>> kindName = "Layer"; :>> kindColor = "#048578"; }
    part kindLogicalTransferRendering : KindRendering { :>> kindName = "LogicalTransfer"; :>> kindColor = "#00695C"; }
    part kindLogicalExchangeItemRendering : KindRendering { :>> kindName = "LogicalExchangeItem"; :>> kindColor = "#048578"; }
}
