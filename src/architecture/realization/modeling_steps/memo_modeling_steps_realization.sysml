// The modeling steps of the realization layer: its rows on the method map, the work done there, and the steps with what
// completes each. A methodology uses them by importing this package.
package memo_modeling_steps_realization {
    private import ScalarValues::*;
    private import memo_core_elements::*;
    private import memo_core_enumerations_core::*;
    private import memo_viewpoints_stakeholders_concerns::*;
    private import memo_modeling_steps::*;
    private import memo_modeling_steps_implementation::*;
    private import memo_viewpoints_catalog_realization::*;
    private import memo_viewpoints_physical_physical_viewpoint::*;

    // ── On the method map ────────────────────────────────────────────────────

    part layerRealization : MethodLayer {
        attribute :>> elementKinds = ("SoftwareDeploymentUnit", "ContainerImage", "BuildStep", "RuntimeEnvironment", "OperatingSystem", "OperatingSystemKernel", "RTOSPartition", "Hypervisor", "ContainerRuntime", "Container", "FlowSpecification", "EndToEndFlow", "ProcessingNode", "MemoryDevice");
        @MemoIdentity { :>> providedId = "ROW-ARC-5"; :>> label = "Realization"; }
        doc /* How it is assembled and deployed. */
        attribute :>> axis = MethodAxisKind::architecture;
        attribute :>> stages = (WorkflowStageKind::realization);
        attribute :>> workbench = "architecture";
        attribute :>> placedBy = ("deployedOn", "packagedIn", "runsOn");
        ref :>> layerViewpoints = (vpPhysicalArchitecture, vpNetworkDeployment, physicalViewpoint);
    }

    // ── Steps ────────────────────────────────────────────────────────────────

    action stepSysDeployment : ModelingStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-17"; :>> label = "Deploy the software onto its hardware"; }
        attribute :>> stage = WorkflowStageKind::realization;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = softwareArchitect;
        ref :>> guideViewpoint = vpNetworkDeployment;
        attribute :>> outputKinds = ("SoftwareDeploymentUnit");
        attribute :>> objectiveDescription = "Say which software runs on which processing node.";
        attribute :>> entryCriteria = "Software and hardware help.";
        attribute :>> exitCriteria = "Each deployment unit is placed.";
    }
    // What deploys on, packages in and runs on (CR-ONT-113, 114, 115) is this step's work, so Realization lists those rules.
    #DoneWhen dependency from stepSysDeployment to memo_rules_ontology_realization::DeploymentUnitDeployedRule;
    #LinkedWhen dependency from stepSysDeployment to memo_rules_ontology_realization::SoftwareModuleBuiltRule, memo_rules_ontology_realization::ExecutionPlatformPlacedRule;

    action stepSysAssembly : ModelingStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-18"; :>> label = "Place the processing nodes"; }
        attribute :>> stage = WorkflowStageKind::realization;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = hardwareEngineer;
        ref :>> guideViewpoint = vpPhysicalArchitecture;
        attribute :>> outputKinds = ("ProcessingNode");
        attribute :>> objectiveDescription = "Declare the processing nodes the device is assembled from and how they are connected.";
        attribute :>> entryCriteria = "Hardware helps.";
        attribute :>> exitCriteria = "Each processing node is declared.";
    }

    // Completes steps of the layers below, by rules that are declared here.
    // A logical component realized by something built (CR-ONT-112) is the link Implementation makes, so it lists the rule.
    #LinkedWhen dependency from stepSysSoftware to memo_rules_ontology_realization::LogicalComponentRealizedRule;
    #LinkedWhen dependency from stepSysHardware to memo_rules_ontology_realization::LogicalComponentRealizedRule;

    // Recommended order: which step feeds which. It never holds a step back.
    first stepSysSoftware then stepSysDeployment;
    first stepSysHardware then stepSysAssembly;
}
