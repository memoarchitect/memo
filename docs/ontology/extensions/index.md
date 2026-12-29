# Extensions

The Clinical, Anatomy and Risk analysis extensions supply additional definitions for a project. The two middleware packages ship with the base ontology. Each requires an explicit import.

Use an extension when you need its additional fields or relationships. You can model a workflow, system, requirement or test without importing any extension.

## Choose an extension

| Extension | Where it applies | What it adds | Other extensions imported |
| --- | --- | --- | --- |
| [Clinical](clinical.md) | Operational | A clinical use case with an indication, target anatomy, workflow and endpoints. | Anatomy |
| [Anatomy](anatomy.md) | Operational targets | Every class of the Foundational Model of Anatomy as a SysML type. | None |
| [Risk analysis](risk-analysis.md) | Safety and risk | Essential performance assessments, clinical adverse events, clinical study hazards and post-market signals. | None |

## Middleware

| Package | Use it to describe | Import |
| --- | --- | --- |
| [Messaging](../middleware/messaging.md) | Messages, publishers, subscribers and delivery guarantees | `memo_middleware_messaging::*` |
| [ROS 2](../middleware/ros.md) | Nodes, topics, services, actions and deployment | `memo_middleware_ros::*` |

ROS 2 imports Messaging. The [delivery robot example](../../modeling/ros.md) compares complete and partial messages on three topics.

The base ontology includes AADL execution types, operating systems, containers and cloud services. See [Implementation](../implementation.md) and [Realization](../realization.md) for their definitions.

Clinical use cases, actions, scenarios and resources are already part of the [Operational layer](../operational.md). Clinical evaluation records are part of [Verification and validation](../verification-validation.md). They do not require the Clinical extension.

## Add an extension to a model

Each extension is a package of its own that depends on the ontology. Add it to your project's dependencies, from [npm](../../how-to/install/npm.md) or [Sysand](../../how-to/install/kpar.md). Import the extension's public package, also called its *facade*. This package imports the extension's own packages and any extensions on which it depends.

[![The model imports the base privately and Clinical publicly. Clinical imports Anatomy.](../../assets/modeling/clinical-import.svg){ .memo-presentation-graphic }](../../assets/modeling/clinical-import.svg)

```sysml
package clinical_procedure_model {
    private import memo::*;
    public import memo_extension_clinical::*;

    use case closure : ClinicalProcedure;
}
```

The example declares a clinical procedure using the extension type. A public import also makes the imported members available to packages that import this package. In a MEMO project, the package that declares the model-method binding publicly imports the extensions selected for that model. A private import makes names visible only within the importing package.

The [SysML reference](../../sysml-api/index.md) includes extension definitions, direct features and inherited MEMO features. The source template is for authors who need to [create an extension](authoring.md); it adds no modeling definitions.
