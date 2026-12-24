# Requirements

Requirements specify the behavior, performance and other conditions that a design must meet. In MEMO, a requirement is recorded separately from the need or other source that led to it. This allows the project to preserve the original expectation while developing the detailed specification used for design and verification.

For example, a clinician may need to recognize an abnormal reading in time to respond. Developing a device requirement from that need requires decisions about the indication, its timing and the operating conditions. The sections below explain how to record the need, develop the requirement and connect it to the proposed design and assessment.

[Element reference and diagram](#element-reference)

## Start with the need and its source

<a id="need"></a>

`Need` records a problem-space expectation in stakeholder language. It specializes `MemoNeed`, which provides source and priority. Its `needKind` distinguishes stakeholder, user, clinical, regulatory and other need categories. Its `arisesIn` names the workflow or the step where the need shows, and `useContext` the conditions that make the expectation meaningful.

A need can exist before a product is selected. Its `metByCurrentPractice` value can state whether existing practice meets it. `HeldBy` identifies whose need it is, while `Motivates` connects it to a use case. The need does not replace the use case or the analysis of the workflow.

<a id="riskdriver"></a>

`RequirementDriver` is the shared structural driver family. `RiskDriver` specializes it for a risk-related source; `Risk` and `Threat` can therefore drive requirements. Other drivers can include operational work, design decisions and constraints imposed by existing components.

## State a testable obligation

<a id="requirement"></a>

`Requirement` specializes `MemoRequirement`. Put the normative text in native `doc`. Use `requirementType` for the domain of the obligation: system, software, hardware or instructions for use. `sourceKind` records the source category, while the relationship identifies the actual source element.

State acceptance criteria in terms that a verification activity can assess. Authoring fields such as `notation`, `earsPattern`, `obligation`, `conditionClause` and `systemResponse` can make the statement's form explicit. They do not replace the native requirement text.

Keep the normative force of the source. “Shall,” “should” and an assumption make different claims. Clear writing must not turn an optional recommendation into an obligation or remove a condition needed for correct interpretation.

## Develop the statement and acceptance criteria

An initial statement such as “The monitor shall indicate abnormal readings promptly” leaves several decisions unresolved. It does not define when the response interval starts, what output ends it, or how much delay is acceptable. A developer and a test engineer could interpret it differently while both believing they had followed the statement.

For this example, take classification of a reading as abnormal as the starting event. Take activation of the abnormal-reading indication as the ending event. Suppose the allowed interval is one second while monitoring is active. These are example design decisions, not limits supplied by MEMO.

The resulting statement is: “While monitoring is active, the monitor shall start the abnormal-reading indication within one second of classifying a reading as abnormal.” The trigger, response, limit and operating condition are now explicit. The project must also define the classification behavior and the indication being referenced.

The acceptance criterion uses the same interval. A test must observe the classification event and indication start on the tested configuration. A test that measures from stimulus application includes acquisition and classification delays as well; it would assess a different interval. The verification procedure must therefore specify how the relevant events are observed.

Store the requirement text in native `doc`. `acceptanceCriteria` records the basis for deciding whether an assessment passes. If the project uses structured authoring fields such as `conditionClause` and `systemResponse`, keep them consistent with that text. These fields do not establish that the wording has been checked or that the requirement has been met.

## Connect source, satisfaction and verification

`DerivesFrom` points from the source driver to the resulting requirement. Native `satisfy` identifies the design intended to meet the requirement. A verification case specifies the assessment target, method and acceptance criteria. These relationships distinguish the reason for the requirement from its proposed implementation and assessment.

[![The user need motivates a timed response. The design identifies indicateCondition as the function intended to meet the requirement.](../assets/modeling/monitor-requirement.svg){ .memo-presentation-graphic }](../assets/modeling/monitor-requirement.svg)

```sysml
package condition_monitor_requirements {
    private import memo::*;

    requirement timelyRecognition : Need {
        doc /* The clinician needs to notice an abnormal condition promptly. */
    }
    requirement alertResponse : Requirement {
        doc /* While monitoring is active, the monitor shall start the abnormal-reading indication within one second of classifying a reading as abnormal. */
        attribute :>> requirementType = RequirementTypeKind::system;
        attribute :>> acceptanceCriteria = "The interval from abnormal classification to indication start is at most one second while monitoring is active";
    }
    action indicateCondition : SystemFunction;

    connection : DerivesFrom
        connect timelyRecognition to alertResponse;
    satisfy alertResponse by indicateCondition;
}
```

The requirement and function remain different elements. A future design can change how the indication is implemented while keeping the same obligation and its source.

## Record supporting constants and notifications

<a id="systemconstant"></a>

`SystemConstant` represents a named design value used by requirements or calculations. Give a shared value one identity rather than repeat it in unrelated text. A constant supplies a value; a requirement states the acceptable behavior or constraint on that value.

<a id="notificationspec"></a>

`NotificationSpec` describes a notification entry, including the conditions and response properties declared by the ontology. Use it when notifications need consistent identities and specification detail. The implemented control or indication belongs to the user-interface design and links back to its obligations.

`IntendedUse` provides a top-level operational obligation, while `ReasonablyForeseeableMisuse` supplies human-factors risk context. Their source packages remain [Operational](operational.md) and [Human factors](human-factors.md). Their role as requirement inputs does not move them into the requirements package.

The [verification and validation page](verification-validation.md) explains how to keep the checking plan separate from its result. The [requirements API](../sysml-api/assurance/requirements/memo_requirements.md) gives exact property types.

<!-- element-reference:start -->
## Element reference

<!-- layer-element-overview:start -->
[![All elements in the requirements, grouped by purpose, with their SysML kinds and parent types.](../assets/ontology/elements-requirements.svg){ .memo-presentation-graphic }](../assets/ontology/elements-requirements.svg)

[How to read the diagrams](foundations/index.md#how-to-read-the-figures).

[Open the diagram](../assets/ontology/elements-requirements.svg) · [Download the editable diagrams](../assets/ontology/layer-element-overviews.drawio)
<!-- layer-element-overview:end -->

### Needs and design obligations

| Element | Description | Declaration |
| --- | --- | --- |
| [`Need`](#need) | A stakeholder expectation or problem, with its source, holder and need category. | [API](../sysml-api/assurance/requirements/needs/memo_needs.md#need) |
| [`Requirement`](#requirement) | A specified design obligation with source information and acceptance criteria. | [API](../sysml-api/assurance/requirements/memo_requirements.md#requirement) |
| [`RiskDriver`](#riskdriver) | A requirement-source family specialized by risk-related elements such as risks and threats. | [API](../sysml-api/assurance/requirements/memo_requirements.md#riskdriver) |

### Supporting specification records

| Element | Description | Declaration |
| --- | --- | --- |
| [`SystemConstant`](#systemconstant) | A named design value shared by requirements or calculations. | [API](../sysml-api/assurance/requirements/memo_requirements.md#systemconstant) |
| [`NotificationSpec`](#notificationspec) | A specification entry describing a notification's conditions and response properties. | [API](../sysml-api/assurance/requirements/memo_requirements.md#notificationspec) |

The [SysML reference](../sysml-api/index.md) also lists relationship definitions and enumeration values.
<!-- element-reference:end -->
