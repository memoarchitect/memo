// Every view of the diagram gallery, in one package.
//
// Each sample's model content lives in its own file and package, next to
// this one, and is imported below. The views are gathered here so the
// explorer lists them together under each diagram-type viewpoint: a SysML
// root package is declared once, in one file, so a shared `diagram_samples`
// package cannot be split across the sample files themselves.
package diagram_samples {
    private import memo::*;
    private import ScalarValues::*;
    private import activity_example::*;
    private import memo_examples_sysml_diagram_samples_samples_action_flow_view::laneA;
    private import memo_examples_sysml_diagram_samples_samples_action_flow_view::laneB;
    private import memo_examples_sysml_diagram_samples_samples_action_flow_view::sampleActionFlow;
    private import memo_examples_sysml_diagram_samples_samples_browser_view::controlSystem;
    private import memo_examples_sysml_diagram_samples_samples_browser_view::maintenanceEngineer;
    private import memo_examples_sysml_diagram_samples_samples_browser_view::monitorStatus;
    private import memo_examples_sysml_diagram_samples_samples_browser_view::remoteMonitor;
    private import memo_examples_sysml_diagram_samples_samples_browser_view::runDiagnostics;
    private import memo_examples_sysml_diagram_samples_samples_browser_view::startSystem;
    private import memo_examples_sysml_diagram_samples_samples_browser_view::systemOperator;
    private import memo_examples_sysml_diagram_samples_samples_context_view::biomedTech;
    private import memo_examples_sysml_diagram_samples_samples_context_view::homeContext;
    private import memo_examples_sysml_diagram_samples_samples_context_view::infusionSystem;
    private import memo_examples_sysml_diagram_samples_samples_context_view::pharmacySystem;
    private import memo_examples_sysml_diagram_samples_samples_functional_flow_view::fxDeliveryFlow;
    private import memo_examples_sysml_diagram_samples_samples_functional_flow_view::fxPumpSystem;
    private import memo_examples_sysml_diagram_samples_samples_grid_view::fmAirSensorSilent;
    private import memo_examples_sysml_diagram_samples_samples_grid_view::fmMotorRunaway;
    private import memo_examples_sysml_diagram_samples_samples_grid_view::fmOcclusionDrift;
    private import memo_examples_sysml_diagram_samples_samples_interconnection_view::coffeeMachine;
    private import memo_examples_sysml_diagram_samples_samples_interconnection_view::cup;
    private import memo_examples_sysml_diagram_samples_samples_interconnection_view::waterSupply;
    private import memo_examples_sysml_diagram_samples_samples_drill_down_view::DrillCalibrate;
    private import memo_examples_sysml_diagram_samples_samples_drill_down_view::DrillGearbox;
    private import memo_examples_sysml_diagram_samples_samples_drill_down_view::drive;
    private import memo_examples_sysml_diagram_samples_samples_drill_down_view::servicing;
    private import memo_examples_sysml_diagram_samples_samples_operational_behaviour_view::opCareSystem;
    private import memo_examples_sysml_diagram_samples_samples_operational_behaviour_view::opSetupFlow;
    private import memo_examples_sysml_diagram_samples_samples_package_view::domain;
    private import memo_examples_sysml_diagram_samples_samples_package_view::infrastructure;
    private import memo_examples_sysml_diagram_samples_samples_package_view::presentation;
    private import memo_examples_sysml_diagram_samples_samples_requirements_view::needSafeTherapy;
    private import memo_examples_sysml_diagram_samples_samples_requirements_view::needTimelyAlarms;
    private import memo_examples_sysml_diagram_samples_samples_requirements_view::reqAlarmLoudness;
    private import memo_examples_sysml_diagram_samples_samples_requirements_view::reqDoseLimit;
    private import memo_examples_sysml_diagram_samples_samples_requirements_view::reqOcclusionAlarm;
    private import memo_examples_sysml_diagram_samples_samples_sequence_view::errorHandling;
    private import memo_examples_sysml_diagram_samples_samples_sequence_view::monitorLoop;
    private import memo_examples_sysml_diagram_samples_samples_sequence_view::pumpController;
    private import memo_examples_sysml_diagram_samples_samples_sequence_view::pumpMechanism;
    private import memo_examples_sysml_diagram_samples_samples_sequence_view::startInfusion;
    private import memo_examples_sysml_diagram_samples_samples_state_transition_view::pumpModes;
    private import memo_examples_sysml_diagram_samples_samples_tree_view::rootA;
    private import memo_examples_sysml_diagram_samples_samples_use_case_view::Specialization;
    private import memo_examples_sysml_diagram_samples_samples_use_case_view::configureTherapy;
    private import memo_examples_sysml_diagram_samples_samples_use_case_view::documentTreatment;
    private import memo_examples_sysml_diagram_samples_samples_use_case_view::maintainDevice;
    private import memo_examples_sysml_diagram_samples_samples_use_case_view::nursingStaff;
    private import memo_examples_sysml_diagram_samples_samples_use_case_view::reviewStatus;
    private import memo_examples_sysml_diagram_samples_samples_use_case_view::serviceTechnician;
    private import memo_examples_sysml_diagram_samples_samples_use_case_view::validateTherapySettings;
    private import memo_examples_sysml_diagram_samples_samples_structure_view::Kettle;
    private import memo_examples_sysml_diagram_samples_samples_structure_view::KettleBody;
    private import memo_examples_sysml_diagram_samples_samples_structure_view::KettleFastHeater;
    private import memo_examples_sysml_diagram_samples_samples_structure_view::KettleHeater;
    private import memo_examples_sysml_diagram_samples_samples_structure_view::fnBoilWater;
    private import memo_examples_sysml_diagram_samples_samples_structure_view::travelKettle;
    private import memo_examples_sysml_diagram_samples_samples_connector_view::chargingStation;
    private import memo_examples_sysml_diagram_samples_samples_connector_view::connectorLegend;
    private import memo_examples_sysml_diagram_samples_samples_connector_view::gridSupply;
    private import memo_examples_sysml_diagram_samples_samples_connector_view::roleLegend;
    private import memo_examples_sysml_diagram_samples_samples_connector_view::vehicle;
    private import memo_examples_sysml_diagram_samples_samples_containment_view::controlCabinet;
    private import memo_examples_sysml_diagram_samples_samples_containment_view::greenhouse;
    private import memo_examples_sysml_diagram_samples_samples_containment_view::growingArea;
    private import memo_examples_sysml_diagram_samples_samples_nested_system_view::kiln;
    private import memo_examples_sysml_diagram_samples_samples_behavior_tree_view::robotPlanner;
    private import memo_examples_sysml_diagram_samples_samples_parametric_view::leakGuard;
    private import memo_examples_sysml_diagram_samples_samples_activity_lanes_view::checker;
    private import memo_examples_sysml_diagram_samples_samples_activity_lanes_view::labelPrinter;
    private import memo_examples_sysml_diagram_samples_samples_activity_lanes_view::packParcel;
    private import memo_examples_sysml_diagram_samples_samples_activity_lanes_view::packer;
    private import memo_examples_sysml_diagram_samples_samples_state_labels_view::doorModes;
    private import memo_examples_sysml_diagram_samples_samples_sequence_fragments_view::buyTicket;
    private import memo_examples_sysml_diagram_samples_samples_sequence_fragments_view::buyTicketScenario;
    private import memo_examples_sysml_diagram_samples_samples_sequence_fragments_view::discountOffered;
    private import memo_examples_sysml_diagram_samples_samples_sequence_fragments_view::enterBuilding;
    private import memo_examples_sysml_diagram_samples_samples_sequence_fragments_view::gate;
    private import memo_examples_sysml_diagram_samples_samples_sequence_fragments_view::issueTogether;
    private import memo_examples_sysml_diagram_samples_samples_sequence_fragments_view::kiosk;
    private import memo_examples_sysml_diagram_samples_samples_sequence_fragments_view::paymentRefused;
    private import memo_examples_sysml_diagram_samples_samples_sequence_fragments_view::paymentService;
    private import memo_examples_sysml_diagram_samples_samples_sequence_fragments_view::visitor;
    private import memo_examples_sysml_diagram_samples_samples_use_case_levels_view::addBook;
    private import memo_examples_sysml_diagram_samples_samples_use_case_levels_view::borrowBook;
    private import memo_examples_sysml_diagram_samples_samples_use_case_levels_view::findBook;
    private import memo_examples_sysml_diagram_samples_samples_use_case_levels_view::identifyReader;
    private import memo_examples_sysml_diagram_samples_samples_use_case_levels_view::librarian;
    private import memo_examples_sysml_diagram_samples_samples_use_case_levels_view::libraryService;
    private import memo_examples_sysml_diagram_samples_samples_use_case_levels_view::reader;
    private import memo_examples_sysml_diagram_samples_samples_use_case_levels_view::reserveBook;
    private import memo_examples_sysml_diagram_samples_samples_use_case_levels_view::returnBook;
    private import memo_examples_sysml_diagram_samples_samples_context_sides_view::forecastService;
    private import memo_examples_sysml_diagram_samples_samples_context_sides_view::installer;
    private import memo_examples_sysml_diagram_samples_samples_context_sides_view::mountainSite;
    private import memo_examples_sysml_diagram_samples_samples_context_sides_view::observer;
    private import memo_examples_sysml_diagram_samples_samples_context_sides_view::radioRules;
    private import memo_examples_sysml_diagram_samples_samples_context_sides_view::timeServer;
    private import memo_examples_sysml_diagram_samples_samples_context_sides_view::weatherStation;
    private import memo_examples_sysml_diagram_samples_samples_risk_view::cStuckRelay;
    private import memo_examples_sysml_diagram_samples_samples_risk_view::hmBurn;
    private import memo_examples_sysml_diagram_samples_samples_risk_view::hsTouch;
    private import memo_examples_sysml_diagram_samples_samples_risk_view::hzHotSurface;
    private import memo_examples_sysml_diagram_samples_samples_risk_view::rcHotLamp;
    private import memo_examples_sysml_diagram_samples_samples_risk_view::rcThermalFuse;
    private import memo_examples_sysml_diagram_samples_samples_threat_model_view::firmwareImage;
    private import memo_examples_sysml_diagram_samples_samples_threat_model_view::remoteAttacker;
    private import memo_examples_sysml_diagram_samples_samples_threat_model_view::signatureCheck;
    private import memo_examples_sysml_diagram_samples_samples_threat_model_view::tamperedUpdate;
    private import memo_examples_sysml_diagram_samples_samples_threat_model_view::unsignedImage;
    private import memo_examples_sysml_diagram_samples_samples_threat_model_view::updatePort;
    private import memo_examples_sysml_diagram_samples_samples_trace_view::fan;
    private import memo_examples_sysml_diagram_samples_samples_trace_view::fnSelectSpeed;
    private import memo_examples_sysml_diagram_samples_samples_trace_view::fnTurnBlades;
    private import memo_examples_sysml_diagram_samples_samples_trace_view::needQuiet;
    private import memo_examples_sysml_diagram_samples_samples_trace_view::reqNoise;
    private import memo_examples_sysml_diagram_samples_samples_trace_view::reqSpeed;
    private import memo_examples_sysml_diagram_samples_samples_trace_view::vcNoise;
    private import memo_examples_sysml_diagram_samples_samples_screen_view::timerCapture;
    private import memo_examples_sysml_diagram_samples_samples_screen_view::timerScreen;
    private import memo_examples_sysml_diagram_samples_samples_screen_view::timerSettingsScreen;
    private import memo_viewpoints_definitions_layout::*;

    // ─── action flow view ────────────────────────────────────────────────

    // Child action-flow view — the process composite action's own steps. Its
    // subject is `sampleActionFlow.process`, so the parent action-flow shows a
    // "navigate to view" button on the Process node.
    view processStepsDetail : MemoActionFlowView {
        expose sampleActionFlow::process::**;
        attribute depth = 2;
        @MemoIdentity { :>> shortDescription = "Internal steps of the Process action — step A through C."; }
        ref :>> viewpointDefinition = functionalViewpoint;
    }

    view therapySessionFlow : MemoActionFlowView {
        expose sampleActionFlow::**;
        expose laneA;
        expose laneB;
        attribute depth = 2;
        @MemoIdentity { :>> shortDescription = "Dummy actions, typed item flows, successions, and a composite action for renderer development."; }
        ref :>> viewpointDefinition = functionalViewpoint;
    }

    // ─── browser view ────────────────────────────────────────────────────

    view operationalBrowserTree : MemoBrowserView {
        expose memo_examples_sysml_diagram_samples_samples_browser_view::controlSystem::**;
        expose systemOperator;
        expose maintenanceEngineer;
        expose remoteMonitor;
        expose startSystem::**;
        expose runDiagnostics::**;
        expose monitorStatus::**;
        @MemoIdentity { :>> shortDescription = "Browser membership tree showing operational entities, actors, and use cases — demonstrates the browser view kind with mixed element types."; }
        ref :>> viewpointDefinition = operationalViewpoint;
        // The kinds below are what can be drawn here; only what is exposed is shown.
        attribute :>> autoPopulate = false;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("OperationalEntity", "User", "UseCase");
            attribute :>> includeRelationshipKinds = ("Composes", "ParticipatesIn");
        }
    }

    // ─── context view ────────────────────────────────────────────────────

    view systemContextDiagram : MemoContextView {
        expose infusionSystem;
        ref :>> subjectElement = infusionSystem;
        // Qualified because three samples each declare an actor called
        // `clinician` and two declare a `patient`: each sample is standalone,
        // which is the point of a gallery. A bare name would name all of them.
        expose memo_examples_sysml_diagram_samples_samples_context_view::clinician;
        expose memo_examples_sysml_diagram_samples_samples_context_view::patient;
        expose biomedTech;
        expose pharmacySystem;
        expose homeContext;
        attribute depth = 1;
        @MemoIdentity { :>> shortDescription = "Operational system context: one black-box system boundary, its external people, peer systems, operating environment, and named boundary-crossing interactions."; }
        ref :>> viewpointDefinition = contextViewpoint;
        part :>> selectionQuery {
            attribute :>> includeRelationshipKinds = ("InteractsInContext");
        }
    }

    // ─── functional flow view ────────────────────────────────────────────

    view medicationDeliveryFlow : MemoFunctionalFlowView {
        expose fxDeliveryFlow::**;
        expose fxPumpSystem::**;
        attribute depth = 2;
        @MemoIdentity { :>> shortDescription = "Component behaviour: functions in swimlanes per realising component, typed data/energy/material flows, a fork/join for concurrent occlusion monitoring, and a composite 'Deliver Medication' valve sub-flow (double-click to drill in)."; }
        ref :>> viewpointDefinition = functionalViewpoint;
    }

    // ─── grid view ───────────────────────────────────────────────────────

    view failureModeGrid : MemoFmeaView {
        expose fmMotorRunaway::**;
        expose fmAirSensorSilent::**;
        expose fmOcclusionDrift::**;
        attribute depth = 2;
        @MemoIdentity { :>> shortDescription = "Three FailureMode rows rendered as an FMEA worksheet table — one section, columns auto-derived from the attributes the rows carry."; }
        ref :>> viewpointDefinition = logicalArchitectureViewpoint;
        // The kinds below are what can be drawn here; only what is exposed is shown.
        attribute :>> autoPopulate = false;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("FailureMode");
        }
    }

    // ─── interconnection view ────────────────────────────────────────────

    // Child IBD view — the heater assembly's own internal wiring. Its subject
    // is `heaterAssembly`, so the parent IBD shows a "navigate to view" button
    // on the Thermal Control Assembly part.
    view heaterAssemblyIBD : MemoInternalBlockView {
        expose coffeeMachine::heaterAssembly::**;
        attribute depth = 2;
        @MemoIdentity { :>> shortDescription = "Internal wiring of the Thermal Control Assembly — heating element and its status output."; }
        attribute :>> rendererProfile = "ibd";
        ref :>> viewpointDefinition = logicalArchitectureViewpoint;
        part :>> selectionQuery {
            attribute :>> includeRelationshipKinds = ("Composes", "flow", "bind");
        }
    }

    view heatingElementIBD : MemoInternalBlockView {
        expose coffeeMachine::heaterAssembly::heatingElement::**;
        attribute depth = 2;
        @MemoIdentity { :>> shortDescription = "Third-level IBD — resistive coil and temperature sensor inside the heating element."; }
        attribute :>> rendererProfile = "ibd";
        ref :>> viewpointDefinition = logicalArchitectureViewpoint;
        part :>> selectionQuery {
            attribute :>> includeRelationshipKinds = ("Composes", "flow", "bind");
        }
    }

    view beverageMachineIBD : MemoInternalBlockView {
        expose coffeeMachine::**;
        expose waterSupply::**;
        expose cup::**;
        attribute depth = 2;
        @MemoIdentity { :>> shortDescription = "Balanced internal architecture with readable boundary ports, nested service diagnostics, and external water and beverage interfaces."; }
        // The dedicated IBD renderer (Base -> Ibd class hierarchy): square
        // wall ports, orange-in/green-out, solid grabbable nested-connector
        // housings, orthogonal crossing-bridge routing, monochrome shading.
        attribute :>> rendererProfile = "ibd";
        ref :>> subjectElement = coffeeMachine;
        ref :>> viewpointDefinition = logicalArchitectureViewpoint;
        part :>> selectionQuery {
            attribute :>> includeRelationshipKinds = ("Composes", "flow", "bind");
        }
    }

    // ─── operational behaviour view ──────────────────────────────────────

    view clinicalSetupActivity : MemoOperationalFlowView {
        expose opSetupFlow::**;
        expose opCareSystem::**;
        attribute depth = 2;
        @MemoIdentity { :>> shortDescription = "Operational activity across clinical roles with concurrent preparation and a composite therapy step."; }
        ref :>> viewpointDefinition = functionalViewpoint;
    }

    // ─── package view ────────────────────────────────────────────────────

    view threeLayerPackages : MemoBrowserView {
        expose presentation::**;
        expose domain::**;
        expose infrastructure::**;
        attribute depth = 2;
        @MemoIdentity { :>> shortDescription = "Three-layer package overview — presentation, domain, infrastructure — rendered as a browser membership tree."; }
        ref :>> viewpointDefinition = operationalViewpoint;
        part :>> selectionQuery {
            attribute :>> includeRelationshipKinds = ("Composes");
        }
    }

    // ─── requirements view ───────────────────────────────────────────────

    view needsToRequirements : MemoRequirementsView {
        expose needSafeTherapy::**;
        expose needTimelyAlarms::**;
        expose reqDoseLimit;
        expose reqOcclusionAlarm;
        expose reqAlarmLoudness;
        attribute depth = 1;
        @MemoIdentity { :>> shortDescription = "Stakeholder needs deriving into system requirements, wired by DerivesFrom trace edges."; }
        ref :>> viewpointDefinition = requirementsViewpoint;
        part :>> selectionQuery {
            attribute :>> includeRelationshipKinds = ("DerivesFrom");
        }
    }

    // ─── sequence view ───────────────────────────────────────────────────

    view startInfusionSequence : MemoSequenceView {
        expose startInfusion::**;
        expose memo_examples_sysml_diagram_samples_samples_sequence_view::clinician::**;
        expose pumpController::**;
        expose pumpMechanism::**;
        expose monitorLoop::**;
        expose errorHandling::**;
        attribute depth = 2;
        @MemoIdentity { :>> shortDescription = "Start-infusion sequence with combined fragments — loop for sensor monitoring and alt for error handling."; }
        ref :>> viewpointDefinition = operationalViewpoint;
        // The kinds below are what can be drawn here; only what is exposed is shown.
        attribute :>> autoPopulate = false;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("FunctionalFlow", "LogicalComponent");
        }
    }

    // ─── standard activity view ──────────────────────────────────────────

    view orderFulfillmentActivity : MemoActionFlowView {
        expose FulfillOrder::**;
        attribute depth = 2;
        @MemoIdentity { :>> shortDescription = "Order fulfilment — accept, validate, decide, fork into parallel shipment and invoice, join, notify, send receipt, and terminate."; }
        ref :>> viewpointDefinition = functionalViewpoint;
    }

    // ─── state transition view ───────────────────────────────────────────

    view pumpModeStateMachine : MemoStateTransitionView {
        expose pumpModes::**;
        attribute depth = 2;
        @MemoIdentity { :>> shortDescription = "A pump-mode state machine — Idle, Infusing, Paused, Alarm — where Infusing is a composite state nesting Priming, Delivering and Holding."; }
        ref :>> viewpointDefinition = functionalViewpoint;
        // The kinds below are what can be drawn here; only what is exposed is shown.
        attribute :>> autoPopulate = false;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("StateMachine", "MemoState");
        }
    }

    view infusingSubStates : MemoStateTransitionView {
        expose pumpModes::infusing::**;
        attribute depth = 2;
        @MemoIdentity { :>> shortDescription = "Sub-states of the Infusing composite state — Priming, Delivering, and Holding with their internal transitions."; }
        ref :>> viewpointDefinition = functionalViewpoint;
        // The kinds below are what can be drawn here; only what is exposed is shown.
        attribute :>> autoPopulate = false;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("MemoState");
        }
    }

    // ─── tree view ───────────────────────────────────────────────────────

    view blockDecomposition : MemoBlockDefinitionView {
        expose rootA::**;
        attribute depth = 2;
        @MemoIdentity { :>> shortDescription = "Block decomposition tree — hardware assemblies with varied branch depths."; }
        ref :>> viewpointDefinition = logicalArchitectureViewpoint;
        attribute :>> layoutHint = "tree";
        attribute :>> styleHint = "expanded:memo_examples_sysml_diagram_samples_samples_tree_view::rootA,memo_examples_sysml_diagram_samples_samples_tree_view::rootA::rootB,memo_examples_sysml_diagram_samples_samples_tree_view::rootA::branchA1,memo_examples_sysml_diagram_samples_samples_tree_view::rootA::rootB::branchB1";
        part :>> selectionQuery {
            attribute :>> includeRelationshipKinds = ("Composes");
        }
    }

    // ─── use case view ───────────────────────────────────────────────────

    view deviceUseCases : MemoUseCaseView {
        expose memo_examples_sysml_diagram_samples_samples_use_case_view::patient;
        expose memo_examples_sysml_diagram_samples_samples_use_case_view::clinician;
        expose serviceTechnician;
        expose nursingStaff;
        expose reviewStatus;
        expose configureTherapy;
        expose maintainDevice;
        expose documentTreatment;
        expose validateTherapySettings;
        @MemoIdentity { :>> shortDescription = "Actors outside a device boundary with include, extend, generalization, hierarchy-level, and orthogonal-routing presentation."; }
        ref :>> viewpointDefinition = operationalViewpoint;
        // The kinds below are what can be drawn here; only what is exposed is shown.
        attribute :>> autoPopulate = false;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("UseCase");
            attribute :>> includeRelationshipKinds = ("ParticipatesIn", "IncludesStep", "Specialization");
        }
        attribute :>> layoutHint = "usecase:level=all;edge=rounded";
    }

    // ─── drill-down samples: a usage typed by a definition ───────────────

    view driveOverview : MemoInternalBlockView {
        expose drive;
        expose drive::gearbox;
        expose drive::motor;
        expose drive::controller;
        @MemoIdentity { :>> shortDescription = "Parts typed by definitions: gearbox has its own authored view, motor drills into generated levels, controller has nothing to open."; }
        attribute :>> rendererProfile = "ibd";
        ref :>> viewpointDefinition = logicalArchitectureViewpoint;
        part :>> selectionQuery {
            attribute :>> includeRelationshipKinds = ("Composes", "LogicalConnector");
        }
    }

    view gearboxInside : MemoInternalBlockView {
        expose DrillGearbox::**;
        @MemoIdentity { :>> shortDescription = "The authored view of the gearbox definition; every usage typed by it opens this one."; }
        attribute :>> rendererProfile = "ibd";
        ref :>> viewpointDefinition = logicalArchitectureViewpoint;
        part :>> selectionQuery {
            attribute :>> includeRelationshipKinds = ("Composes", "LogicalConnector");
        }
    }

    view servicingFlow : MemoActionFlowView {
        expose servicing::**;
        @MemoIdentity { :>> shortDescription = "Two composite actions typed by definitions: calibrate has an authored view, confirm drills into generated steps."; }
        ref :>> viewpointDefinition = functionalViewpoint;
    }

    view calibrateDetail : MemoActionFlowView {
        expose DrillCalibrate::**;
        @MemoIdentity { :>> shortDescription = "The authored view of the calibrate definition."; }
        ref :>> viewpointDefinition = functionalViewpoint;
    }

    // ─── structure: trees, tables and packages ───────────────────────────────

    view kettleDefinitions : MemoBlockDefinitionView {
        expose Kettle::**;
        expose KettleHeater::**;
        expose KettleFastHeater::**;
        expose KettleBody::**;
        expose travelKettle::**;
        attribute depth = 3;
        @MemoIdentity { :>> shortDescription = "Block definitions with their ports, a specialization, and a part used three times."; }
        ref :>> subjectElement = travelKettle;
        ref :>> viewpointDefinition = logicalArchitectureViewpoint;
        part :>> selectionQuery { attribute :>> includeElementIds = ("memo_examples_sysml_diagram_samples_samples_structure_view::Kettle", "memo_examples_sysml_diagram_samples_samples_structure_view::KettleHeater", "memo_examples_sysml_diagram_samples_samples_structure_view::KettleFastHeater", "memo_examples_sysml_diagram_samples_samples_structure_view::KettleBody"); }
    }

    view blockContainment : MemoBlockDefinitionView {
        expose rootA::**;
        attribute depth = 3;
        @MemoIdentity { :>> shortDescription = "The decomposition of the tree sample drawn as boxes inside boxes."; }
        ref :>> viewpointDefinition = logicalArchitectureViewpoint;
        attribute :>> layoutHint = "containment";
        part :>> selectionQuery {
            attribute :>> includeRelationshipKinds = ("Composes");
        }
    }

    view blockTable : MemoBlockDefinitionView {
        expose rootA::**;
        attribute depth = 3;
        @MemoIdentity { :>> shortDescription = "The same decomposition as an indented table."; }
        ref :>> viewpointDefinition = logicalArchitectureViewpoint;
        attribute :>> layoutHint = "table";
        part :>> selectionQuery {
            attribute :>> includeRelationshipKinds = ("Composes");
        }
    }

    view partsTree : MemoTreeView {
        expose rootA::**;
        attribute depth = 3;
        @MemoIdentity { :>> shortDescription = "The same parts on a plain tree view."; }
        ref :>> viewpointDefinition = logicalArchitectureViewpoint;
        part :>> selectionQuery {
            attribute :>> includeRelationshipKinds = ("Composes");
        }
    }

    view functionTree : MemoFunctionalTreeView {
        expose fnBoilWater::**;
        attribute depth = 3;
        @MemoIdentity { :>> shortDescription = "Functions broken down three levels deep."; }
        ref :>> viewpointDefinition = functionalViewpoint;
        part :>> selectionQuery {
            attribute :>> includeRelationshipKinds = ("Composes");
        }
    }

    view layerPackageTree : MemoPackageView {
        expose presentation::**;
        expose domain::**;
        expose infrastructure::**;
        attribute depth = 3;
        @MemoIdentity { :>> shortDescription = "Three packages and what each one owns."; }
        ref :>> viewpointDefinition = logicalArchitectureViewpoint;
        part :>> selectionQuery {
            attribute :>> includeRelationshipKinds = ("Composes");
        }
    }

    view kettleOverview : MemoGeneralView {
        expose Kettle::**;
        expose KettleHeater::**;
        expose KettleFastHeater::**;
        expose KettleBody::**;
        expose travelKettle::**;
        expose fnBoilWater;
        attribute depth = 3;
        @MemoIdentity { :>> shortDescription = "Definitions, a usage and a function on one general diagram, with the relationships between them."; }
        ref :>> viewpointDefinition = logicalArchitectureViewpoint;
        part :>> selectionQuery { attribute :>> includeElementIds = ("memo_examples_sysml_diagram_samples_samples_structure_view::Kettle", "memo_examples_sysml_diagram_samples_samples_structure_view::KettleHeater", "memo_examples_sysml_diagram_samples_samples_structure_view::KettleFastHeater", "memo_examples_sysml_diagram_samples_samples_structure_view::KettleBody"); }
    }

    // ─── connectors: every port, line and display setting ────────────────────

    view chargingStationIBD : MemoInternalBlockView {
        expose chargingStation::**;
        expose vehicle::**;
        expose gridSupply::**;
        attribute depth = 3;
        @MemoIdentity { :>> shortDescription = "Every port and connector, one line each: energy, material, control and data flows, bindings, a typed interface, a plain connection, nested ports, styled parts and a part image."; }
        ref :>> subjectElement = chargingStation;
        ref :>> viewpointDefinition = logicalArchitectureViewpoint;
        attribute :>> rendererProfile = "ibd";
        attribute :>> portDisplay = PortDisplayKind::everything;
        attribute :>> connectionDisplay = ConnectionDisplayKind::everything;
        attribute :>> showPortText = true;
        attribute :>> showConnectionText = true;
        part :>> selectionQuery {
            attribute :>> includeRelationshipKinds = ("Composes", "flow", "bind", "interface", "connect");
        }
    }

    view chargingStationPorts : MemoInternalBlockView {
        expose chargingStation::**;
        expose vehicle::**;
        expose gridSupply::**;
        attribute depth = 3;
        @MemoIdentity { :>> shortDescription = "The same station with ports drawn without the ports inside them, no names on ports or lines, and moving flow lines."; }
        ref :>> subjectElement = chargingStation;
        ref :>> viewpointDefinition = logicalArchitectureViewpoint;
        attribute :>> rendererProfile = "ibd";
        attribute :>> portDisplay = PortDisplayKind::ports;
        attribute :>> connectionDisplay = ConnectionDisplayKind::everything;
        attribute :>> showPortText = false;
        attribute :>> showConnectionText = false;
        attribute :>> flowAnimation = true;
        part :>> selectionQuery {
            attribute :>> includeRelationshipKinds = ("Composes", "flow", "bind", "interface", "connect");
        }
    }

    view chargingStationSummary : MemoInternalBlockView {
        expose chargingStation::**;
        expose vehicle::**;
        expose gridSupply::**;
        attribute depth = 3;
        @MemoIdentity { :>> shortDescription = "Ports hidden, and parallel lines between two parts gathered into one line with a count."; }
        ref :>> subjectElement = chargingStation;
        ref :>> viewpointDefinition = logicalArchitectureViewpoint;
        attribute :>> rendererProfile = "ibd";
        attribute :>> portDisplay = PortDisplayKind::hidden;
        attribute :>> connectionDisplay = ConnectionDisplayKind::summary;
        part :>> selectionQuery {
            attribute :>> includeRelationshipKinds = ("Composes", "flow", "bind", "interface", "connect");
        }
    }

    view chargingStationParts : MemoInternalBlockView {
        expose chargingStation::**;
        expose vehicle::**;
        expose gridSupply::**;
        attribute depth = 3;
        @MemoIdentity { :>> shortDescription = "Only the parts, coloured by their role through a legend: ports and connectors are hidden."; }
        ref :>> subjectElement = chargingStation;
        ref :>> viewpointDefinition = logicalArchitectureViewpoint;
        attribute :>> rendererProfile = "reactflow";
        attribute :>> portDisplay = PortDisplayKind::hidden;
        attribute :>> connectionDisplay = ConnectionDisplayKind::hidden;
        ref :>> legend = roleLegend;
        part :>> selectionQuery {
            attribute :>> includeRelationshipKinds = ("Composes", "flow", "bind", "interface", "connect");
        }
    }

    view chargingStationConnectorLegend : MemoInternalBlockView {
        expose chargingStation::**;
        expose vehicle::**;
        expose gridSupply::**;
        attribute depth = 3;
        @MemoIdentity { :>> shortDescription = "Connectors coloured by their type through a legend with solid, dashed and dotted lines, on the renderer that colours lines."; }
        ref :>> subjectElement = chargingStation;
        ref :>> viewpointDefinition = logicalArchitectureViewpoint;
        attribute :>> rendererProfile = "reactflow";
        attribute :>> connectionDisplay = ConnectionDisplayKind::everything;
        ref :>> legend = connectorLegend;
        part :>> selectionQuery {
            attribute :>> includeRelationshipKinds = ("Composes", "flow", "bind", "interface", "connect");
        }
    }

    view chargingStationDirect : MemoInternalBlockView {
        expose chargingStation::**;
        expose vehicle::**;
        expose gridSupply::**;
        attribute depth = 3;
        @MemoIdentity { :>> shortDescription = "Bindings skipped, so a line runs straight to the part that uses it."; }
        ref :>> subjectElement = chargingStation;
        ref :>> viewpointDefinition = logicalArchitectureViewpoint;
        attribute :>> rendererProfile = "ibd";
        attribute :>> bypassBindings = true;
        part :>> selectionQuery {
            attribute :>> includeRelationshipKinds = ("Composes", "flow", "bind", "interface", "connect");
        }
    }

    // ─── containment and parametric ──────────────────────────────────────────

    // A nested system view states its part, and one structure when it shows only
    // that. It exposes nothing else and keeps no layout.
    view kilnNested : MemoNestedSystemView {
        @MemoIdentity { :>> shortDescription = "A system opened level by level: its logical parts, and the hardware and software that realize it."; }
        ref :>> subjectElement = kiln;
        ref :>> viewpointDefinition = logicalArchitectureViewpoint;
    }

    view kilnNestedHardware : MemoNestedSystemView {
        @MemoIdentity { :>> shortDescription = "The same system with its hardware alone."; }
        ref :>> subjectElement = kiln;
        attribute :>> nestedStructure = NestedStructureKind::hardware;
        ref :>> viewpointDefinition = logicalArchitectureViewpoint;
    }

    // A view inside a bigger view. The inside of the firing control is written
    // once, in `firingControlIBD`. `kilnIBD` reuses it, and declares a view of the
    // chamber in its own body. Each of the three names its own part.
    view firingControlIBD : MemoInternalBlockView {
        @MemoIdentity { :>> shortDescription = "The inside of the firing control, on its own."; }
        expose kiln::firingControl::**;
        ref :>> subjectElement = kiln.firingControl;
        ref :>> viewpointDefinition = logicalArchitectureViewpoint;
    }

    view kilnIBD : MemoInternalBlockView {
        @MemoIdentity { :>> shortDescription = "The whole kiln, built from two smaller views."; }
        expose kiln;
        ref :>> subjectElement = kiln;
        ref :>> viewpointDefinition = logicalArchitectureViewpoint;
        ref view controlDetail :> firingControlIBD;
        view chamberDetail : MemoInternalBlockView {
            @MemoIdentity { :>> shortDescription = "The firing chamber and its ports."; }
            expose kiln::chamber::**;
            ref :>> subjectElement = kiln.chamber;
            ref :>> viewpointDefinition = logicalArchitectureViewpoint;
        }
    }

    view greenhouseContainers : MemoContainmentView {
        expose greenhouse::climateController::**;
        expose greenhouse::powerUnit;
        expose greenhouse::humiditySensor::**;
        expose greenhouse::roofFan::**;
        expose greenhouse::waterValve::**;
        expose controlCabinet;
        expose growingArea;
        attribute depth = 3;
        @MemoIdentity { :>> shortDescription = "Components grouped by where they are mounted, with the interfaces that cross between the groups."; }
        ref :>> viewpointDefinition = logicalArchitectureViewpoint;
    }

    view leakGuardBudget : MemoParametricView {
        expose leakGuard::**;
        attribute depth = 3;
        @MemoIdentity { :>> shortDescription = "Two times of a part bound to a constraint that holds them within a limit."; }
        ref :>> viewpointDefinition = logicalArchitectureViewpoint;
        part :>> selectionQuery {
            attribute :>> includeRelationshipKinds = ("Composes", "bind");
        }
    }

    // ─── a layout kept in the view ───────────────────────────────────────────

    view greenhouseArranged : MemoInternalBlockView {
        expose greenhouse::**;
        attribute depth = 3;
        @MemoIdentity { :>> shortDescription = "A diagram arranged by hand: boxes where they were put, two ports held to a wall, lines with their own bends, colours and styles, a coloured box and a note."; }
        ref :>> viewpointDefinition = logicalArchitectureViewpoint;
        attribute :>> rendererProfile = "reactflow";
        @MemoLayout { :>> autoLayout = false; }
        @MemoLayoutNode { :>> element = "memo_examples_sysml_diagram_samples_samples_containment_view::greenhouse"; :>> parentElement = ""; :>> x = 0; :>> y = 0; :>> width = 1250; :>> height = 620; }
        @MemoLayoutNode { :>> element = "memo_examples_sysml_diagram_samples_samples_containment_view::greenhouse::climateController"; :>> parentElement = "memo_examples_sysml_diagram_samples_samples_containment_view::greenhouse"; :>> x = 460; :>> y = 90; :>> width = 300; :>> height = 200; :>> fillColor = "#e6f4ea"; :>> borderColor = "#1e8e3e"; :>> textColor = "#0d652d"; :>> fontSize = 15; :>> fontWeight = 700; }
        @MemoLayoutNode { :>> element = "memo_examples_sysml_diagram_samples_samples_containment_view::greenhouse::humiditySensor"; :>> parentElement = "memo_examples_sysml_diagram_samples_samples_containment_view::greenhouse"; :>> x = 40; :>> y = 90; :>> width = 200; :>> height = 130; }
        @MemoLayoutNode { :>> element = "memo_examples_sysml_diagram_samples_samples_containment_view::greenhouse::powerUnit"; :>> parentElement = "memo_examples_sysml_diagram_samples_samples_containment_view::greenhouse"; :>> x = 40; :>> y = 430; :>> width = 250; :>> height = 110; :>> textAlign = MemoLayoutAlign::center; :>> verticalAlign = MemoLayoutVerticalAlign::middle; }
        @MemoLayoutNode { :>> element = "memo_examples_sysml_diagram_samples_samples_containment_view::greenhouse::roofFan"; :>> parentElement = "memo_examples_sysml_diagram_samples_samples_containment_view::greenhouse"; :>> x = 960; :>> y = 90; :>> width = 250; :>> height = 130; }
        @MemoLayoutNode { :>> element = "memo_examples_sysml_diagram_samples_samples_containment_view::greenhouse::waterValve"; :>> parentElement = "memo_examples_sysml_diagram_samples_samples_containment_view::greenhouse"; :>> x = 960; :>> y = 400; :>> width = 250; :>> height = 130; :>> opacity = 0.75; }
        @MemoLayoutPortWall { :>> portId = "memo_examples_sysml_diagram_samples_samples_containment_view::greenhouse::climateController::valveCommandOut"; :>> wall = MemoLayoutSide::bottom; }
        @MemoLayoutPortWall { :>> portId = "memo_examples_sysml_diagram_samples_samples_containment_view::greenhouse::waterValve::valveCommandIn"; :>> wall = MemoLayoutSide::top; }
        @MemoLayoutNote { :>> noteId = "placement"; :>> noteKind = "note"; :>> x = 440; :>> y = 440; :>> width = 300; :>> height = 90; :>> text = "The valve sits by the water inlet, away from the fan."; :>> fillColor = "#fff8e1"; }
        @MemoLayoutEdge { :>> edge = "memo_examples_sysml_diagram_samples_samples_containment_view::fanLink"; :>> color = "#1a73e8"; :>> strokeWidth = 3; :>> labelVisible = false; :>> lineStyle = MemoLayoutLineStyle::dashed; :>> route = (760, 166, 960, 166); :>> attachment = "0f650c6a"; :>> sourceSide = MemoLayoutSide::right; :>> targetSide = MemoLayoutSide::left; :>> manualRoute = true; }
        @MemoLayoutEdge { :>> edge = "memo_examples_sysml_diagram_samples_samples_containment_view::humidityLink"; :>> route = (240, 166, 460, 166); :>> attachment = "acfcc0d4"; :>> sourceSide = MemoLayoutSide::right; :>> targetSide = MemoLayoutSide::left; :>> manualRoute = true; }
        @MemoLayoutEdge { :>> edge = "memo_examples_sysml_diagram_samples_samples_containment_view::valveLink"; :>> color = "#b06000"; :>> strokeWidth = 2; :>> lineStyle = MemoLayoutLineStyle::dotted; :>> route = (626, 293, 626, 350, 1043, 350, 1043, 403); :>> attachment = "ea56bc1a"; :>> sourceSide = MemoLayoutSide::bottom; :>> targetSide = MemoLayoutSide::top; :>> manualRoute = true; }
        part :>> selectionQuery {
            attribute :>> includeRelationshipKinds = ("Composes", "flow", "bind", "interface", "connect");
        }
    }

    // ─── activity: lanes, stages and loops ───────────────────────────────────

    view packParcelFlow : MemoActivityView {
        expose packParcel::**;
        expose packer;
        expose checker;
        expose labelPrinter;
        attribute depth = 3;
        @MemoIdentity { :>> shortDescription = "Lanes by performer, a step two people share, a step nobody is given, stages, a check that sends the work back, and items named on the lines."; }
        ref :>> viewpointDefinition = functionalViewpoint;
        attribute :>> showConnectionText = true;
    }

    view packParcelTable : MemoActionFlowView {
        expose packParcel::**;
        expose packer;
        expose checker;
        expose labelPrinter;
        attribute depth = 3;
        @MemoIdentity { :>> shortDescription = "The same flow as a table of steps."; }
        ref :>> viewpointDefinition = functionalViewpoint;
        attribute :>> layoutHint = "table";
    }

    view customerPurchase : MemoActionFlowView {
        expose CustomerProcess::**;
        attribute depth = 3;
        @MemoIdentity { :>> shortDescription = "Three guarded decisions, a loop back to browsing, and three different ends."; }
        ref :>> viewpointDefinition = functionalViewpoint;
    }

    // ─── state labels ────────────────────────────────────────────────────────

    view doorStateMachine : MemoStateTransitionView {
        expose doorModes::**;
        attribute depth = 3;
        @MemoIdentity { :>> shortDescription = "Triggers, guards and effects on transitions, a transition to the same state, states three levels deep, and a transition with nothing but its name."; }
        ref :>> viewpointDefinition = functionalViewpoint;
    }

    // ─── sequence fragments ──────────────────────────────────────────────────

    view ticketSequence : MemoSequenceView {
        expose buyTicket::**;
        expose buyTicketScenario;
        expose enterBuilding::**;
        expose visitor;
        expose kiosk;
        expose paymentService;
        expose gate;
        expose discountOffered;
        expose paymentRefused;
        expose issueTogether;
        attribute depth = 3;
        @MemoIdentity { :>> shortDescription = "Two chains on one diagram with optional, break and parallel fragments, messages that name an item, and the scenario one chain realizes."; }
        ref :>> viewpointDefinition = operationalViewpoint;
    }

    // ─── use case levels and line styles ─────────────────────────────────────

    view libraryUseCases : MemoUseCaseView {
        expose findBook;
        expose borrowBook;
        expose returnBook;
        expose reserveBook;
        expose addBook;
        expose identifyReader;
        expose reader;
        expose librarian;
        expose libraryService;
        attribute depth = 3;
        @MemoIdentity { :>> shortDescription = "The five top-level cases only, with straight lines. The case two of them include is hidden."; }
        ref :>> viewpointDefinition = operationalViewpoint;
        attribute :>> layoutHint = "usecase:level=0;edge=straight";
        attribute :>> autoPopulate = false;
        part :>> selectionQuery {
            attribute :>> includeRelationshipKinds = ("ParticipatesIn", "IncludesStep");
        }
    }

    view libraryUseCasesOrthogonal : MemoUseCaseView {
        expose findBook;
        expose borrowBook;
        expose returnBook;
        expose reserveBook;
        expose addBook;
        expose identifyReader;
        expose reader;
        expose librarian;
        expose libraryService;
        attribute depth = 3;
        @MemoIdentity { :>> shortDescription = "Every level, with right-angled lines."; }
        ref :>> viewpointDefinition = operationalViewpoint;
        attribute :>> layoutHint = "usecase:level=all;edge=orthogonal";
        attribute :>> autoPopulate = false;
        part :>> selectionQuery {
            attribute :>> includeRelationshipKinds = ("ParticipatesIn", "IncludesStep");
        }
    }

    view libraryUseCasesCurved : MemoUseCaseView {
        expose findBook;
        expose borrowBook;
        expose returnBook;
        expose reserveBook;
        expose addBook;
        expose identifyReader;
        expose reader;
        expose librarian;
        expose libraryService;
        attribute depth = 3;
        @MemoIdentity { :>> shortDescription = "Every level, with curved lines."; }
        ref :>> viewpointDefinition = operationalViewpoint;
        attribute :>> layoutHint = "usecase:level=all;edge=curved";
        attribute :>> autoPopulate = false;
        part :>> selectionQuery {
            attribute :>> includeRelationshipKinds = ("ParticipatesIn", "IncludesStep");
        }
    }

    view libraryUseCasesArc : MemoUseCaseView {
        expose findBook;
        expose borrowBook;
        expose returnBook;
        expose reserveBook;
        expose addBook;
        expose identifyReader;
        expose reader;
        expose librarian;
        expose libraryService;
        attribute depth = 3;
        @MemoIdentity { :>> shortDescription = "Every level, with arcs."; }
        ref :>> viewpointDefinition = operationalViewpoint;
        attribute :>> layoutHint = "usecase:level=all;edge=arc";
        attribute :>> autoPopulate = false;
        part :>> selectionQuery {
            attribute :>> includeRelationshipKinds = ("ParticipatesIn", "IncludesStep");
        }
    }

    // ─── context: every side of the boundary ─────────────────────────────────

    view weatherStationContext : MemoContextView {
        expose weatherStation;
        expose observer;
        expose installer;
        expose forecastService;
        expose timeServer;
        expose mountainSite;
        expose radioRules;
        attribute depth = 3;
        @MemoIdentity { :>> shortDescription = "One system with people, external systems, its surroundings and an imposed condition, two to a side where there are two."; }
        ref :>> viewpointDefinition = contextViewpoint;
        ref :>> subjectElement = weatherStation;
        part :>> selectionQuery {
            attribute :>> includeRelationshipKinds = ("InteractsInContext");
        }
    }

    // A project's own kind of context view. It specializes MemoContextView, so
    // it is drawn as a context diagram and listed under its own name.
    view def PeopleContextView :> MemoContextView {
        @MemoIdentity { :>> label = "People context view"; }
    }

    view weatherStationPeople : PeopleContextView {
        expose weatherStation;
        expose observer;
        expose installer;
        attribute depth = 3;
        @MemoIdentity { :>> shortDescription = "Only the people around the system, on a view kind this project defines."; }
        ref :>> viewpointDefinition = contextViewpoint;
        ref :>> subjectElement = weatherStation;
        part :>> selectionQuery {
            attribute :>> includeRelationshipKinds = ("InteractsInContext");
        }
    }

    // ─── risk and threat model ───────────────────────────────────────────────

    view hotPlateRisk : MemoRiskView {
        expose cStuckRelay;
        expose hzHotSurface;
        expose hsTouch;
        expose hmBurn;
        expose rcThermalFuse;
        expose rcHotLamp;
        attribute depth = 3;
        @MemoIdentity { :>> shortDescription = "From cause to harm, with the two controls that break the chain."; }
        ref :>> viewpointDefinition = riskViewpoint;
    }

    view updateThreatModel : MemoThreatModelView {
        expose firmwareImage;
        expose updatePort;
        expose tamperedUpdate;
        expose remoteAttacker;
        expose unsignedImage;
        expose signatureCheck;
        attribute depth = 3;
        @MemoIdentity { :>> shortDescription = "An asset, how it is reached, who would attack it and how, and what stops them."; }
        ref :>> viewpointDefinition = cybersecurityViewpoint;
    }

    // ─── tables and matrices ─────────────────────────────────────────────────

    view requirementGrid : MemoGridView {
        expose needQuiet;
        expose reqNoise;
        expose reqSpeed;
        attribute depth = 3;
        @MemoIdentity { :>> shortDescription = "A plain grid: one section for each kind, columns from the attributes the rows carry."; }
        ref :>> viewpointDefinition = requirementsViewpoint;
    }

    view fanRequirementsTrace : MemoRequirementsTraceView {
        expose needQuiet;
        expose reqNoise;
        expose reqSpeed;
        expose fan::**;
        expose vcNoise;
        attribute depth = 3;
        @MemoIdentity { :>> shortDescription = "Each requirement with what it comes from, what meets it and what verifies it."; }
        ref :>> viewpointDefinition = requirementsViewpoint;
        part :>> selectionQuery {
            attribute :>> includeRelationshipKinds = ("DerivesFrom", "satisfiedBy", "verifiedBy");
        }
    }

    view fanAllocation : MemoAllocationView {
        expose fnSelectSpeed;
        expose fnTurnBlades;
        expose fan::**;
        attribute depth = 3;
        @MemoIdentity { :>> shortDescription = "Which part carries out each function."; }
        ref :>> viewpointDefinition = logicalArchitectureViewpoint;
        part :>> selectionQuery {
            attribute :>> includeRelationshipKinds = ("allocatedTo");
        }
    }

    view fanVerificationMatrix : MemoTraceabilityMatrixView {
        @MemoIdentity { :>> shortDescription = "Every requirement in this project, found by a query, against one verification case picked by hand."; }
        ref :>> viewpointDefinition = requirementsViewpoint;
        part :>> rowAxis { attribute :>> query = "kind: Requirement"; }
        part :>> columnAxis { attribute :>> includeElementIds = ("memo_examples_sysml_diagram_samples_samples_trace_view::vcNoise"); }
        attribute :>> linkTypes = ("verifiedBy");
    }

    view fanDependencyMatrix : MemoDependencyMatrixView {
        @MemoIdentity { :>> shortDescription = "How the parts of the fan depend on each other, nested by composition, in one named group, with the motor marked as critical."; }
        ref :>> viewpointDefinition = logicalArchitectureViewpoint;
        part :>> axis { attribute :>> includeElementIds = ("memo_examples_sysml_diagram_samples_samples_trace_view::fan", "memo_examples_sysml_diagram_samples_samples_trace_view::fan::fanMotor", "memo_examples_sysml_diagram_samples_samples_trace_view::fan::fanControl", "memo_examples_sysml_diagram_samples_samples_trace_view::fan::fanBlades"); }
        attribute :>> dependencyTypes = ("logicalConnector");
        attribute :>> containmentTypes = ("composes");
        attribute :>> symmetric = false;
        attribute :>> ordering = MatrixOrderingKind::partition;
        part fanGroup : MemoMatrixGroup :> groups {
            attribute :>> groupName = "Fan";
            attribute :>> groupedBy = MatrixGroupKind::owningPackage;
            attribute :>> expression = "memo_examples_sysml_diagram_samples_samples_trace_view";
        }
        part :>> criticalElements { attribute :>> includeElementIds = ("memo_examples_sysml_diagram_samples_samples_trace_view::fan::fanMotor"); }
    }

    // ─── screen layout ───────────────────────────────────────────────────────

    view timerScreenLayout : MemoScreenLayoutView {
        expose timerCapture;
        expose timerScreen::**;
        expose timerSettingsScreen;
        attribute depth = 3;
        @MemoIdentity { :>> shortDescription = "A captured screen with its regions drawn over it, and a button that opens another screen."; }
        ref :>> viewpointDefinition = uiLayoutViewpoint;
    }

    // ─── behavior tree ───────────────────────────────────────────────────────

    view returnToDockBT : MemoBehaviorTreeView {
        @MemoIdentity { :>> shortDescription = "A behavior tree that checks docking, retries driving home, and falls back to a subtree."; }
        ref :>> subjectElement = robotPlanner.returnToDock;
        ref :>> viewpointDefinition = logicalArchitectureViewpoint;
    }

    view callForHelpBT : MemoBehaviorTreeView {
        @MemoIdentity { :>> shortDescription = "The subtree called when returning to the dock fails."; }
        ref :>> subjectElement = robotPlanner.callForHelp;
        ref :>> viewpointDefinition = logicalArchitectureViewpoint;
    }
}
