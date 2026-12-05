# GPCA bolus-lockout example

The GPCA example includes a lockout that prevents a patient bolus from starting while the lockout or maximum-bolus constraints are active. This page follows the model elements used to describe that control and its verification. The complete source is under [`examples/gpca-pump`](https://github.com/memoarchitect/memo/tree/main/examples/gpca-pump).

<a id="the-scenario-in-plain-language"></a>

## The operating situation

A patient requests an additional dose, or bolus, while therapy is active. The pump must determine whether a bolus is allowed. During lockout it must reject the request. The risk analysis connects lockout and maximum-dose enforcement to the opioid over-infusion hazard.

<a id="the-thread"></a>
<a id="the-same-thread-with-real-identifiers"></a>

## Elements in the example

`lockoutControl` (`RC-001`) records the risk control. A `Mitigates` relationship connects it to `overdoseHazard` (`HZ-001`). The software module `gpcaSoftware.infusionMgr` (`SW-005`) implements infusion-management behavior. The model allocates `fnEnforceLimits` to that module.

The verification case `vcLockout` (`VER-002`) specifies a test with the acceptance criterion “No patient bolus initiated when lockout or max bolus constraints active”. Its verification objectives include `reqCs25`, `guaranteeLockoutPreventsBolus` and `tcBolusResponse`. Its subjects include the control, infusion-manager module and limit-enforcement function.

`ProducesEvidence` connects this case to `evidenceLockout` (`EVD-001`). That record is a `MemoEvidence` element with version `0.1.0`, development lifecycle state and draft integrity status. It is an example evidence record, not a reported passing test execution. A review of an implemented device would need the applicable procedure, observations and tested configuration.

<a id="compiling-the-argument"></a>

## What model validation checks

consistency checking evaluates the selected model rules. A rule can report a missing relationship or required property, such as a control without verification. Such a check establishes only the condition encoded by that rule. It does not execute the bolus behavior or establish that the lockout prevents a dose.

The [rules reference](../reference/areas/rules.md) describes the available rule groups. The project methodology and rule policies determine which checks apply to a model.

<a id="why-this-thread-works"></a>

## Reviewing a lockout change

After a lockout-interval change, review the affected requirement, timing constraint, limit-enforcement behavior and test acceptance criteria. The existing relationships identify those records. The reviewer must decide which procedures need revision and which assessments must be repeated.

A newly linked evidence record is insufficient by itself. The review needs an observed result from the changed implementation under the applicable conditions.

## Next

- [Adopting MEMO](../how-to/adopt.md) describes how to select the scope of an initial model.
- [GPCA Pump case study](../case-studies/gpca/index.md) describes the larger model and its views.
- [Relationships](../reference/building-blocks.md#relationships) lists the relationship definitions and their declared ends.
