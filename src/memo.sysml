// The whole ontology under one name. A model needs this one import, whichever package declares a type:
//
//     private import memo::*;
//
package memo {
    private import ScalarValues::*;

    public import memo_core_enumerations::*;
    public import memo_core_dimensions::*;
    public import memo_core_terminology::*;
    public import memo_core_elements::*;
    public import memo_core_relationships::*;
    public import memo_core_annotations::*;
    public import memo_core_stdlib_quantities::*;
    public import memo_core_stdlib_money::*;
    public import memo_core_stdlib_analysis::*;

    public import memo_architecture_operational_context_actors::*;
    public import memo_architecture_description::*;
    public import memo_architecture_operational_context_use_context::*;
    public import memo_assurance_requirements_needs::*;
    public import memo_architecture_operational_use_cases::*;
    public import memo_architecture_operational_activities::*;
    public import memo_architecture_operational_workflows::*;
    public import memo_architecture_operational_scenarios::*;
    public import memo_architecture_operational_rollups::*;
    public import memo_assurance_human_factors::*;
    public import memo_architecture_implementation_ui::*;
    public import memo_architecture_operational_structure::*;
    public import memo_assurance_requirements::*;
    public import memo_architecture_functional_functions::*;
    public import memo_architecture_logical_structure::*;
    public import memo_architecture_functional_behavior::*;
    public import memo_architecture_logical_behavior::*;
    public import memo_architecture_implementation_software_structure::*;
    public import memo_architecture_implementation_software_runtime::*;
    public import memo_architecture_implementation_software_interfaces::*;
    public import memo_architecture_realization_deployment::*;
    public import memo_architecture_implementation_hardware_structure::*;
    public import memo_architecture_implementation_hardware_interfaces::*;
    public import memo_architecture_functional_constraints::*;
    public import memo_assurance_risk::*;
    public import memo_assurance_cybersecurity::*;
    public import memo_assurance_verification_validation::*;
    public import memo_assurance_verification_validation_clinical_evaluation::*;
    public import memo_architecture_realization_physical::*;
    public import memo_assurance_risk_analysis::*;
    public import memo_assurance_risk_extended::*;
    public import memo_assurance_risk_postmarket_surveillance::*;
    public import memo_assurance_quality_gates::*;
    public import memo_architecture_decisions::*;
    public import memo_architecture_variability::*;

    public import memo_viewpoints_definitions::*;
    public import memo_viewpoints_matrix::*;
    public import memo_viewpoints_stakeholders_concerns::*;
    public import memo_viewpoints_catalog::*;
    public import memo_viewpoints_context_context_viewpoint::*;
    public import memo_viewpoints_context_views_system_context_view::*;
    public import memo_viewpoints_operational_operational_viewpoint::*;
    public import memo_viewpoints_operational_views_use_case_view::*;
    public import memo_viewpoints_requirements_requirements_viewpoint::*;
    public import memo_viewpoints_requirements_views_requirements_traceability_view::*;
    public import memo_viewpoints_functional_functional_viewpoint::*;
    public import memo_viewpoints_functional_views_system_functional_tree_view::*;
    public import memo_viewpoints_functional_views_function_allocation_view::*;
    public import memo_viewpoints_logical_logical_viewpoint::*;
    public import memo_viewpoints_logical_views_logical_architecture_view::*;
    public import memo_viewpoints_software_software_viewpoint::*;
    public import memo_viewpoints_software_views_software_architecture_view::*;
    public import memo_viewpoints_physical_physical_viewpoint::*;
    public import memo_viewpoints_physical_views_physical_bom_view::*;
    public import memo_viewpoints_physical_views_network_topology_view::*;
    public import memo_viewpoints_risk_risk_viewpoint::*;
    public import memo_viewpoints_risk_views_risk_chain_view::*;
    public import memo_viewpoints_verification_verification_viewpoint::*;
    public import memo_viewpoints_verification_views_verification_coverage_view::*;
    public import memo_viewpoints_cybersecurity_cybersecurity_viewpoint::*;
    public import memo_viewpoints_cybersecurity_views_threat_model_view::*;
    public import memo_viewpoints_cybersecurity_views_cybersecurity_assessment_view::*;
    public import memo_viewpoints_clinical_clinical_viewpoint::*;
    public import memo_viewpoints_clinical_views_clinical_evidence_view::*;
    public import memo_viewpoints_clinical_workflow_clinical_workflow_viewpoint::*;
    public import memo_viewpoints_usability_usability_viewpoint::*;
    public import memo_viewpoints_usability_views_usability_engineering_view::*;
    public import memo_viewpoints_ui_layout_ui_layout_viewpoint::*;
    public import memo_viewpoints_ui_layout_views_screen_layout_view::*;

    public import memo_extension_clinical::*;

    public import memo_artifacts_definitions::*;
    public import memo_artifacts_core::*;
    public import memo_artifacts_glossary::*;
    public import memo_artifacts_configuration_management::*;
    public import memo_artifacts_documents_risk_management::*;
    public import memo_artifacts_standards_traceability::*;
    public import memo_artifacts_standards_cfr_21_801::*;
    public import memo_artifacts_standards_cfr_21_820::*;
    public import memo_artifacts_standards_eu_2017_745::*;
    public import memo_artifacts_standards_fda_cybersecurity::*;
    public import memo_artifacts_standards_iec_60601_1::*;
    public import memo_artifacts_standards_iec_60601_1_2::*;
    public import memo_artifacts_standards_iec_60812::*;
    public import memo_artifacts_standards_iec_61025::*;
    public import memo_artifacts_standards_iec_62304::*;
    public import memo_artifacts_standards_iec_62366_1::*;
    public import memo_artifacts_standards_iec_81001_5_1::*;
    public import memo_artifacts_standards_iec_tr_80002_1::*;
    public import memo_artifacts_standards_iso_13485::*;
    public import memo_artifacts_standards_iso_14155::*;
    public import memo_artifacts_standards_iso_14971::*;
    public import memo_artifacts_standards_iso_iec_ieee_42010::*;
    public import memo_artifacts_standards_iso_tr_20416::*;
    public import memo_artifacts_standards_iso_tr_24971::*;

    alias architecture for memo_namespace_architecture;
    alias assurance for memo_namespace_assurance;
    alias artifacts for memo_namespace_artifacts;
    alias core for memo_namespace_core;
    alias middleware for memo_namespace_middleware;
    alias rules for memo_namespace_rules;
    alias viewpoints for memo_namespace_viewpoints;
}

