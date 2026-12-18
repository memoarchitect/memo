# Worked examples

These pages explain models included in the repository. Choose the modeling problem you want to study. Each example identifies the elements it uses and links to its source.

In Architect, open the example project and choose **Books**. Each focused example includes a shared book. Use **Tiles** to choose a viewpoint, then open a section and compare its diagram with the corresponding SysML source. For a multi-chapter example, try the [diagram samples](sysml-diagram-samples.md).

Keep the example's `dashboards/` folder when copying it. The book records the system and selected view IDs. The definitions and diagrams remain in `model/`.

For a quick check, open `examples/temperature-alarm` in Architect. Choose
**Books → Temperature alarm overview**. The book's `systemId` selects the
system, `chapters` orders the viewpoints, and `sections` lists each chapter's
view IDs. If a section is missing, compare those IDs with the model declarations.

| Example | What to study |
| --- | --- |
| [Temperature alarm](temperature-alarm.md) | An alarm task connected to its detection function, risk control and verification |
| [Manual surgical instrument](manual-surgical-instrument.md) | Mechanical decomposition and patient contact |
| [Reusable instrument](reusable-instrument.md) | Cleaning, inspection and reprocessing |
| [Gastric bypass variants](gastric-bypass-variants.md) | Comparing platforms, procedure estimates and trade studies |
| [Functional, logical, physical](functional-logical-physical.md) | A logical component realized by software and mechanics |
| [Software-only medical device](software-only-medical-device.md) | Software architecture and its execution context |
| [Embedded infusion pump](embedded-infusion-pump.md) | Software modules, runtime components and deployment |
| [Connected patient monitor](connected-patient-monitor.md) | Interfaces, trust boundaries and cybersecurity |
| [IVD laboratory system](ivd-laboratory-system.md) | Material, fluid and coded-measurement flows |
| [Surgical robot](surgical-robot.md) | Independent channels and interlocks |
| [Multidimensional layers](multidimensional-layers.md) | Presenting the same component in different views |
| [Standard SysML diagram samples](sysml-diagram-samples.md) | Selecting a standard SysML v2 view kind |

For instructions on building a model, use the [tutorials](../tutorials/index.md).
Each example here explains one concept. Complete, end-to-end models live in their own repositories:

- [memo-gpca-example](https://github.com/memoarchitect/memo-gpca-example): the GPCA infusion pump reference model, described in the [GPCA case study](../case-studies/gpca/index.md) with its source material and review views.
- [memo-surgical-robotics-example](https://github.com/memoarchitect/memo-surgical-robotics-example): a full surgical robotic system and the robot cell product family, a system of systems with a robotic arm modelled down to realization.
