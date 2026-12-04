# GPCA functional analysis

During the lockout scenario, the pump receives a bolus request while basal therapy is active. It must determine whether an additional dose is allowed and reject an ineligible request. The functional model describes this behavior before identifying its software implementation.

## From an activity to a function

The operational activity identifies the work performed with the pump. Native `perform` relates a device-performed activity to its system function. `fcPatientBolus` describes the route through the functions involved in handling the request.

Each step is a usage of an existing function at a position in that route. This matters when specifying an assessment: a test of a bolus request during lockout concerns that path and operating state. It does not automatically cover every use of the same function.

## Keep these meanings distinct

The operational scenario describes the request in its therapy context. The functions describe the device behavior required on that path. The software module is the implementation assigned to perform it. These records refer to each other but have different content.

`fnEnforceLimits` provides the limit-enforcement behavior. The model allocates it to `gpcaSoftware.infusionMgr`. An allocation identifies responsibility; it does not specify the algorithm or prove that the implementation rejects every ineligible request.

## Exchanges between functions

Inputs and outputs identify the information each function needs and produces. Named `FunctionalTransfer` flows connect the corresponding parameters. Their timing, staleness and integrity properties describe transfer requirements for assessment.

Read the [functional-chain excerpt](../examples/gpca-walkthrough.md#3-a-functional-chain-names-the-system-responsibilities-on-the-path) to follow the route in the model. The [Functional layer](../ontology/functional.md) explains the definitions and authoring syntax.

<a id="continue-the-story"></a>

## Continue the walkthrough

[Requirements and architecture](requirements-architecture.md) follows the limit-enforcement behavior into its specification and implementation.
