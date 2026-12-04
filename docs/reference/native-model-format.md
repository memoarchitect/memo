# Native model format

SysML declares the model elements, relationships, imports and methodology binding. YAML files locate source packages, pin dependency versions and configure commands; they do not declare model semantics.

## Model content and application settings

SysML declares what the model contains. A package locator tells an application where to find that source. Compiler, server and editor settings control the application; they do not define requirements, components or relationships.

## Layout

```text
model/
  methodology/
    project.sysml                       identity and method binding — the entrypoint
  catalog/
    architecture/
      operational/  functional/  logical/  implementation/  realization/
      decisions/
    assurance/
      requirements/  safety_risk/  cybersecurity/  human_factors/
      verification_validation/
    viewpoints/
      <viewpointName>/
        viewpoint.sysml                 defines or binds a viewpoint
        views/<viewName>.sysml          views it governs
    artifacts/
      assets/       catalog.sysml + payload files
      reviews/      comments.sysml, notes.sysml, rationales.sysml
      documents/    templates/  analyses/  configuration_management/
    traces.sysml                        cross-namespace relationships
memo.package.yaml                       REQUIRED locator (identity + entrypoint + include)
memo.lock.yaml                          optional generated resolution record
```

Only the namespace mirroring is normative. Filenames and directories provide a default layout.
Parsed package ownership determines origin.
Neither `activities.sysml` nor `model/methodology/project.sysml` is a mandatory filename.

## The entrypoint

The entrypoint is named by `entrypoint` in `memo.package.yaml`. It is a
locator, not semantics: it says WHERE identity and import scope start, and the
SysML file it names still says WHAT they are.

```yaml
name: my-project
entrypoint: model/methodology/project.sysml
include: [model]
```

The locator names the entrypoint explicitly. `model/methodology/project.sysml` is the layout used by the examples; another source path can serve the same purpose. `include` identifies the directories containing the model's source.

The ontology package uses `src/` for its reusable library. Projects normally keep their own model under `model/`. These locations organize the repository; the SysML packages and imports determine names and visibility.

## Depending on another package

A model can use its own reusable package, such as shared parts for a product family.
That package can have a version independent of the model. The model
lists it under `dependencies` in `memo.package.yaml`, with the versions it
accepts:

```yaml
dependencies:
  robot-platform: "^1.0.0"
```

