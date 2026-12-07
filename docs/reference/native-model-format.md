# Native model format

A MEMO model declares its elements, relationships, imports and methodology binding in SysML v2. This page explains the MEMO conventions for organizing those declarations. SysML itself does not require a MEMO directory layout, YAML descriptor or methodology binding. A small standalone model can import the library and declare elements directly.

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

```

This is MEMO’s recommended source organization. SysML package membership determines ownership; directory and file names do not.
Neither `activities.sysml` nor `model/methodology/project.sysml` is a mandatory filename.

## The entrypoint

A MEMO project can designate a source package as its entrypoint. That package imports project content and declares a `ModelMethodBinding`. Its file is conventionally `model/methodology/project.sysml`, but another file can serve the same purpose.

## Depending on another package

A reusable package can supply shared parts for several models and have its own version. Make its SysML source available to the compiler, then import the package members your model uses. Importing does not transfer ownership: the reusable package still owns its definitions.

Dependency installation, accepted versions and package locators belong to the [MEMO Tools package documentation](https://memoarchitect.com/memo-tools/). These settings make source available; SysML imports control name visibility, and MEMO methodology selection determines the active library scope.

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

## Selection

MEMO interprets these declarations when determining the model’s resolved content and selected library scope:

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

The following abbreviated declaration illustrates selection fields; the ellipses stand for project-specific references and values.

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
    public import memo_middleware_ros::*;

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

A methodology references at most one base — `ref baseMethodology :
MethodologyDefinition[0..1]` — so the reference multiplicity allows only one base methodology. This is methodology configuration, not SysML type specialization. The base supplies inherited methodology choices; the child supplies its selected scope mode.

Standards, viewpoints and artifact kinds remain typed references.
A `RulePolicy` uses the string `targetCategory` to name a layer namespace.
A value cannot reference a package.

## Rule tailoring

Each selectable MEMO consistency rule is a `constraint def` specializing `MemoConsistencyRule`, carrying a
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