// ─── The paths below `memo::` ────────────────────────────────────────────────
//
// `memo::architecture::logical::structure` and its like: the same content by layer and by discipline.

package memo_namespace_activities {
    public import memo_architecture_operational_activities::*;
}

// Vertical axis — assurance disciplines (requirements, safety, cybersecurity,
// human factors, verification & validation). Each owns its own elements and
// crosses to the architecture layers only through typed relationships.
package memo_namespace_assurance {
    package requirements {
        public import memo_assurance_requirements::*;
        alias needs for memo_namespace_assurance_requirements_needs;
    }
    package risk {
        public import memo_assurance_risk::*;
        public import memo_assurance_risk_extended::*;
        alias 'analysis' for memo_namespace_assurance_risk_analysis;
        alias postmarket_surveillance for memo_namespace_assurance_risk_postmarket_surveillance;
    }
    alias cybersecurity for memo_namespace_assurance_cybersecurity;
    alias human_factors for memo_namespace_assurance_human_factors;
    alias verification_validation for memo_namespace_assurance_verification_validation;
}

package memo_namespace_assurance_human_factors {
    public import memo_assurance_human_factors::*;
}

package memo_namespace_context {
    alias actors for memo_namespace_context_actors;
    alias use_context for memo_namespace_context_use_context;
}

package memo_namespace_context_actors {
    public import memo_architecture_operational_context_actors::*;
}

package memo_namespace_context_use_context {
    public import memo_architecture_operational_context_use_context::*;
}