The dependency declaration identifies an accepted package version. Resolving and installing that package is a package-management task; see [MEMO Tools](https://memoarchitect.com/memo-tools/).

The model selects dependency content through imports, just as it selects its own sources.
A dependency package that nothing imports contributes no model element. Imported elements belong to the model's resolved content.
Links can name them, and parts can use them as types.
The package still owns them.
They keep their package identity.
Rules assess the model's own content, not the imported package's content. To change one, change
the package and take the new version.

The entrypoint file imports what the model uses and declares its binding:

```sysml
package infusion_pump_catalog {
    private import memo::*;
    private import ScalarValues::*;

    private import memo_core_enumerations::*;
    private import memo_methodology_core::*;
    private import memo_methodology_profiles::*;

    private import infusion_pump_architecture::*;
    private import infusion_pump_assurance::*;

    part projectMethodBinding : ModelMethodBinding {
        @MemoIdentity { :>> providedId = "PMB-001"; :>> label = "Infusion pump model method binding"; }
        attribute :>> modelName = "Infusion Pump";
        ref :>> selectedMethodology = mdDefaultDefinition;
        attribute :>> scopeMode = ScopeModeKind::explicit;
    }
}
```

`selectedMethodology` is a typed SysML reference, not a string. There is no
`methodologyId` to keep in sync with anything.

Use `ModelMethodBinding` and `modelName`. The former `ProjectMethodBinding`
and `projectName` spellings were removed in 0.15.0.

## Selection

Two native facts decide what a model contains:

1. **The import graph.** Starting at the entrypoint's package, imports are
   followed transitively. A package the graph does not reach is not in the
   model, however many manifests point at it. An import naming a package no
   resolved source declares is a diagnostic.
2. **The method binding.** It names one methodology. What the packages
   declaring that methodology and its base chain publicly import, and what the
   binding's own package publicly imports, is what is selected.

A resolved package is resolved in full: everything it supplies is loaded, and
effective scope then decides what is *active*. Loading and selecting are
different questions with different answers.

## Scope

A methodology selects packages by **publicly importing** them in the package
that declares it. Nothing else lists them:

```sysml
package gpca_methodology {
    private import memo_methodology_core::*;
    private import memo_methodology_profiles::*;

    public import memo_architecture_operational::*;   // a layer
    public import memo_assurance_safety_risk::*;      // one package
    public import memo_rules_closure::*;              // the rules it runs

    part gpcaMethodDefinition : MethodologyDefinition {
        ref :>> baseMethodology = mdDefaultDefinition;
        attribute :>> scopeMode = ScopeModeKind::explicit;
        ref :>> includedStandard = (iso14971, iec62304, …);
        attribute :>> includedArtifactKind = (ArtifactKind::plan, …);
        ref :>> includedViewpoint = (contextViewpoint, riskViewpoint, …);
    }
}
```

The selection is the transitive closure of public imports from the packages
that declare the selected methodology and its base chain. A public import passes imported members on to other packages.
A private import serves only the importing package and selects nothing. Because the package is the selection, a package
declares one methodology. A misspelled package is an import the compiler
rejects, so a selection cannot silently name nothing.

- **A layer** is selected through its layer package.
  Each architecture layer has one: `memo_architecture_operational`, `…_functional`, `…_logical`, `…_implementation` or `…_realization`.
  It publicly imports every package in that layer's namespace.
  A test checks that coverage.
- **An extension** is selected through its facade, `memo_extension_<name>`,
  which publicly imports the extension's packages and the extensions it builds
  on (see `extensions/README.md`).
- **A model** adds to the selection the same way: a public import in the
  package that declares its `ModelMethodBinding`.

```sysml
package ros_mobile_robot_project {
    private import memo::*;
    public import memo_extension_ros::*;

    part projectBinding : ModelMethodBinding {
        ref :>> selectedMethodology = mdDefaultDefinition;
    }
}
```

`scopeMode` makes the empty case unambiguous:

| Mode | Meaning |
| --- | --- |
| `explicit` | Only what is selected. **A package that publicly imports nothing selects nothing.** |
| `allAvailable` | Everything the resolved packages provide. The methodology's package imports nothing publicly. |

`allAvailable` is spelled that way because SysML v2 reserves `all` as a keyword.

A methodology specializes at most one base — `ref baseMethodology :
MethodologyDefinition[0..1]` — so single inheritance is a multiplicity, not a
convention. The base supplies inherited methodology choices; the child supplies its selected scope mode.

Standards, viewpoints and artifact kinds remain typed references.
A `RulePolicy` uses the string `targetCategory` to name a layer namespace.
A value cannot reference a package.

## Rule tailoring

Every rule is a `constraint def` specializing `MemoConsistencyRule`, carrying a
stable ID and a tailoring class:

```sysml
constraint def ThreatMitigationRule :> MemoConsistencyRule {
    attribute id = "CR-MED-040";
    attribute tailoring = RuleTailoringKind::assurance;
    attribute appliesTo = "Threat";
    attribute severity = RuleSeverityKind::error;
    …
}
```

| Class | Can disable? | Can replace? |
| --- | --- | --- |
| `invariant` | No | Only in an ontology release |
| `assurance` | Yes, with rationale | Yes, through explicit replacement |
| `methodology` | Yes in a child methodology | Yes, through explicit replacement |

A methodology tailors a rule with a nested `RulePolicy`:

```sysml
part disableThreatMitigation : RulePolicy :> rulePolicy {
    ref :>> targetRule : ThreatMitigationRule;
    attribute :>> disposition = RuleDispositionKind::disabled;
    attribute :>> rationaleText = "the prototype has no network interface";
    attribute :>> authority = "GPCA Systems Engineering Lead";
    attribute :>> approvalReference = "GPCA-DHF-CR-0007";
}
```

Identify the rule by narrowing the reference's type, as shown above.
A qualified SysML reference already identifies the rule.
A parallel `targetRuleId : String` would introduce another identifier system, so it is absent. The stable rule ID survives on the rule, for audit
records and diagnostics — a different job from being the reference mechanism.

Binding a *value* to a `constraint def` is not portable: a SysML v2 compiler rejects it,
because a value must be a feature. Narrowing the type is the portable form.

The target rule must belong to the resolved rule set. A replacement must identify an existing rule, and the policy must record its rationale. Stable rule identifiers distinguish rules in review and diagnostic records.

## What is not enforcement

`predicateExpression` is the executable rule form. Methodology resolution determines which rules apply, their severity and their disposition. It does not execute those rules or establish that a model passes them. Run model validation separately after resolving the methodology.

## Tool configuration

Package resolution, compiler selection, command options and lockfile handling are documented in [MEMO Tools](https://memoarchitect.com/memo-tools/). Server, editor and renderer settings are documented in [MEMO Architect](https://memoarchitect.com/memo-architect/).

Use the SysML declarations above for model meaning. Use the application documentation for operating the tool.

<a id="the-one-rule"></a>
<a id="application-settings"></a>
<a id="verifying-a-model"></a>
