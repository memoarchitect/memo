# GPCA requirements and architecture

The lockout scenario requires the pump to reject a patient bolus request while the applicable limits are active. GPCA records the requirement, enforcing function and responsible software separately so the specification can be reviewed against the design.

## Requirements

`reqCs25` is one of the requirements named by the lockout verification case. Its source and related behavioral properties specify the conditions under which a bolus must not start. Review those conditions with the operating scenario; a test of an eligible request would not assess rejection during lockout.

A satisfaction link identifies the design intended to meet a requirement. The link is a design assertion. The verification procedure and observations must establish whether the implemented behavior meets the specified conditions. The [requirements page](../ontology/requirements.md) explains how to state the condition, response and acceptance criteria.

## Logical architecture: organization without technology

Function allocation identifies the component responsible for the behavior. In GPCA, `fnEnforceLimits` is allocated to the infusion-manager software module, `gpcaSoftware.infusionMgr`. Its interfaces identify the commands and status used by the surrounding software.

The [logical model](../ontology/logical.md) explains how a project can describe responsibilities and interfaces before selecting an implementation. GPCA also contains implementation-specific allocations. Keep the declared endpoint types and actual model links when tracing the example.

## Implementation: software in three views, physics in one taxonomy

`gpcaSoftware.infusionMgr` (`SW-005`) is a `SoftwareModule`, a unit of code structure. A build allocation connects contributing modules to the firmware image. Deployment identifies where the built unit runs. These links locate the implementation affected by a requirement or software change.

A module declaration alone does not describe every runtime task or establish its timing. Use the [Implementation](../ontology/implementation.md) and [Realization](../ontology/realization.md) pages for those separate structures.

## Behavior

The mode machine records therapy states and guarded transitions. A lockout assessment needs the relevant state, active constraints and request path. A diagram showing an infusion manager without those conditions is insufficient to specify that assessment.

See the [GPCA mode hierarchy](../case-studies/gpca/index.md#the-mode-hierarchy) and the [lockout verification example](../what/closed-thread.md) for the model records involved.

<a id="continue-the-story"></a>

## Continue the walkthrough

[Risk and assessment](risk-assurance.md) explains how the lockout control relates to the overdose hazard and verification records.
