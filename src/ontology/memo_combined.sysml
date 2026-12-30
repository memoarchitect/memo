// Names that several packages contribute to, such as the value lists. Each package declares its own part
// (`memo_core_enumerations_risk`), and these packages bring the parts together under one name.
// A MEMO package never imports them, because it would then depend on the whole ontology.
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
