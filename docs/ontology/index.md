# The ontology

MEMO is an ontology for medical-device engineering. An ontology defines the concepts used in a subject area and how they relate to one another. MEMO uses those definitions to describe a device, the work in which it is used, and the requirements, risk analyses and assessments associated with its design.

MEMO is implemented as a SysML v2 library. A project imports the library and uses its definitions to describe a particular device. The library defines the available element types, properties and relationships; the project supplies the design and assessment records.

## How the model is organized

[Architecture](architecture/index.md) describes the device and its use. The five layers distinguish operational work, functions, logical structure, implementation and deployment. Each layer has its own kinds of elements. Relationships connect the layers: a function can be allocated to a logical component, and that component can be realized by software or hardware.

[Assurance](assurance/index.md) describes requirements, risks, controls and verification or validation records. These records refer to the architecture being assessed. For example, a risk control can be implemented by a particular UI element. A test run can record the result of checking that implementation in a specified configuration.

[Foundations](foundations/index.md) explains the shared SysML constructs, identity properties and notation used in both areas. Read it first if the distinction between a definition, a usage and a relationship is unfamiliar. It also covers the viewpoints, artifacts and methodology used to organize engineering work.

The [Clinical extension](extensions/clinical.md) adds procedure-specific fields to the base clinical workflow. It uses the common operational model for use cases, workflows and scenarios.

## Example: an abnormal-reading indication

Consider a monitor with this example requirement: after detecting an abnormal reading, it must start an indication within one second. The requirement must define what counts as detection and what counts as the start of the indication. It must also state the operating conditions under which the limit applies. Otherwise, two tests could measure different intervals and report conflicting results.

The functional model describes the actions involved: acquire the reading, compare it with a limit, and request the indication. The logical model allocates those actions to components and describes their interfaces. The implementation model identifies the selected code, runtime tasks and hardware. The deployment model identifies the software image and execution platform used by the device being tested.

A verification case for the delay specifies the input used to produce an abnormal reading, the timing measurement and the pass criterion. A test run records the tested item, software version, configuration, measured delay and verdict. The case is reusable; each execution has its own result.

The distinction matters after a software change. The requirement and test procedure may remain applicable, while an earlier result still describes only the version that was tested. A link to a passing test is insufficient unless the result applies to the configuration under review.

## Where to find a definition

Each architecture layer and assurance discipline has one explanatory page. It describes the elements that belong together, their relevant properties and relationships, and examples of their use. The tutorials develop larger models in steps.

The [SysML reference](../sysml-api/index.md) contains the exact source declarations, including property types, inheritance and relationship ends. Use it when you need to check the formal declaration after reading an explanation.

## Optional extensions

[Extensions](extensions/index.md) add definitions for Clinical procedures, Anatomy, AADL, Cloud, Containers, Messaging and ROS 2. Each guide identifies its new types and the base types it reuses.
