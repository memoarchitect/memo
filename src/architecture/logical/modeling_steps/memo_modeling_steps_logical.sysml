// The modeling steps of the logical layer: its rows on the method map, the work done there, and the steps with what
// completes each. A methodology uses them by importing this package.
package memo_modeling_steps_logical {
    private import ScalarValues::*;
    private import memo_core_elements::*;
    private import memo_core_enumerations_core::*;
    private import memo_viewpoints_stakeholders_concerns::*;
    private import memo_modeling_steps::*;
    private import memo_modeling_steps_operational::*;
    private import memo_modeling_steps_functional::*;
    private import memo_viewpoints_catalog_logical::*;
    private import memo_viewpoints_catalog_operational::*;
    private import memo_viewpoints_logical_logical_viewpoint::*;

    // ── On the method map ────────────────────────────────────────────────────

    part layerLogical : MethodLayer {
        attribute :>> workbench = "architecture";
        attribute :>> elementKinds = ("ComponentFunction", "StateMachine", "ModeConfiguration", "BehaviorTree", "BehaviorTreeNode", "BehaviorTreeControlNode", "BehaviorTreeDecoratorNode", "BehaviorTreeActionNode", "BehaviorTreeConditionNode", "BehaviorTreeSubTree", "SystemOfSystems", "System", "VirtualSystem", "Subsystem", "LogicalComponent", "ComponentContainer", "Layer", "LogicalPort", "LogicalInterface", "LogicalExchangeItem", "LogicalTransfer", "IsolationBoundary", "FaultContainmentRegion");
        @MemoIdentity { :>> providedId = "ROW-ARC-3"; :>> label = "Logical"; }
        doc /* How the system will work. */
        attribute :>> axis = MethodAxisKind::architecture;
        attribute :>> stages = (WorkflowStageKind::logical);
        ref :>> layerViewpoints = (vpLogicalArchitecture, vpInternalInterconnection, vpSequenceInteraction, vpStateMode, logicalArchitectureViewpoint);
    }

    // ── Steps ────────────────────────────────────────────────────────────────

    action stepSosContext : ModelingStep {
        @MemoIdentity { :>> providedId = "STEP-SOS-01"; :>> label = "Declare the systems"; }
        attribute :>> stage = WorkflowStageKind::context;
        attribute :>> level = MethodLevelKind::systemOfSystems;
        ref :>> role = projectLead;
        ref :>> guideViewpoint = vpSystemContext;
        attribute :>> outputKinds = ("SystemOfSystems", "System");
        attribute :>> objectiveDescription = "State the system of systems and the systems it is made of, to any depth.";
        attribute :>> entryCriteria = "The family is chosen.";
        attribute :>> exitCriteria = "The system of systems and its constituent systems are declared.";
    }
    // Where the systems are defined is this step's work (CR-ONT-106, 107, 108), so Context lists those rules.
    #DoneWhen dependency from stepSosContext to memo_rules_ontology_logical::SystemDefinitionsInOnePackageRule, memo_rules_ontology_logical::SystemUsageHasDefinitionRule, memo_rules_ontology_logical::SystemOfSystemsUsageHasDefinitionRule;

    action stepSosArchitecture : ModelingStep {
        @MemoIdentity { :>> providedId = "STEP-SOS-06"; :>> label = "Define the interfaces between the systems"; }
        attribute :>> stage = WorkflowStageKind::logical;
        attribute :>> level = MethodLevelKind::systemOfSystems;
        ref :>> role = systemArchitect;
        ref :>> guideViewpoint = vpSystemDecomposition;
        attribute :>> outputKinds = ("MemoInterface");
        attribute :>> objectiveDescription = "Give each pair of systems that exchange something an interface.";
        attribute :>> entryCriteria = "The systems are declared.";
        attribute :>> exitCriteria = "Each pair of systems that exchange something has an interface.";
    }

    action stepSysLogical : ModelingStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-09"; :>> label = "Name the logical components"; }
        attribute :>> stage = WorkflowStageKind::logical;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = systemArchitect;
        ref :>> guideViewpoint = vpLogicalArchitecture;
        attribute :>> outputKinds = ("LogicalComponent");
        attribute :>> objectiveDescription = "Divide the system into the parts it is made of, independent of technology.";
        attribute :>> entryCriteria = "Nothing: start here.";
        attribute :>> exitCriteria = "The system is divided into components.";
    }

    action stepSysComponentFunctions : ModelingStep {
        @MemoIdentity { :>> label = "Define component functions"; }
        attribute :>> stage = WorkflowStageKind::logical;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = systemArchitect;
        ref :>> guideViewpoint = vpLogicalArchitecture;
        attribute :>> outputKinds = ("ComponentFunction");
        attribute :>> objectiveDescription = "Describe each component's responsibilities beneath the system's parent function. Allocate each component function to exactly one software or hardware component.";
        attribute :>> entryCriteria = "A software or hardware component exists.";
        attribute :>> exitCriteria = "Each component function is allocated to one software or hardware component.";
    }
    #DoneWhen dependency from stepSysComponentFunctions to memo_rules_ontology_functional::ComponentFunctionAllocatedRule;

    action stepSysLogicalAllocation : ModelingStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-10"; :>> label = "Give each function to a component"; }
        attribute :>> stage = WorkflowStageKind::logical;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = systemArchitect;
        ref :>> guideViewpoint = vpLogicalArchitecture;
        attribute :>> objectiveDescription = "Allocate each system function to the one component that performs it. A function split across two components is two functions.";
        attribute :>> entryCriteria = "Functions and components exist; either side may come first.";
        attribute :>> exitCriteria = "Every function is allocated to a component.";
    }
    #LinkedWhen dependency from stepSysLogicalAllocation to memo_rules_closure_functional::LogicalFunctionAllocationRule;

    action stepSysLogicalInterfaces : ModelingStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-11"; :>> label = "Connect the components"; }
        attribute :>> stage = WorkflowStageKind::logical;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = systemArchitect;
        ref :>> guideViewpoint = vpInternalInterconnection;
        attribute :>> outputKinds = ("LogicalPort");
        attribute :>> objectiveDescription = "Give each component the ports it exposes, then connect port to port.";
        attribute :>> entryCriteria = "Components exist.";
        attribute :>> exitCriteria = "Every connection goes port to port.";
    }

    action stepSysLogicalInteraction : ModelingStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-12"; :>> label = "Describe how they interact"; }
        attribute :>> stage = WorkflowStageKind::logical;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = systemArchitect;
        ref :>> guideViewpoint = vpSequenceInteraction;
        attribute :>> outputKinds = ("LogicalExchangeItem");
        attribute :>> objectiveDescription = "Show, scenario by scenario, the messages the components send each other.";
        attribute :>> entryCriteria = "Components and their connections exist.";
        attribute :>> exitCriteria = "Each exchange carries a named item.";
    }

    action stepSysLogicalSegregation : ModelingStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-13"; :>> label = "Mark segregation for risk control"; }
        attribute :>> stage = WorkflowStageKind::logical;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = systemArchitect;
        ref :>> guideViewpoint = vpLogicalArchitecture;
        attribute :>> outputKinds = ("IsolationBoundary");
        attribute :>> objectiveDescription = "Where a risk control relies on separation, draw the boundary that keeps the parts apart.";
        attribute :>> entryCriteria = "Only if Safety and risk needs it.";
        attribute :>> exitCriteria = "Each segregation a control relies on is drawn.";
    }

    // Completes steps of the layers below, by rules that are declared here.
    #DoneWhen dependency from stepSysUseContext to memo_rules_ontology_logical::SystemDefinitionsInOnePackageRule, memo_rules_ontology_logical::SystemUsageHasDefinitionRule;

    // Recommended order: which step feeds which. It never holds a step back.
    first stepSosContext then stepSosUsers;
    first stepSosFunctions then stepSosArchitecture;
    first stepSysFunctional then stepSysLogical;
    first stepSysLogical then stepSysComponentFunctions;
    first stepSysComponentFunctions then stepSysLogicalAllocation;
    first stepSysLogicalAllocation then stepSysLogicalInterfaces;
    first stepSysLogicalInterfaces then stepSysLogicalInteraction;
    first stepSysLogicalInteraction then stepSysLogicalSegregation;
}
