# Architecture

The architecture model describes the system's use, behavior, structure and deployment. MEMO separates these descriptions into five layers because they contain different information. A function describes behavior; a software module describes code structure; a processing node describes where built software executes.

The same device appears in all five layers. The model relates the descriptions through explicit relationships rather than putting every element in a single hierarchy. Function decomposition, component decomposition and physical assembly structure are separate hierarchies.

## What each layer describes

The [Operational layer](../operational.md) describes use cases, participants, use conditions and work. A use case states what someone wants to achieve. A workflow analyzes the work needed to achieve it. Scenarios describe individual paths through that work, including alternate paths. For a monitor, this includes the clinician attaching a probe, obtaining a reading and responding to an abnormal result.

The [Functional layer](../functional.md) describes the behavior required of the system. Functions decompose into smaller functions. Inputs, outputs and flows describe what those functions exchange. For the monitor, acquiring a reading, evaluating its limit and producing an indication are functions. This description can be written before selecting their hardware or software implementation.

The [Logical layer](../logical.md) describes system boundaries, components and interfaces. Function allocation identifies the component responsible for a function. For example, an evaluation component can receive readings from a sensing component and send an indication request to a display component. Their logical interfaces describe the interaction before a bus or software API is selected.

The [Implementation layer](../implementation.md) describes the chosen software, hardware and user interface. It distinguishes code modules from runtime components such as tasks and services. It also describes physical assemblies and components. In the monitor, this includes the limit-evaluation library, its calling task, the sensor board and the rendered indication.

The [Realization layer](../realization.md) describes the built and deployed configuration. It relates source modules to a software deployment unit, that unit to an execution node, and the node to its physical host. It also describes memory bindings, physical connections and end-to-end paths used in resource and timing analysis.

[![The five architecture layers and their connecting relationships](../../assets/ontology/overview-layers.svg)](../../assets/ontology/overview-layers.svg)

## How the layers are connected

Suppose the functional model contains `evaluateReading`, and the logical model contains an evaluation component. Native `allocate` records that the component is responsible for the function. This allocation does not make the function a child of the component. The function retains its position in the functional decomposition.

`RealizedBy` connects that logical component to its software or hardware implementation. A software module can then contribute to a built image through `PackagedIn`. `DeployedOn` identifies the `ProcessingNode` where the image is installed. `RunsOn` links each running component to its execution host. The assembly contains the processor through nesting or `ContainsPart`. See [packaging, installation and execution](../realization.md#packaging-installation-and-execution).

Each relationship records a specific design decision. If the code moves to a different processor, the deployment changes. The functional decomposition need not change unless the required behavior also changes. A [design decision record](../logical.md#design-decisions) can identify the alternatives considered and explain the selected arrangement.

The layers are not required project phases. A team can start with an existing implementation or develop several layers at the same time. A relationship can be added when both of its ends are known. Whether the resulting model is complete depends on the purpose of the review and the applicable rules.

## How assurance uses the architecture

[Assurance](../assurance/index.md) refers to these same elements when specifying requirements, assessing risks and recording evidence. A response-time requirement can constrain the alerting behavior. A test case can check it on a deployed configuration. The allocation and deployment relationships identify the relevant design, but the test result must establish whether it meets the requirement.

Read the layer page for the kind of information you need to model. Each page explains its elements together and shows their use in SysML.
