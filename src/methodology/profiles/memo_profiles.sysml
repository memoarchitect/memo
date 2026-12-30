// The default medical-device methodology. It says what a project works with and declares nothing of its own: every
// layer, discipline, standard, document and viewpoint of the ontology is in scope (`allAvailable`), and its
// steps and map rows are the ones the packages below declare, in this order. A package orders its own steps; the
// order between packages is here, because no layer knows the disciplines.
package memo_methodology_profiles {
    private import memo_core_elements::*;
    private import memo_core_enumerations::*;
    private import memo_methodology_definitions::*;

    public import memo_modeling_steps_operational::*;
    public import memo_modeling_steps_functional::*;
    public import memo_modeling_steps_logical::*;
    public import memo_modeling_steps_implementation::*;
    public import memo_modeling_steps_realization::*;
    public import memo_modeling_steps_architecture::*;
    public import memo_modeling_steps_clinical::*;
    public import memo_modeling_steps_requirements::*;
    public import memo_modeling_steps_risk::*;
    public import memo_modeling_steps_cybersecurity::*;
    public import memo_modeling_steps_human_factors::*;
    public import memo_modeling_steps_verification::*;
    public import memo_modeling_steps_assurance::*;

    // From one layer to the next, and from a layer to the discipline that analyzes it.
    first stepSosOperational then stepSosFunctions;
    first stepSosArchitecture then stepSosHazards;
    first stepSysOperational then stepSysNeeds;
    first stepSysScenarios then stepSysRisk;
    first stepSysFunctional then stepSysAssets;
    first stepSysUseContext then stepSysUseEnvironment;
    first stepSysRequirements then stepSysVerification;
    first stepSysNeeds then stepSysValidation;
    first stepSysRiskControls then stepSysControlVerification;

    part mdDefaultDefinition : MethodologyDefinition {
        @MemoIdentity { :>> providedId = "METH-MD-DEFAULT"; :>> label = "MedicalDeviceDefault"; }
        attribute :>> version = "2.0.0";
        attribute :>> domain = "medical device modeling";
        doc /* MEMO default medical-device methodology. Selects every layer, discipline, standard, artifact kind, and viewpoint the resolved ontology and extension packages provide. */
        attribute :>> scopeMode = ScopeModeKind::allAvailable;
    }
}
