# GPCA design walkthrough

This walkthrough follows the GPCA pump from its use context to the functions, design and risk controls involved in therapy. The chapters examine one example model. They are not additional ontology layers; the [architecture guide](../ontology/architecture/index.md) defines MEMO's five layers.

Start with the context and clinical use case, then follow the bolus-lockout scenario. It provides a specific operating condition for examining the function allocation, dose-control requirement and verification case.

| Chapter | What it explains |
| --- | --- |
| [Context and use](context.md) | Intended purpose, users, setting and foreseeable misuse recorded in GPCA |
| [Use cases](use-cases.md) | The therapy use case and the scope of its success conditions |
| [Workflows and scenarios](operational-world.md) | Preparation, active therapy and alarm response, including the lockout path |
| [Functional analysis](operations-system.md) | The functions needed to handle the bolus request |
| [Requirements and architecture](requirements-architecture.md) | The specified lockout behavior and responsible design elements |
| [Risk and assessment](risk-assurance.md) | The overdose hazard, lockout control, verification case and evidence record |

The [case-study overview](../case-studies/gpca/index.md) describes the model's source and viewpoints. The [source walkthrough](../examples/gpca-walkthrough.md) includes the relevant SysML excerpts.