package memo_namespace_assurance_requirements_needs {
    public import memo_assurance_requirements_needs::*;
}

package memo_namespace_rollups {
    public import memo_architecture_operational_rollups::*;
}

package memo_namespace_scenarios {
    public import memo_architecture_operational_scenarios::*;
}

package memo_namespace_use_cases {
    public import memo_architecture_operational_use_cases::*;
}

package memo_namespace_workflows {
    public import memo_architecture_operational_workflows::*;
}

package memo_namespace_architecture_deployment {
    public import memo_architecture_realization_deployment::*;
}

package memo_namespace_architecture_software_runtime {
    public import memo_architecture_implementation_software_runtime::*;
}

package memo_namespace_architecture_ui {
    public import memo_architecture_implementation_ui::*;
}

package memo_namespace_architecture_hardware_common {
    public import memo_architecture_implementation_hardware_common::*;
}

package memo_namespace_architecture_hardware_electrical {
    public import memo_architecture_implementation_hardware_electrical::*;
}

package memo_namespace_architecture_hardware_mechanical {
    public import memo_architecture_implementation_hardware_mechanical::*;
}

package memo_namespace_architecture_hardware_fluidic {
    public import memo_architecture_implementation_hardware_fluidic::*;
}

package memo_namespace_architecture_hardware_interfaces {
    public import memo_architecture_implementation_hardware_interfaces::*;
}

package memo_namespace_architecture_hardware_optical {
    public import memo_architecture_implementation_hardware_optical::*;
}

package memo_namespace_architecture_hardware_sensing {
    public import memo_architecture_implementation_hardware_sensing::*;
}

// Horizontal axis — the five V-model architecture layers. Interfaces remain
// typed ports/connections inside Logical architecture; they are not a layer.
// Views and viewpoints are presentation packages and are exposed only through
// the Diagram workspace, never as architecture layers.
package memo_namespace_architecture {
    alias description for memo_namespace_architecture_description;
    alias decisions for memo_namespace_architecture_decisions;
    alias variability for memo_namespace_architecture_variability;

    package operational {
        alias structure for memo_namespace_architecture_operational;
        alias activities for memo_namespace_activities;
        alias context for memo_namespace_context;
        alias rollups for memo_namespace_rollups;
        alias scenarios for memo_namespace_scenarios;
        alias use_cases for memo_namespace_use_cases;
        alias workflows for memo_namespace_workflows;
    }
    package functional {
        alias behavior for memo_namespace_architecture_behavior;
        alias constraints for memo_namespace_architecture_constraints;
        alias functions for memo_namespace_architecture_functions;
    }
    package logical {
        alias structure for memo_namespace_architecture_logical_structure;
    }
    package implementation {
        package software {
            alias structure for memo_namespace_architecture_software_structure;
            alias runtime for memo_namespace_architecture_software_runtime;
            alias interfaces for memo_namespace_architecture_software_interfaces;
        }
        package hardware {
            alias common for memo_namespace_architecture_hardware_common;
            alias structure for memo_namespace_architecture_hardware_structure;
            alias electrical for memo_namespace_architecture_hardware_electrical;
            alias interfaces for memo_namespace_architecture_hardware_interfaces;
            alias mechanical for memo_namespace_architecture_hardware_mechanical;
            alias fluidic for memo_namespace_architecture_hardware_fluidic;
            alias optical for memo_namespace_architecture_hardware_optical;
            alias sensing for memo_namespace_architecture_hardware_sensing;
        }
        alias ui for memo_namespace_architecture_ui;
    }
    package realization {
        alias deployment for memo_namespace_architecture_deployment;
        alias physical for memo_namespace_architecture_physical;
    }
}

package memo_namespace_artifacts {
    alias definitions for memo_namespace_artifacts_definitions;
    alias core for memo_namespace_artifacts_core;
    alias glossary for memo_namespace_artifacts_glossary;
    alias configuration_management for memo_namespace_artifacts_configuration_management;
    alias documents for memo_namespace_artifacts_documents;
    alias standards for memo_namespace_artifacts_standards;
}

