# Why MEMO

A device change can affect requirements, risk analyses and tests maintained in different tools. Reviewing that change requires more than finding records with matching identifiers. The reviewer needs to know which behavior changed, which parts implement it, and whether existing evidence covers the revised design.

MEMO models those relationships explicitly. The example below shows why the context of a requirement-to-test link matters during a design change.

![A shared model connects clinical intent, system behavior, and architecture to risk controls, verification evidence, and change-impact paths.](../assets/memo-shared-model.svg){ .memo-presentation-graphic }

## The engineering problem

The information needed for a change review is often distributed across several
engineering artifacts and tools:

| Engineering information | Typical location |
|---|---|
| Intended use, users, and clinical workflow | user needs, use specifications, and clinical documents |
| Required behavior | system requirements, software requirements, and behavior models |
| Design responsibility | architecture descriptions, interface specifications, hardware design, and software design |
| Hazards and controls | risk-management files, safety analyses, and cybersecurity analyses |
| Verification and evidence | test protocols, test results, analysis reports, and review records |

A traceability matrix can record an association such as `SW-REQ-104 → TC-221`. To determine whether the test covers the current design, the reviewer also needs its procedure, conditions, result and tested configuration.

Answering that question requires three kinds of context:

| Context | What must be known |
|---|---|
| **Rationale and behavior** | the use scenario that requires the behavior and the system function that expresses the responsibility |
| **Design and risk** | the architecture element responsible for the function and the hazards or risk controls that depend on it |
| **Evidence applicability** | the operating conditions exercised by the test and the design and product baseline to which the result applies |

A linked test can therefore contribute to reported coverage even when its result applies only to an earlier configuration.

Consider a patient-controlled analgesia pump. `SW-REQ-104` requires the pump to
reject **every** patient bolus request while the lockout is active. `TC-221`
exercises the physical bolus button and confirms that no dose is delivered. The
test passes.

The next baseline adds a touchscreen as an alternate way to request a bolus.
The button and its passing test remain valid, while the touchscreen introduces
a second input path through a new event adapter. `SW-REQ-104` remains linked to `TC-221`, so the matrix reports coverage.
However, no lockout test has exercised the touchscreen path.

The review must identify both request paths and determine whether the lockout behavior has been checked on each. Linking the test to the exercised scenario distinguishes its coverage from the additional touchscreen path.

![The button and touchscreen are alternate paths to the same bolus handler. The linked test covers the button path, while the touchscreen path remains untested.](../assets/home-generic-trace.svg){ .memo-presentation-graphic }

## Design change affects the complete chain

A change to one part of the device can affect information maintained by several
disciplines. Examples include:

| Change | Information that may require review |
|---|---|
| A clinical workflow changes | use cases, operative scenarios, user tasks, functions, hazards, and validation |
| A function changes | requirements, allocations, interfaces, failure analyses, controls, and verification cases |
| Responsibility moves between components | architecture allocations, interfaces, implementation, risk controls, and tests |
| A software or hardware baseline changes | realized configuration, verification procedures, results, and evidence applicability |
| An operating condition changes | scenario assumptions, hazards, control effectiveness, and test conditions |
| An AI or automation model changes | data assumptions, operating scenarios, performance limits, hazards, and verification evidence |

Existing document links can continue to resolve after the claim represented by
the link has changed. A test report remains available even when it applies to
an earlier behavior or product baseline. A risk control remains listed even
when its implementation has moved to another component.

A passing test therefore supports a claim only when the tested scenario,
behavior, configuration, conditions, and baseline match the claim under review.
Change-impact analysis must be able to follow all of those dependencies.

## Architecture provides the connection

A component allocation identifies which part of the design performs a function. Interfaces identify where data or commands enter and leave that part. These relationships help locate the implementation affected by a changed requirement or operating condition.

Risk analyses and tests can refer to those same components and interfaces. If an interface changes, the reviewer can find the connected analyses and tests and assess their applicability. See [Architecture](../ontology/architecture/index.md) for the layer structure and its relationships.

### Why architecture is difficult to maintain

The following structural causes affect established
organizations as well as code-first product teams:

| Cause | Effect on the engineering model |
|---|---|
| **Team boundaries** | systems, software, risk, cybersecurity, V&V, and quality maintain different working artifacts |
| **Document-centered delivery** | specifications, risk files, protocols, and reports receive more maintenance than the architecture model |
| **Code-first development** | design intent, architecture boundaries, and interface assumptions remain implicit in source code, tests, and developer knowledge |
| **Acquired and legacy products** | inherited artifacts use different tools, terminology, and engineering structures; architecture and original design rationale may be incomplete or unavailable |
| **Adoption effort** | a modeling tool provides notation, while the team still has to define the ontology, model structure, viewpoints, and workflow |

The implementation remains the executable description of product behavior.
The architecture records intent, responsibility, interfaces, allocation, and
safety assumptions. Keeping both connected allows implementation changes to be
reviewed against the complete system design.

## Relationships need defined semantics

An allocation, a satisfaction relationship and an evidence link require different interpretations. Allocation assigns a function to a component. Satisfaction identifies a design element intended to meet a requirement. An evidence link identifies a record produced by an assessment.

MEMO uses native SysML relationships where they express the required meaning. Its own definitions add relationships such as `Mitigates` and `ControlImplementedBy`, with declared endpoint types and additional properties.

[What is MEMO: read each relationship by its meaning](../what/index.md#read-each-relationship-by-its-meaning)
provides the relationship definitions and examples. The
[ontology](../ontology/index.md) documents the individual elements and their
connections.

## MEMO's purpose

MEMO supplies reusable definitions for these model elements and relationships.
[What is MEMO](../what/index.md) explains the library, model structure and project use.

The recorded relationships can be used for two kinds of check:

![Completeness checking follows the required engineering path; change-impact analysis traverses typed relationships from a changed model element to the affected review scope.](../assets/memo-purpose-checks.svg){ .memo-presentation-graphic }

1. **Completeness checking** — determine whether the required architecture and
   assurance connections are present.
2. **Change-impact analysis** — follow a changed scenario, function,
   component, interface, requirement, hazard, control, or baseline to the
   connected elements for review. A connection identifies a possible dependency; a reviewer must determine the effect of the change.

[Continue to What is MEMO →](../what/index.md)
