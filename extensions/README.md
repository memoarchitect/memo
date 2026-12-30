# Extensions

An extension is a **way to model**, not a sample. It is a reusable domain
ontology package that specializes the base and is brought into a project by
importing it — so extensions live here, beside `src/`, and not under `examples/`.
Examples *use* extensions; `examples/gastric-bypass-variants` demonstrates
`clinical` and `anatomy`.

*(Container deployment and cloud services are part of the core ontology under
`packages/implementation/`, and publish/subscribe messaging and ROS 2 live in opt-in
SysML packages of `packages/realization/`.)*

MEMO defines no extension metaclass and no extension methodology. An extension
is plain SysML packages:

- outside `src/` and outside the `memo::` namespace;
- with a `memo.package.yaml` carrying identity and `sysmlDir` only (the semantic
  fields `type` / `extends` / `usage` / `ontologies` / `methodology` / `modules`
  are rejected);
- whose SysML **specializes** base types;
- with one **facade** package, `memo_extension_<directory>`, that publicly
  imports every other package the extension ships and every extension it builds
  on.

The facade **is** the extension as the model sees it: a project imports it,
another extension imports it, and nothing else identifies an extension.

`template/` is the skeleton.

## Each extension is its own package

An extension is built, versioned and depended on by itself, on npm (`@memoarchitect/extension-<name>`) and on
Sysand (`memoarchitect/memo-extension-<name>`). Its `package.json` lists what it uses: the ontology, or only the packages of
the ontology it builds on, and every other extension its source imports. It does not depend on a methodology, unless its source imports one. The Sysand
archive is built from the same list, and the build resolves each archive with only what it lists, so a missing
dependency fails there. `clinical` therefore lists `@memoarchitect/operational` and
`@memoarchitect/extension-anatomy-base`, and `memo::*` brings `clinical` in.

## One import brings an extension in

```sysml
package gastric_bypass_variants_project {
    public import memo_extension_clinical::*;

    part projectBinding : ModelMethodBinding {
        ref :>> selectedMethodology = mdDefaultDefinition;
    }
}
```

A methodology selects the packages that the package declaring it **publicly
imports**, followed through their public imports in turn; a project adds to that
selection the same way, from the package that declares its binding. That is
SysML's own meaning of a public import — it passes the imported members on to
whoever imports the importing package — so there is no list of package names
beside it, and a misspelled package is an import the compiler rejects. A
private import makes the names visible to the importing package and selects
nothing.

So an extension's facade publicly imports what selecting the extension has to
select:

- **its own packages.** `clinical`'s facade publicly imports every package
  under `clinical/src/`, declaring its definitions and rules. A facade that left
  one out would leave it out of every project that imports the extension.
- **the extensions it builds on.** `clinical` publicly imports
  `memo_extension_anatomy`. That one is the exception: it brings in the anatomy
  vocabulary only, and the classes are imported as `memo_extension_anatomy_fma`.

A test holds each facade's public imports equal to the packages the directory
declares plus the extensions it imports, and checks that every example using an
extension's definitions publicly imports its facade from the entrypoint, or one
whose facade imports it.

A project's or a supplier's own packages outside MEMO are added the same way: a
public import in the binding's package.

## Rule 1 — use native mechanisms first; extension relations specialize base ones

An extension **may** declare `connection def`s and `allocation def`s when the
domain adds a relationship SysML does not already express. It must first use
native ports, interfaces, flows, messages, allocations, and dependencies. ROS
is the worked example: publisher/subscriber roles are directional ports, the
message is an item definition, the named topic is an item usage, and native
interfaces/flows connect them. No ROS publish/subscribe relation exists.
The OMG's own `Domain Libraries/Requirement Derivation` ships a `connection def`
next to a `metadata def :> SemanticMetadata` — domain relations are the
sanctioned extension mechanism in SysML v2 too.

The constraint is on where they root:

> **A relation declared by an extension specializes a base MEMO relation. It
> never roots independently.**

For a genuinely new relation, `connection def DomainRelation :> MemoRelationship`
(or a more specific base relation) is correct; `connection def DomainRelation { … }` is not. Rooting independently would give
the relation no identification core, no place in the relationship registry, and
no ends the base can reason about — a conforming tool would read it as opaque,
which is the same defect §2 of the plan names in the base itself. Give each one
a `metadata def <keyword> … :> SemanticMetadata` as well, for the same reason
every base relation has one.

The previous guard here was `assert.doesNotMatch(clinical, /connection def/)` —
a regression check on one example that had grown into an apparent rule. The
test now enforces the rule written above instead of the accident it was
guarding.

## Rule 2 — every definition carries the extension's prefix

> **An extension's definition names all begin with the PascalCase form of its
> directory name.**

`clinical/` gives `ClinicalProcedure`, `ros/` gives `RosNode`, `cloud/`
gives `CloudService`. Definition names share one flat namespace with the base and
with every other extension, so without a prefix two independent extensions could
both declare `Node` and a project could not include both. The uniqueness check
compares each extension against the base *and* against every other extension;
the prefix is what makes that check something an author can satisfy by
construction rather than by luck.

Enumeration literals are not definitions and are not prefixed —
`RosDurabilityKind::transientLocal`, not `RosDurabilityKind::rosTransientLocal`.

## What an extension must not do

- Redefine or restate what the base already expresses — specialize it.
- Declare a definition name the base or another extension declares.
- Carry semantic YAML. Identity and `sysmlDir` are the whole descriptor.

## The extensions that ship

| Directory | Prefix | What it adds |
| --- | --- | --- |
| `template/` | `Template` | The skeleton to copy. |
| `clinical/` | `Clinical` | Clinical-procedure data on the base operational workflow. |
| `anatomy/` | `Anatomy` | Brings in every class of the Foundational Model of Anatomy (`memo_extension_anatomy_fma`) from the packages below, and declares none itself. The classes keep their FMA names. |
| `anatomy_base/` | `Anatomy` | `AnatomyEntity`, the root every anatomical type specializes, with the vocabulary of relations. Part of the ontology. |
| `anatomy_general/`, `anatomy_cardiovascular/`, `anatomy_nervous/`, `anatomy_musculoskeletal/`, `anatomy_integumentary/`, `anatomy_endocrine/`, `anatomy_digestive/`, `anatomy_respiratory/`, `anatomy_urinary/`, `anatomy_reproductive/`, `anatomy_body_regions/` | `Anatomy` | The FMA classes of an organ system or of the body regions, and in `anatomy_general/` the types they share. Their classes and facades are generated. |
| `risk_analysis/` | `RiskAnalysis` | Deprecated: what it added is in `packages/risk/`. |

AADL runtime categories (`SoftwareProcess`, `SoftwareThread`, `SoftwareSubprogram`,
`ProcessingNode`, `MemoryDevice`, `RuntimeEnvironment`, `NetworkMedium`, and
software ports) are built directly into MEMO via the external library
`packages/implementation/externals/sysmlv2-aadl` rather than shipped as a separate extension.
