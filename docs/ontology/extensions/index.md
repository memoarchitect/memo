# Extensions

The base MEMO ontology supplies the shared architecture and assurance definitions. An extension adds types for a particular technology or domain by specializing those definitions. A container image, for example, specializes the base `SoftwareDeploymentUnit`, so it can use the base deployment relationships.

Use an extension when you need its additional fields or relationships. You can model a workflow, system, requirement or test without importing any extension.

## Choose an extension

| Extension | Where it applies | What it adds | Other extensions imported |
| --- | --- | --- | --- |
| [Clinical](clinical.md) | Operational | A procedure workflow with a clinical objective, anesthesia requirement and procedure code. | Anatomy |
| [Anatomy](anatomy.md) | Operational targets | An abstract anatomy vocabulary, selectors and a supplied selection preset for project anatomy libraries. | None |
| [AADL](aadl.md) | Implementation | Process, thread and virtual-processor software components, plus correspondence records for AADL terms. | None |
| [Cloud](cloud.md) | Implementation | Service and data-store components, including service discovery and retention information. | None |
| [Containers](container.md) | Realization | Container images and their runtime environments. | None |
| [Messaging](messaging.md) | Logical data and software interfaces | Message payloads, publisher and subscriber ports, topic interfaces and brokers. | None |
| [ROS 2](ros.md) | Implementation and Realization | ROS nodes, messages, topic/service/action ports and interfaces, QoS, states and container deployment settings. | Messaging, Containers |

Clinical procedure goals, actions, scenarios and resources are already part of the [Operational layer](../operational.md). Clinical evaluation records are part of [Verification and validation](../verification-validation.md). They do not require the Clinical extension.

## Add an extension to a model

Make the base ontology and the selected extension sources available to your SysML compiler. Import the extension's public package, also called its *facade*. This package imports the extension's own packages and any extensions on which it depends.

```sysml
package hosted_monitoring {
    private import memo::*;
    public import memo_extension_cloud::*;

    part monitoringService : CloudService;
}
```

The example declares a cloud service using the extension type. A public import also makes the imported members available to packages that import this package. In a MEMO project, the package that declares the model-method binding publicly imports the extensions selected for that model. A private import makes names visible only within the importing package.

The [SysML reference](../../sysml-api/index.md) includes extension definitions, direct features and inherited MEMO features. The source template is for authors who need to [create an extension](authoring.md); it adds no modeling definitions.