package memo_namespace_core {
    alias annotations for memo_namespace_core_annotations;
    alias elements for memo_namespace_core_elements;
    alias consistency_rules for memo_namespace_core_consistency_rules;
    alias dimensions for memo_namespace_core_dimensions;
    alias enumerations for memo_namespace_core_enumerations;
    alias methodology_scope for memo_namespace_core_methodology_scope;
    alias relationships for memo_namespace_core_relationships;
    alias semantics for memo_namespace_core_semantics;
    alias stdlib for memo_namespace_core_stdlib;
    alias terminology for memo_namespace_core_terminology;
}

package memo_namespace_rules {
    alias closure for memo_namespace_rules_closure;
    alias coverage for memo_namespace_rules_coverage;
    alias crosslayer for memo_namespace_rules_crosslayer;
    alias lifecycle for memo_namespace_rules_lifecycle;
    alias ontology for memo_namespace_rules_ontology;
    alias quantitative for memo_namespace_rules_quantitative;
}

package memo_namespace_viewpoints {
    alias catalog for memo_namespace_viewpoints_catalog;
    alias clinical for memo_namespace_viewpoints_clinical;
    alias clinical_workflow for memo_namespace_viewpoints_clinical_workflow;
    alias context for memo_namespace_viewpoints_context;
    alias cybersecurity for memo_namespace_viewpoints_cybersecurity;
    alias definitions for memo_namespace_viewpoints_definitions;
    alias functional for memo_namespace_viewpoints_functional;
    alias logical for memo_namespace_viewpoints_logical;
    alias operational for memo_namespace_viewpoints_operational;
    alias physical for memo_namespace_viewpoints_physical;
    alias requirements for memo_namespace_viewpoints_requirements;
    alias risk for memo_namespace_viewpoints_risk;
    alias software for memo_namespace_viewpoints_software;
    alias ui_layout for memo_namespace_viewpoints_ui_layout;
    alias usability for memo_namespace_viewpoints_usability;
    alias 'verification' for memo_namespace_viewpoints_verification;
}

package memo_namespace_assurance_risk_analysis {
    public import memo_assurance_risk_analysis::*;
}

package memo_namespace_assurance_verification_validation {
    public import memo_assurance_verification_validation::*;
    alias clinical_evaluation for memo_namespace_assurance_verification_validation_clinical_evaluation;
}

package memo_namespace_architecture_behavior {
    public import memo_architecture_functional_behavior::*;
    public import memo_architecture_logical_behavior::*;
}

package memo_namespace_architecture_constraints {
    public import memo_architecture_functional_constraints::*;
}

package memo_namespace_assurance_cybersecurity {
    public import memo_assurance_cybersecurity::*;
}

package memo_namespace_architecture_description {
    public import memo_architecture_description::*;
}

package memo_namespace_architecture_decisions {
    public import memo_architecture_decisions::*;
}

package memo_namespace_architecture_variability {
    public import memo_architecture_variability::*;
}

package memo_namespace_architecture_functions {
    public import memo_architecture_functional_functions::*;
}

package memo_namespace_architecture_hardware_structure {
    public import memo_architecture_implementation_hardware_structure::*;
}

package memo_namespace_architecture_software_interfaces {
    public import memo_architecture_implementation_software_interfaces::*;
}

package memo_namespace_architecture_logical_structure {
    public import memo_architecture_logical_structure::*;
}

package memo_namespace_architecture_operational {
    public import memo_architecture_operational_structure::*;
}

package memo_namespace_architecture_physical {
    public import memo_architecture_realization_physical::*;
}

package memo_namespace_architecture_software_structure {
    public import memo_architecture_implementation_software_structure::*;
}

package memo_namespace_artifacts_definitions {
    public import memo_artifacts_definitions::*;
}

package memo_namespace_artifacts_core {
    public import memo_artifacts_core::*;
}

package memo_namespace_artifacts_glossary {
    public import memo_artifacts_glossary::*;
}

package memo_namespace_artifacts_configuration_management {
    public import memo_artifacts_configuration_management::*;
}

