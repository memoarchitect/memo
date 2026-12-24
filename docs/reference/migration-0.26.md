# Move a model to MEMO 0.26

This guide covers the ontology changes between 0.24.0 and 0.26. The ontology changed in 0.26.0; 0.26.1 changes no ontology element.
Read the [0.26.0 release notes](../release-notes/0.26.0.md) for the complete change list.
The repository version does not establish which version a package registry currently serves.

## Choose the right product guide

| Task | Guide |
| --- | --- |
| Change model types, imports and relationships | This page |
| Configure compilers, validate or automate exports | [Tools 0.26 guide](https://memoarchitect.com/memo-tools/start/release-0.26/) |
| Edit layers, review diagrams or prepare documents | [Architect 0.26 guide](https://memoarchitect.com/memo-architect/users/release-0.26/) |

## Preserve the starting point

1. Commit the model and its dependency lock files.
2. Record the compiler and ontology versions used by the current model.
3. Compile the model before the upgrade.
4. Save the current rule findings for comparison.
5. Install matching Ontology, Tools and Architect versions if you use the applications.

For application projects, use `memo-architect upgrade 0.26.1` when that version is available in your configured registry.
A plain SysML project can depend on the ontology alone.
Use the [installation guide](../how-to/install/npm.md) for that workflow.

## Replace retired extension imports

AADL, cloud and container concepts now belong to the core architecture layers.
Messaging and ROS 2 are optional middleware packages.

| Previous import | Change in 0.26.0 |
| --- | --- |
| `memo_extension_aadl` | Remove the extension import; use the core architecture definitions. |
| `memo_extension_cloud` | Remove the extension import; cloud services and data stores are core. |
| `memo_extension_container` | Remove the extension import; container deployment is core. |
| `memo_extension_messaging` | Use `memo_middleware_messaging` or `memo::middleware::messaging`. |
| `memo_extension_ros` | Use `memo_middleware_ros` or `memo::middleware::ros`. |

Check qualified type references as well as import statements.
Clinical and Anatomy remain extensions.
See [Messaging](../ontology/middleware/messaging.md), [ROS 2](../ontology/middleware/ros.md) and [Extensions](../ontology/extensions/index.md).

The upstream OMG SysML v2 AADL library resides in `externals/sysmlv2-aadl`.
MEMO keeps its files verbatim and checks their hashes.
Compiler compatibility adaptations belong to the Tools providers; do not edit the vendored library to accommodate a compiler.

## Separate implementation from realization

The table below uses the names from version 0.26. When migrating to the [current deployment model](../ontology/realization.md#packaging-installation-and-execution), first change runtime allocations from `DeployedOn` to `RunsOn`. Then change `DeploysTo` to `DeployedOn` for installation and `BuildsInto` to `PackagedIn` for packaging.

| Question | Model records |
| --- | --- |
| What code do we build? | `SoftwareModule`, `SoftwareSubprogram` and other software items |
| What executes and communicates? | `SoftwareProcess`, `SoftwareThread`, `FirmwareComponent`, `CloudService` |
| What crosses a boundary? | Software ports, hardware ports and typed interfaces |
| What built artifact contains the software? | `SoftwareDeploymentUnit`, `ContainerImage`, `BuildsInto` |
| Where is the artifact installed? | `DeploysTo`, `ProcessingNode` |
| Where does runtime software execute? | `DeployedOn`, runtime environments and processing nodes |
| What physically hosts a node? | `HostedBy` |

The next release renames these relations: `BuildsInto` becomes `PackagedIn`, `DeployedOn` becomes `RunsOn`, and `DeploysTo` becomes `DeployedOn`. It also replaces `HostedBy` with containment. This page uses the 0.26 names. See [Deployment relations renamed](../release-notes/next.md#deployment-relations-renamed) and [Containment replaces HostedBy](../release-notes/next.md#containment-replaces-hostedby).

`BuildsInto` now accepts any `SoftwareElement` as its source.
Its source end is `softwareItem`, replacing `module`.
Rename an explicit redefinition of that end in your model.

Keep ownership distinct from deployment.
A software thread belongs in the implementation tree even when an allocation places it on a runtime environment.
See [Implementation](../ontology/implementation.md), [Realization](../ontology/realization.md) and [the placement decision guide](../ontology/implementation-vs-realization.md).

## Review the new findings

New findings can expose missing engineering information in a model that previously compiled.
Compilation and methodology rules answer different questions.

| Rules | Review |
| --- | --- |
| `CR-ONT-109`–`CR-ONT-112` | Logical ownership, software/hardware roots and realization coverage |
| `CR-ONT-113`–`CR-ONT-115` | Build, deployment and physical hosting |
| `CR-ONT-116`–`CR-ONT-119` | Patient contact, realization of parts and typed implementation interfaces |
| `CR-ONT-120`–`CR-ONT-123` | Hazard traces, legal containment and reference-only virtual groups |
| `CR-ONT-124`–`CR-ONT-129` | Thread deployment and timing, AADL category, deployment ends and layer membership |

`CR-MED-050` is removed: native port direction expresses the interface direction.
`CR-ONT-032` asks for contact nature and duration only when `patientContact` is true.
An unanswered contact question is reported separately by `CR-ONT-116`.

Inspect each finding before you add a relationship.
Tailor a rule only through a recorded project policy with its reason and authority.
Do not create a relationship solely to raise a completeness score.

## Review groups, viewpoints and presentation

- `VirtualSystem` groups systems through references. It does not own their parts.
- `MemoViewpointCategory` supplies an `idPrefix`; a viewpoint supplies its `idCode` and category.
- `KindRendering` supplies kind colours that subtypes inherit.
- `MemoDirectionWords` supplies the words used to describe a port's direction.
- A rule can declare a `subjectCondition` and a `fix` for the workbench.

A constituent system released separately keeps its definition in its own package.
The exception in `CR-ONT-106` supports that release structure.

## Check the upgraded model

1. Compile the model with its selected compiler.
2. Resolve obsolete imports and end names.
3. Run the full methodology validation.
4. Compare findings against the saved starting point.
5. Review build and deployment links in each system's scope.
6. Check authored views and generated documents against the model.
7. Commit the source changes and regenerated dependency locks together.

If your team supports more than one compiler (SysIDE, OpenSysML or SysML Toolkit), check the model with each.
The OMG specification remains the authority when compiler diagnostics disagree.
