# Worked examples

These pages explain models included in the repository. Choose the modeling problem you want to study. Each example identifies the elements it uses and links to its source.

In Architect, open the example project and choose **Books**. Each focused example includes a shared book. Use **Tiles** to choose a viewpoint, then open a section and compare its diagram with the corresponding SysML source. For a multi-chapter example, try the [diagram samples](sysml-diagram-samples.md).

Keep the example's `dashboards/` folder when copying it. The book records the system and selected view IDs. The definitions and diagrams remain in `model/`.

For a quick check, open `examples/temperature-alarm` in Architect. Choose
**Books → Temperature alarm overview**. The book's `systemId` selects the
system, `chapters` orders the viewpoints, and `sections` lists each chapter's
view IDs. If a section is missing, compare those IDs with the model declarations.

--8<-- "docs/_snippets/worked-examples.md"

For instructions on building a model, use the [tutorials](../tutorials/index.md).
Each example here explains one concept. Complete, end-to-end models live in their own repositories:

- [memo-gpca-example](https://github.com/memoarchitect/memo-gpca-example): the GPCA infusion pump reference model, described in the [GPCA case study](../case-studies/gpca/index.md) with its source material and review views.
- [memo-surgical-robotics-example](https://github.com/memoarchitect/memo-surgical-robotics-example): a full surgical robotic system and the robot cell product family, a system of systems with a robotic arm modelled down to realization.