package memo_namespace_artifacts_documents {
    alias risk_management for memo_namespace_artifacts_documents_risk_management;
}

package memo_namespace_artifacts_documents_risk_management {
    public import memo_artifacts_documents_risk_management::*;
}

package memo_namespace_artifacts_standards {
    public import memo_artifacts_standards_traceability::*;
    // The library itself: one package per standard, concrete clause instances.
    // Adding a standard is one file next to these and no change anywhere else.
    public import memo_artifacts_standards_cfr_21_801::*;
    public import memo_artifacts_standards_cfr_21_820::*;
    public import memo_artifacts_standards_eu_2017_745::*;
    public import memo_artifacts_standards_fda_cybersecurity::*;
    public import memo_artifacts_standards_iec_60601_1::*;
    public import memo_artifacts_standards_iec_60601_1_2::*;
    public import memo_artifacts_standards_iec_60812::*;
    public import memo_artifacts_standards_iec_61025::*;
    public import memo_artifacts_standards_iec_62304::*;
    public import memo_artifacts_standards_iec_62366_1::*;
    public import memo_artifacts_standards_iec_81001_5_1::*;
    public import memo_artifacts_standards_iec_tr_80002_1::*;
    public import memo_artifacts_standards_iso_13485::*;
    public import memo_artifacts_standards_iso_14155::*;
    public import memo_artifacts_standards_iso_14971::*;
    public import memo_artifacts_standards_iso_iec_ieee_42010::*;
    public import memo_artifacts_standards_iso_tr_20416::*;
    public import memo_artifacts_standards_iso_tr_24971::*;
}

package memo_namespace_assurance_verification_validation_clinical_evaluation {
    public import memo_assurance_verification_validation_clinical_evaluation::*;
}

package memo_namespace_assurance_risk_postmarket_surveillance {
    public import memo_assurance_risk_postmarket_surveillance::*;
}

package memo_namespace_core_annotations {
    public import memo_core_annotations::*;
}

package memo_namespace_core_elements {
    public import memo_core_elements::*;
}

package memo_namespace_core_consistency_rules {
    public import memo_core_consistency_rules::*;
}

package memo_namespace_core_dimensions {
    public import memo_core_dimensions::*;
}

package memo_namespace_core_enumerations {
    public import memo_core_enumerations::*;
}

package memo_namespace_core_methodology_scope {
    public import memo_core_methodology_scope::*;
}

package memo_namespace_core_relationships {
    public import memo_core_relationships::*;
}

package memo_namespace_core_semantics {
    public import memo_core_semantics::*;
}

package memo_namespace_core_terminology {
    public import memo_core_terminology::*;
}

package memo_namespace_core_stdlib {
    alias collections for memo_namespace_core_stdlib_collections;
    alias functions for memo_namespace_core_stdlib_functions;
    alias scalars for memo_namespace_core_stdlib_scalars;
    alias quantities for memo_namespace_core_stdlib_quantities;
    alias money for memo_namespace_core_stdlib_money;
    alias 'analysis' for memo_namespace_core_stdlib_analysis;
    alias time for memo_namespace_core_stdlib_time;
}

package memo_namespace_rules_closure {
    public import memo_rules_closure::*;
}

package memo_namespace_rules_coverage {
    public import memo_rules_coverage::*;
}

package memo_namespace_rules_crosslayer {
    public import memo_rules_crosslayer::*;
}

package memo_namespace_rules_lifecycle {
    public import memo_rules_lifecycle::*;
}

package memo_namespace_rules_ontology {
    public import memo_rules_ontology::*;
}

package memo_namespace_rules_quantitative {
    public import memo_rules_quantitative::*;
}

package memo_namespace_viewpoints_catalog {
    public import memo_viewpoints_catalog::*;
}

package memo_namespace_viewpoints_clinical {
    public import memo_viewpoints_clinical_clinical_viewpoint::*;
    package views { alias clinical_evidence_view for memo_namespace_viewpoints_clinical_clinical_evidence_view; }
}

