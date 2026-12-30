// The modeling steps of the functional layer: its rows on the method map, the work done there, and the steps with what
// completes each. A methodology uses them by importing this package.
package memo_modeling_steps_functional {
    private import ScalarValues::*;
    private import memo_core_elements::*;
    private import memo_core_enumerations_core::*;
    private import memo_viewpoints_stakeholders_concerns::*;
    private import memo_modeling_steps::*;
    private import memo_modeling_steps_operational::*;
    private import memo_viewpoints_catalog_functional::*;
    private import memo_viewpoints_functional_functional_viewpoint::*;

    // ── On the method map ────────────────────────────────────────────────────

    part taskFunctionalTree : MethodWorkTask {
        @MemoIdentity { :>> label = "Functional tree"; }
        attribute :>> taskKind = MethodTaskKind::decomposition;
        attribute :>> primary = true;
        attribute :>> taskSubjectKind = "SystemFunction";
        attribute :>> taskAllocationKinds = ("System", "SystemOfSystems", "LogicalComponent");
        attribute :>> objectiveDescription = "Break down what this system must do, and allocate each function to a system, a system of systems or a logical component.";
        attribute :>> reviewDescription = "Review the functional breakdown and functions that still need realization.";
        ref :>> taskViewpoint = vpFunctionalArchitecture;
    }

    part taskFunctionalFlows : MethodWorkTask {
        @MemoIdentity { :>> label = "Functional flows"; }
        attribute :>> taskKind = MethodTaskKind::sequence;
        attribute :>> primary = true;
        attribute :>> taskSubjectKind = "FunctionalFlow";
        attribute :>> taskReferenceKind = "SystemFunction";
        attribute :>> taskRelationshipKind = "performs";
        attribute :>> objectiveDescription = "Describe a path through the system functions. Reuse the functions in the tree; a flow step calls a function.";
        attribute :>> reviewDescription = "Review the steps, their order and the system functions they call.";
        ref :>> taskViewpoint = vpFunctionalFlow;
    }

    part taskFunctionRealization : MethodWorkTask {
        @MemoIdentity { :>> label = "Realization and allocation"; }
        attribute :>> taskKind = MethodTaskKind::realization;
        attribute :>> primary = false;
        attribute :>> taskSubjectKind = "SystemFunction";
        attribute :>> taskImplementationKind = "ComponentFunction";
        attribute :>> taskAllocationKinds = ("SoftwareComponent", "HardwareComponent");
        attribute :>> taskRelationshipKind = "realizes";
        attribute :>> objectiveDescription = "Realize a system function with component functions. Allocate each component function to the one software or hardware component responsible for it.";
        attribute :>> reviewDescription = "Review the system function, its realizing component functions and their allocated components.";
        ref :>> taskViewpoint = vpFunctionalArchitecture;
    }

    part layerFunctional : MethodLayer {
        attribute :>> workbench = "functional";
        ref :>> workTasks = (taskFunctionalTree, taskFunctionalFlows, taskFunctionRealization);
        attribute :>> elementKinds = ("BehaviorProperty", "Contract", "TimingConstraint", "MemoFunction", "SystemFunction", "ComponentFunction", "FunctionalExchange", "FunctionalTransfer", "FunctionalFlow", "FunctionalScenario", "FunctionalStep");
        @MemoIdentity { :>> providedId = "ROW-ARC-2"; :>> label = "Functional"; }
        doc /* What the system has to accomplish. */
        attribute :>> axis = MethodAxisKind::architecture;
        attribute :>> stages = (WorkflowStageKind::functional);
        ref :>> layerViewpoints = (vpFunctionalArchitecture, vpFunctionalFlow, functionalViewpoint);
    }

    // ── Steps ────────────────────────────────────────────────────────────────

    action stepSosFunctions : ModelingStep {
        @MemoIdentity { :>> providedId = "STEP-SOS-05"; :>> label = "Follow the functions across the systems"; }
        attribute :>> stage = WorkflowStageKind::functional;
        attribute :>> level = MethodLevelKind::systemOfSystems;
        ref :>> role = systemArchitect;
        ref :>> guideViewpoint = vpFunctionalFlow;
        attribute :>> outputKinds = ("FunctionalFlow");
        attribute :>> objectiveDescription = "Give the system of systems one explicit parent function, then follow its responsibilities across the constituent systems in functional chains.";
        attribute :>> entryCriteria = "Clinical procedures and workflows help.";
        attribute :>> exitCriteria = "Each cross-system chain is stated.";
    }

    action stepSysFunctional : ModelingStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-06"; :>> label = "Name the system functions"; }
        attribute :>> stage = WorkflowStageKind::functional;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = systemArchitect;
        ref :>> guideViewpoint = vpFunctionalArchitecture;
        attribute :>> outputKinds = ("SystemFunction");
        attribute :>> objectiveDescription = "Give the system one explicit parent function, then decompose its responsibilities beneath it. Many scenario steps need the same function: link them to one.";
        attribute :>> entryCriteria = "Nothing: start here.";
        attribute :>> exitCriteria = "Each function is stated.";
    }

    action stepSysFunctionalExchanges : ModelingStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-07"; :>> label = "Describe what the functions exchange"; }
        attribute :>> stage = WorkflowStageKind::functional;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = systemArchitect;
        ref :>> guideViewpoint = vpFunctionalFlow;
        attribute :>> outputKinds = ("FunctionalFlow");
        attribute :>> objectiveDescription = "Connect the functions by the data, energy and material they pass to each other.";
        attribute :>> entryCriteria = "Functions exist.";
        attribute :>> exitCriteria = "Each function that needs an input has one.";
    }

    action stepSysFunctionalChains : ModelingStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-08"; :>> label = "Chain the functions end to end"; }
        attribute :>> stage = WorkflowStageKind::functional;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = systemArchitect;
        ref :>> guideViewpoint = vpFunctionalFlow;
        attribute :>> objectiveDescription = "A functional chain is the end-to-end path one use case needs; it sets the latency and safety budget.";
        attribute :>> entryCriteria = "Functions exist.";
        attribute :>> exitCriteria = "Each function is in a chain.";
    }
    #DoneWhen dependency from stepSysFunctionalChains to memo_rules_closure_functional::FunctionInChainRule;

    // Recommended order: which step feeds which. It never holds a step back.
    first stepSysScenarios then stepSysFunctional;
    first stepSysFunctional then stepSysFunctionalExchanges;
    first stepSysFunctionalExchanges then stepSysFunctionalChains;
}
