# Extensions

The base MEMO ontology supplies the shared architecture and assurance definitions — including AADL execution kinds, operating systems, containers, cloud services, and opt-in middleware packages (`memo_middleware_messaging`, `memo_middleware_ros`). A domain extension adds types for a clinical or anatomical domain by specializing those definitions.

Use an extension when you need its additional fields or relationships. You can model a workflow, system, requirement or test without importing any extension.

## Choose an extension

| Extension | Where it applies | What it adds | Other extensions imported |
| --- | --- | --- | --- |
| [Clinical](clinical.md) | Operational | A procedure workflow with a clinical objective, anesthesia requirement and procedure code. | Anatomy |
| [Anatomy](anatomy.md) | Operational targets | An abstract anatomy vocabulary, selectors and a supplied selection preset for project anatomy libraries. | None |
| [Risk analysis](risk-analysis.md) | Safety and risk | Essential performance assessments, clinical adverse events, clinical study hazards and post-market signals. | None |

For publish/subscribe topics and ROS 2 robotics stacks, see the opt-in [Messaging](../middleware/messaging.md) and [ROS 2](../middleware/ros.md) packages inside the ontology (`src/middleware/`).

AADL (SAE AS5506) execution categories (`SoftwareProcess`, `SoftwareThread`, `SoftwareSubprogram`, `ProcessingNode`, `MemoryDevice`, `RuntimeEnvironment`, `OperatingSystem`, `OperatingSystemKernel`, `RTOSPartition`, `Hypervisor`, `Container`, `ContainerRuntime`, `ContainerImage`, `NetworkMedium`, `NetworkInterface`, `CloudService`, `CloudDataStore`, software ports, and `DeployedOn` / `MemoryBinding`) are built directly into the base MEMO ontology rather than shipped as separate extensions.

Clinical use cases, actions, scenarios and resources are already part of the [Operational layer](../operational.md). Clinical evaluation records are part of [Verification and validation](../verification-validation.md). They do not require the Clinical extension.

## Add an extension to a model

Make the base ontology and the selected extension sources available to your SysML compiler. Import the extension's public package, also called its *facade*. This package imports the extension's own packages and any extensions on which it depends.

```sysml
package clinical_procedure_model {
    private import memo::*;
    public import memo_extension_clinical::*;

    use case closure : ClinicalProcedure;
}
```

The example declares a clinical procedure using the extension type. A public import also makes the imported members available to packages that import this package. In a MEMO project, the package that declares the model-method binding publicly imports the extensions selected for that model. A private import makes names visible only within the importing package.

The [SysML reference](../../sysml-api/index.md) includes extension definitions, direct features and inherited MEMO features. The source template is for authors who need to [create an extension](authoring.md); it adds no modeling definitions.