package memo_namespace_viewpoints_clinical_workflow {
    public import memo_viewpoints_clinical_workflow_clinical_workflow_viewpoint::*;
}

package memo_namespace_viewpoints_context {
    public import memo_viewpoints_context_context_viewpoint::*;
    package views { alias system_context_view for memo_namespace_viewpoints_context_system_context_view; }
}

package memo_namespace_viewpoints_cybersecurity {
    public import memo_viewpoints_cybersecurity_cybersecurity_viewpoint::*;
    package views {
        alias cybersecurity_assessment_view for memo_namespace_viewpoints_cybersecurity_cybersecurity_assessment_view;
        alias threat_model_view for memo_namespace_viewpoints_cybersecurity_threat_model_view;
    }
}

package memo_namespace_viewpoints_definitions {
    public import memo_viewpoints_definitions::*;
    public import memo_viewpoints_stakeholders_concerns::*;
}

package memo_namespace_viewpoints_functional {
    public import memo_viewpoints_functional_functional_viewpoint::*;
    package views {
        alias function_allocation_view for memo_namespace_viewpoints_functional_function_allocation_view;
        alias system_functional_tree_view for memo_namespace_viewpoints_functional_system_functional_tree_view;
    }
}

package memo_namespace_viewpoints_logical {
    public import memo_viewpoints_logical_logical_viewpoint::*;
    package views { alias logical_architecture_view for memo_namespace_viewpoints_logical_logical_architecture_view; }
}

package memo_namespace_viewpoints_operational {
    public import memo_viewpoints_operational_operational_viewpoint::*;
    package views { alias use_case_view for memo_namespace_viewpoints_operational_use_case_view; }
}

package memo_namespace_viewpoints_physical {
    public import memo_viewpoints_physical_physical_viewpoint::*;
    package views {
        alias network_topology_view for memo_namespace_viewpoints_physical_network_topology_view;
        alias physical_bom_view for memo_namespace_viewpoints_physical_physical_bom_view;
    }
}

package memo_namespace_viewpoints_requirements {
    public import memo_viewpoints_requirements_requirements_viewpoint::*;
    package views { alias requirements_traceability_view for memo_namespace_viewpoints_requirements_requirements_traceability_view; }
}

package memo_namespace_viewpoints_risk {
    public import memo_viewpoints_risk_risk_viewpoint::*;
    package views { alias risk_chain_view for memo_namespace_viewpoints_risk_risk_chain_view; }
}

package memo_namespace_viewpoints_software {
    public import memo_viewpoints_software_software_viewpoint::*;
    package views { alias software_architecture_view for memo_namespace_viewpoints_software_software_architecture_view; }
}

package memo_namespace_viewpoints_usability {
    public import memo_viewpoints_usability_usability_viewpoint::*;
    package views { alias usability_engineering_view for memo_namespace_viewpoints_usability_usability_engineering_view; }
}

package memo_namespace_viewpoints_ui_layout {
    public import memo_viewpoints_ui_layout_ui_layout_viewpoint::*;
    package views { alias screen_layout_view for memo_namespace_viewpoints_ui_layout_screen_layout_view; }
}

package memo_namespace_viewpoints_verification {
    public import memo_viewpoints_verification_verification_viewpoint::*;
    package views { alias verification_coverage_view for memo_namespace_viewpoints_verification_verification_coverage_view; }
}

package memo_namespace_core_stdlib_collections {
    public import memo_core_stdlib_collections::*;
}

package memo_namespace_core_stdlib_functions {
    public import memo_core_stdlib_functions::*;
}

package memo_namespace_core_stdlib_scalars {
    public import memo_core_stdlib_scalars::*;
}

package memo_namespace_core_stdlib_quantities {
    public import memo_core_stdlib_quantities::*;
}

package memo_namespace_core_stdlib_analysis {
    public import memo_core_stdlib_analysis::*;
}

package memo_namespace_core_stdlib_money {
    public import memo_core_stdlib_money::*;
}

package memo_namespace_core_stdlib_time {
    public import memo_core_stdlib_time::*;
}

