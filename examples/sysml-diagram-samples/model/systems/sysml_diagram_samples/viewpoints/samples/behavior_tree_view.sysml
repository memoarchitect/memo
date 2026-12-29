package memo_examples_sysml_diagram_samples_samples_behavior_tree_view {
    private import memo::*;
    // Behavior tree sample. A cleaning robot goes back to its dock: it checks
    // whether it is there, tries three times to drive there, and calls for help
    // when that fails. The component performs the functions; a leaf of a tree
    // only invokes one. The children of a node are ticked in the order below.
    private import ScalarValues::*;


    part robotPlanner : LogicalComponent {
        @MemoIdentity { :>> label = "Robot planner"; }

        action returnToDock : BehaviorTree {
            @MemoIdentity { :>> label = "Return to dock"; }
            attribute :>> treeId = "ReturnToDock";
            // A blackboard entry, which two nodes share through a `bind`.
            attribute route : String;

            action chooseWay : BehaviorTreeControlNode {
                @MemoIdentity { :>> label = "Find a way home"; }
                attribute :>> controlKind = BehaviorTreeControlKind::fallback;

                action isDocked : BehaviorTreeConditionNode { @MemoIdentity { :>> label = "On the dock?"; } }

                action tryThreeTimes : BehaviorTreeDecoratorNode {
                    @MemoIdentity { :>> label = "Try three times"; }
                    attribute :>> decoratorKind = BehaviorTreeDecoratorKind::retryUntilSuccessful;
                    attribute :>> numAttempts = 3;

                    action driveHome : BehaviorTreeControlNode {
                        @MemoIdentity { :>> label = "Drive home"; }
                        attribute :>> controlKind = BehaviorTreeControlKind::sequence;

                        action planRoute : BehaviorTreeActionNode {
                            @MemoIdentity { :>> label = "Plan the route"; }
                            in goal : String = "dock";
                            out route : String;
                        }
                        action followRoute : BehaviorTreeActionNode {
                            @MemoIdentity { :>> label = "Follow the route"; }
                            attribute :>> isAsync = true;
                            in route : String;
                        }
                    }
                }

                action askForHelp : BehaviorTreeSubTree {
                    @MemoIdentity { :>> label = "Ask for help"; }
                    attribute :>> subTreeId = "CallForHelp";
                    ref :>> targetTree = callForHelp;
                }
            }

            bind chooseWay.tryThreeTimes.driveHome.planRoute.route = route;
            bind chooseWay.tryThreeTimes.driveHome.followRoute.route = route;
        }

        action callForHelp : BehaviorTree {
            @MemoIdentity { :>> label = "Call for help"; }
            attribute :>> treeId = "CallForHelp";

            action stopThenCall : BehaviorTreeControlNode {
                @MemoIdentity { :>> label = "Stop, then call"; }
                attribute :>> controlKind = BehaviorTreeControlKind::sequence;
                action stopWheels : BehaviorTreeActionNode { @MemoIdentity { :>> label = "Stop the wheels"; } }
                action waitAMoment : BehaviorTreeDecoratorNode {
                    @MemoIdentity { :>> label = "Wait two seconds"; }
                    attribute :>> decoratorKind = BehaviorTreeDecoratorKind::delay;
                    attribute :>> delayMs = 2 [s];
                    action playSound : BehaviorTreeActionNode { @MemoIdentity { :>> label = "Play a sound"; } }
                }
            }
        }
    }

    action fnPlanRoute : SystemFunction { @MemoIdentity { :>> label = "Plan a route"; } }
    action fnDrive : SystemFunction { @MemoIdentity { :>> label = "Drive along a route"; } }
    action fnStop : SystemFunction { @MemoIdentity { :>> label = "Stop the robot"; } }

    connection : InvokesFunction connect robotPlanner.returnToDock.chooseWay.tryThreeTimes.driveHome.planRoute to fnPlanRoute;
    connection : InvokesFunction connect robotPlanner.returnToDock.chooseWay.tryThreeTimes.driveHome.followRoute to fnDrive;
    connection : InvokesFunction connect robotPlanner.callForHelp.stopThenCall.stopWheels to fnStop;
}
