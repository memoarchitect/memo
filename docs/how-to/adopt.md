# Adopting MEMO

An initial MEMO model should have a scope small enough for the team to review against its existing engineering records. Select a device scenario or a planned change for which requirements, design information and assessment records are available. This gives the team a way to check whether the model describes the device accurately.

<a id="start-with-one-scenario-driven-thread"></a>

## Select the initial scope

For example, a team could model a request for an additional dose while an infusion pump's lockout is active. The scenario identifies the user action, therapy state and expected rejection of the request. The model then identifies the functions that evaluate the request, their responsible components and the requirement being implemented.

Include the relevant risk control and verification case. If assessment results exist, record their source and applicable configuration. If they do not, keep the assessment as planned work. A linked placeholder must remain distinguishable from a completed result. The [GPCA lockout example](../what/closed-thread.md) illustrates this distinction.

<a id="cross-cutting-work-that-runs-alongside"></a>

### Include the relevant analyses

Review the scenario with the engineers responsible for safety, software, cybersecurity, human factors and verification, as applicable. Identify the hazards and use errors, the controls that affect the design, and the criteria needed to assess them. These records should reference the scenario and design elements already in the model.

<a id="four-rules-for-the-pilot"></a>

## Set up the project

Select a methodology that includes the required layers and modules. Agree which rules will run and which views the team will use during review. Record project-specific definitions in the project's own packages so they can be maintained separately from the installed MEMO library.

Use the [installation guides](install/index.md) to install a pinned library version. The [first-model tutorial](../tutorials/first-model.md) shows the import and declaration syntax. Start with manual review of the model and rule findings before adding model checks to CI.

<a id="adopt-by-team-context"></a>

## Use existing engineering records

A team with established specifications and risk files can begin by referencing those records. Record enough source information to identify the relevant item and revision. Decide who maintains each record and how a change in the source will be reflected in the model.

If the project has little existing architecture information, document the selected scenario's functions, responsible components and interfaces first. Review these with the developers and domain engineers before expanding the model. An inferred allocation needs confirmation from the people responsible for the implementation.

<a id="startup-keep-it-lightweight"></a>
<a id="enterprise-bridge-existing-tools"></a>
<a id="review-driven-give-each-role-a-view"></a>
<a id="what-good-looks-like-after-one-quarter"></a>

## Review the initial model

Check whether another team member can use the model to locate the requirement, implementation, risk control and applicable assessment record for the selected scenario. Compare the model with the source records and investigate discrepancies. Review rule findings separately: a model can satisfy its selected structural checks while containing an incorrect engineering assumption.

Expand the scope when ownership, update procedures and review practices are established for these records. Additional scenarios can reuse the functions and components already modeled, adding distinct action usages where their conditions or evidence differ.

## Next

- [First model](../tutorials/first-model.md) provides a complete small example.
- [Native model format](../reference/native-model-format.md) explains imports, methodology selection and project settings.
- [Ontology](../ontology/index.md) explains the elements within each layer and discipline.