package memo_namespace_viewpoints_clinical_clinical_evidence_view {
    public import memo_viewpoints_clinical_views_clinical_evidence_view::*;
}

package memo_namespace_viewpoints_context_system_context_view {
    public import memo_viewpoints_context_views_system_context_view::*;
}

package memo_namespace_viewpoints_cybersecurity_cybersecurity_assessment_view {
    public import memo_viewpoints_cybersecurity_views_cybersecurity_assessment_view::*;
}

package memo_namespace_viewpoints_cybersecurity_threat_model_view {
    public import memo_viewpoints_cybersecurity_views_threat_model_view::*;
}

package memo_namespace_viewpoints_functional_function_allocation_view {
    public import memo_viewpoints_functional_views_function_allocation_view::*;
}

package memo_namespace_viewpoints_functional_system_functional_tree_view {
    public import memo_viewpoints_functional_views_system_functional_tree_view::*;
}

package memo_namespace_viewpoints_logical_logical_architecture_view {
    public import memo_viewpoints_logical_views_logical_architecture_view::*;
}

package memo_namespace_viewpoints_operational_use_case_view {
    public import memo_viewpoints_operational_views_use_case_view::*;
}

package memo_namespace_viewpoints_physical_network_topology_view {
    public import memo_viewpoints_physical_views_network_topology_view::*;
}

package memo_namespace_viewpoints_physical_physical_bom_view {
    public import memo_viewpoints_physical_views_physical_bom_view::*;
}

package memo_namespace_viewpoints_requirements_requirements_traceability_view {
    public import memo_viewpoints_requirements_views_requirements_traceability_view::*;
}

package memo_namespace_viewpoints_risk_risk_chain_view {
    public import memo_viewpoints_risk_views_risk_chain_view::*;
}

package memo_namespace_viewpoints_software_software_architecture_view {
    public import memo_viewpoints_software_views_software_architecture_view::*;
}

package memo_namespace_viewpoints_usability_usability_engineering_view {
    public import memo_viewpoints_usability_views_usability_engineering_view::*;
}

package memo_namespace_viewpoints_ui_layout_ui_layout_viewpoint {
    public import memo_viewpoints_ui_layout_ui_layout_viewpoint::*;
}

package memo_namespace_viewpoints_ui_layout_screen_layout_view {
    public import memo_viewpoints_ui_layout_views_screen_layout_view::*;
}

package memo_namespace_viewpoints_verification_verification_coverage_view {
    public import memo_viewpoints_verification_views_verification_coverage_view::*;
}

// Opt-in middleware & robotics packages: part of the MEMO ontology under
// `memo::middleware`, NOT publicly re-exported by `memo::*` so projects that do
// not use messaging or ROS 2 stay unaffected unless they import them explicitly.
package memo_namespace_middleware {
    alias messaging for memo_namespace_middleware_messaging;
    alias ros for memo_namespace_middleware_ros;
}

package memo_namespace_middleware_messaging {
    public import memo_middleware_messaging::*;
}

package memo_namespace_middleware_ros {
    public import memo_middleware_ros::*;
}

// ─── Names that several packages contribute to ───────────────────────────────
//
// Each package declares its own part of the value lists, the rules and the viewpoints
// (`memo_core_enumerations_risk`). These bring the parts together. A MEMO package never imports them, because it
// would then depend on the whole ontology.

package memo_artifacts_configuration_management {
    public import memo_artifacts_configuration_management_core::*;
    public import memo_artifacts_configuration_management_documents::*;
    public import memo_artifacts_configuration_management_implementation::*;
    public import memo_artifacts_configuration_management_assurance::*;
}

