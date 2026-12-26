# The ontology

MEMO is an ontology for medical-device engineering. An ontology defines the concepts used in a subject area and how they relate to one another. MEMO uses those definitions to describe a device, the work in which it is used, and the requirements, risk analyses and assessments associated with its design.

MEMO is implemented as a SysML v2 library. A project imports the library and uses its definitions to describe a particular device. The library defines the available element types, properties and relationships; the project supplies the design and assessment records.

[Worked examples](#worked-examples) · [GPCA pump](../case-studies/gpca/index.md) · [Surgical robot](../case-studies/surgical-robot/index.md)

## How the model is organized

[Architecture](architecture/index.md) describes the device and its use. The five layers distinguish operational work, functions, logical structure, implementation and deployment. Each layer has its own kinds of elements. Relationships connect the layers: a function can be allocated to a logical component, and that component can be realized by software or hardware.

[Assurance](assurance/index.md) describes requirements, risks, controls and verification or validation records. These records refer to the architecture being assessed. For example, a risk control can be implemented by a particular UI element. A test run can record the result of checking that implementation in a specified configuration.

[Foundations](foundations/index.md) explains the shared SysML constructs, identity properties and notation used in both areas. Read it first if the distinction between a definition, a usage and a relationship is unfamiliar. It also covers the viewpoints, artifacts and methodology used to organize engineering work.

The [Extensions](extensions/index.md) section covers the [Clinical](extensions/clinical.md), [Anatomy](extensions/anatomy.md) and [Risk analysis](extensions/risk-analysis.md) extensions. It also covers the optional middleware packages [Messaging](middleware/messaging.md) and [ROS 2](middleware/ros.md).

## Example: an abnormal-reading indication

Consider a monitor with this example requirement: after detecting an abnormal reading, it must start an indication within one second. The requirement must define what counts as detection and what counts as the start of the indication. It must also state the operating conditions under which the limit applies. Otherwise, two tests could measure different intervals and report conflicting results.

[![The monitor detects an abnormal reading at 0 s. The indication starts at 0.8 s, before the 1 s deadline.](../assets/ontology/indication-delay.svg){ .memo-presentation-graphic }](../assets/ontology/indication-delay.svg)

In this test, the reading crosses the limit before the monitor classifies it as abnormal. The requirement measures the delay from classification to the start of the indication. The time taken to classify the reading falls outside that interval.

### From the sensor to the indication

The temperature sensor supplies a reading. The controller classifies it. When the reading is abnormal, the controller requests an indication. The one-second interval begins when the controller produces `detected`.

[![The measurement flows from acquisition to classification. An abnormal result starts the interval before indication.](../assets/modeling/sensor-path.svg){ .memo-presentation-graphic }](../assets/modeling/sensor-path.svg)

```sysml
--8<-- "docs/assets/modeling/indication-delay.sysml:signals"
```

### Link the function to the physical sensor

Follow `acquireReading` through two relationships. The allocation assigns the function to the logical component `sensing`. The `RealizedBy` allocation identifies the physical part that implements that component, `temperatureSensor`.

[![Acquisition is allocated to sensing. The temperature sensor realizes sensing. The reading crosses readingLink to the controller.](../assets/modeling/sensor-allocation.svg){ .memo-presentation-graphic }](../assets/modeling/sensor-allocation.svg)

```sysml
--8<-- "docs/assets/modeling/indication-delay.sysml:sensor"
```

The last allocation identifies the interface that carries `sampleFlow`. The detection and indication functions both run on the controller. Their exchange stays inside that component.

### The requirement and the function

The requirement states the allowed delay. The `satisfy` statement identifies the function intended to meet it.

```sysml
--8<-- "docs/assets/modeling/indication-delay.sysml:requirement"
--8<-- "docs/assets/modeling/indication-delay.sysml:satisfaction"
```

### The test and its result

The verification case identifies the requirement and defines the timing criterion. Each execution produces a separate record.

[![The test checks alertResponse. The run exercises indicateCondition and records the verdict.](../assets/modeling/monitor-run.svg){ .memo-presentation-graphic }](../assets/modeling/monitor-run.svg)

```sysml
--8<-- "docs/assets/modeling/indication-delay.sysml:case"
```

In the timing diagram, the monitor met the requirement. The indication started **0.8 s** after classification, within the **1 s** limit. The measured value and verdict belong to `responseRun`. The `ProducesEvidence` connection identifies the test that produced the result.

```sysml
--8<-- "docs/assets/modeling/indication-delay.sysml:run"
```

[Download the complete SysML example](../assets/modeling/indication-delay.sysml) · [Compare two test runs](../modeling/views-evidence.md#recording-assessment-evidence)

The distinction matters after a software change. The requirement and test procedure may remain applicable, while an earlier result still describes only the version that was tested. A link to a passing test is insufficient unless the result applies to the configuration under review.

## Worked examples

The [hardware guide](../modeling/hardware.md) starts with a single connector. The [software guide](../modeling/software.md) shows how processes exchange data. The [ROS 2 guide](../modeling/ros.md) follows a reading from a function to a message on a topic.

--8<-- "docs/_snippets/worked-examples.md"

[Open the examples in MEMO Architect](../examples/index.md).

## Case studies

The [GPCA pump](../case-studies/gpca/index.md) follows a patient’s dose request through delivery, lockout and alarm handling. The [surgical robot](../case-studies/surgical-robot/index.md) connects a joint position check to a review of unintended motion.

[Browse the case studies](../case-studies/index.md)

## Where to find a definition

Each architecture layer and assurance discipline has one explanatory page. It describes the elements that belong together, their relevant properties and relationships, and examples of their use. The tutorials develop larger models in steps.

The [SysML reference](../sysml-api/index.md) contains the exact source declarations, including property types, inheritance and relationship ends. Use it when you need to check the formal declaration after reading an explanation.

## Optional extensions

The [Clinical extension](extensions/clinical.md) adds procedure-specific fields to the base clinical workflow. It uses the common operational model for use cases, workflows and scenarios. See [Choose an extension](extensions/index.md#choose-an-extension) for package dependencies and imports.