package memo_core_enumerations {
    public import memo_core_enumerations_core::*;
    public import memo_core_enumerations_diagrams::*;
    public import memo_core_enumerations_documents::*;
    public import memo_core_enumerations_standards::*;
    public import memo_core_enumerations_operational::*;
    public import memo_core_enumerations_functional::*;
    public import memo_core_enumerations_logical::*;
    public import memo_core_enumerations_implementation::*;
    public import memo_core_enumerations_realization::*;
    public import memo_core_enumerations_architecture::*;
    public import memo_core_enumerations_requirements::*;
    public import memo_core_enumerations_risk::*;
    public import memo_core_enumerations_human_factors::*;
    public import memo_core_enumerations_verification::*;
    public import memo_core_enumerations_cybersecurity::*;
    public import memo_core_enumerations_assurance::*;
}

package memo_rules_closure {
    public import memo_rules_closure_functional::*;
    public import memo_rules_closure_implementation::*;
    public import memo_rules_closure_realization::*;
    public import memo_rules_closure_requirements::*;
    public import memo_rules_closure_risk::*;
    public import memo_rules_closure_verification::*;
    public import memo_rules_closure_cybersecurity::*;
    public import memo_rules_closure_assurance::*;
}

package memo_rules_crosslayer {
    public import memo_rules_crosslayer_requirements::*;
    public import memo_rules_crosslayer_risk::*;
}

package memo_rules_ontology {
    public import memo_rules_ontology_core::*;
    public import memo_rules_ontology_diagrams::*;
    public import memo_rules_ontology_operational::*;
    public import memo_rules_ontology_functional::*;
    public import memo_rules_ontology_logical::*;
    public import memo_rules_ontology_implementation::*;
    public import memo_rules_ontology_realization::*;
    public import memo_rules_ontology_architecture::*;
    public import memo_rules_ontology_requirements::*;
    public import memo_rules_ontology_risk::*;
    public import memo_rules_ontology_human_factors::*;
    public import memo_rules_ontology_cybersecurity::*;
    public import memo_rules_ontology_assurance::*;
    public import memo_rules_ontology_clinical::*;
}

package memo_rules_quantitative {
    public import memo_rules_quantitative_core::*;
    public import memo_rules_quantitative_implementation::*;
    public import memo_rules_quantitative_risk::*;
    public import memo_rules_quantitative_cybersecurity::*;
}

package memo_viewpoints_catalog {
    public import memo_viewpoints_catalog_diagrams::*;
    public import memo_viewpoints_catalog_operational::*;
    public import memo_viewpoints_catalog_functional::*;
    public import memo_viewpoints_catalog_logical::*;
    public import memo_viewpoints_catalog_implementation::*;
    public import memo_viewpoints_catalog_realization::*;
    public import memo_viewpoints_catalog_requirements::*;
    public import memo_viewpoints_catalog_risk::*;
    public import memo_viewpoints_catalog_human_factors::*;
    public import memo_viewpoints_catalog_verification::*;
    public import memo_viewpoints_catalog_cybersecurity::*;
    public import memo_viewpoints_catalog_clinical::*;
}

package memo_viewpoints_definitions {
    public import memo_viewpoints_definitions_diagrams::*;
    public import memo_viewpoints_definitions_operational::*;
    public import memo_viewpoints_definitions_functional::*;
    public import memo_viewpoints_definitions_logical::*;
    public import memo_viewpoints_definitions_requirements::*;
    public import memo_viewpoints_definitions_risk::*;
    public import memo_viewpoints_definitions_cybersecurity::*;
}

package memo_viewpoints_rendering {
    public import memo_viewpoints_rendering_diagrams::*;
    public import memo_viewpoints_rendering_operational::*;
    public import memo_viewpoints_rendering_functional::*;
    public import memo_viewpoints_rendering_logical::*;
    public import memo_viewpoints_rendering_implementation::*;
    public import memo_viewpoints_rendering_realization::*;
    public import memo_viewpoints_rendering_architecture::*;
    public import memo_viewpoints_rendering_requirements::*;
    public import memo_viewpoints_rendering_risk::*;
    public import memo_viewpoints_rendering_human_factors::*;
    public import memo_viewpoints_rendering_verification::*;
    public import memo_viewpoints_rendering_cybersecurity::*;
    public import memo_viewpoints_rendering_assurance::*;
    public import memo_viewpoints_rendering_clinical::*;
}
