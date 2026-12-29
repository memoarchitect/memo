# Anatomy extension

Use the Anatomy extension when an action must identify the anatomical structure on which it acts. It declares every class of the Foundational Model of Anatomy (FMA), more than 100,000, as a SysML type under its FMA name.

[Element reference and diagram](#element-reference)

## Use a structure

Add the package `@memoarchitect/extension-anatomy` from npm, or `memoarchitect/memo-extension-anatomy` from Sysand. Import `memo_extension_anatomy_fma` and use the FMA name as a type:

```sysml
package target_anatomy {
    private import memo_extension_anatomy_fma::*;

    part patientStomach : Stomach;
    part patientDuodenum : Duodenum;
}
```

Reference such a part from an `OperativeAction.targets` feature. Each class also has its FMA identifier as its short name, so `fma7148` is the stomach.

MEMO Tools and MEMO Architect load only the classes that a model reaches, so the size of the library does not slow a model down. A SysML tool that loads the whole library takes longer to open it.

`memo_extension_anatomy` holds the vocabulary alone. Import it when you define an anatomical type of your own.

!!! note "Projects made with MEMO 1.1"
    Before 1.2.0 the extension declared no classes, and `memo anatomy generate` wrote a selection of them into `memo_packages/`. That is no longer needed. `memo migrate-packages` changes the imports to the package and deletes the generated folder. `AnatomySelector` stays declared so that these projects resolve; it selects nothing.

## Use one body system

The anatomy is divided into packages by body system. `@memoarchitect/extension-anatomy` brings in all of them. A project that needs less can depend on one and import that one:

| Package | Import | Contains |
| --- | --- | --- |
| `@memoarchitect/extension-anatomy-general` | `memo_extension_anatomy_general::*` | Types that the other anatomy packages share, such as organ, blood vessel, tissue and cell types |
| `@memoarchitect/extension-anatomy-cardiovascular` | `memo_extension_anatomy_cardiovascular::*` | The heart, arteries, veins, spleen and lymphatic vessels |
| `@memoarchitect/extension-anatomy-nervous` | `memo_extension_anatomy_nervous::*` | The brain, spinal cord, nerves and eyes |
| `@memoarchitect/extension-anatomy-organs` | `memo_extension_anatomy_organs::*` | The digestive, respiratory, urinary, reproductive and endocrine organs, and the skin |
| `@memoarchitect/extension-anatomy-musculoskeletal` | `memo_extension_anatomy_musculoskeletal::*` | The bones, joints, muscles, tendons and ligaments |
| `@memoarchitect/extension-anatomy` | `memo_extension_anatomy_fma::*` | All of the above, and the body regions, such as head, trunk, limbs, hand and ear |

On Sysand the names are `memoarchitect/memo-extension-anatomy-cardiovascular` and so on.

A package brings in those above it in the table, because its structures name some of theirs: a muscle names the nerve that supplies it. Each class is in one package, with its parts.

!!! note "Relations between packages"
    A package cannot name a structure of a later one. Where FMA states such a relation, the later structure states it, by the opposite relation. For example, FMA places the right adrenal gland in front of the diaphragm, and here the diaphragm is behind the right adrenal gland. For the few relations that have no opposite in FMA, the later structure states a wider one, such as `adjacent_to` or `connected_to`.

## Understand the anatomy vocabulary

`AnatomyEntity` is abstract. Its part features represent anatomical composition; its reference features represent relationships such as adjacency, location and connection. The FMA classes keep their FMA specializations. Organ systems, body parts, organs, arteries, veins and nerves, and all their parts, also have the relationships FMA states for them. See its [feature table](../../sysml-api/extensions/anatomy_general/src/vocabulary/memo_extension_anatomy_vocabulary.md#anatomyentity) for the exact names.

The vocabulary derives from the Foundational Model of Anatomy 5.1.0, University of Washington Structural Informatics Group. It is licensed under CC BY 4.0. The conversion includes classes, their hierarchy and supported restrictions; it excludes inverse relations, anonymous class expressions, attribute and temporal entities, deprecated terms, synonyms and non-English names. MEMO adds a few classes FMA lacks, such as the cavotricuspid isthmus. They have `memo` identifiers in place of `fma` ones, are listed in `extensions/anatomy/data/additions.json`, and are used in the same way. See the repository's [attribution notice](https://github.com/memoarchitect/memo/blob/main/extensions/anatomy/NOTICE.md).

<!-- element-reference:start -->
## Element reference

<!-- layer-element-overview:start -->
[![All definitions in the anatomy extension, grouped by purpose, with their SysML kinds and parent types.](../../assets/ontology/elements-extension-anatomy.svg){ .memo-presentation-graphic }](../../assets/ontology/elements-extension-anatomy.svg)

[How to read the diagrams](../foundations/index.md#how-to-read-the-figures). Dashed cards show parent types defined outside the group. Each card names its direct parents.

[Open the diagram](../../assets/ontology/elements-extension-anatomy.svg) · [Download the editable diagrams](../../assets/ontology/extension-element-overviews.drawio)
<!-- layer-element-overview:end -->

### Anatomy definitions

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="anatomyentity"></span>[`AnatomyEntity`](#anatomyentity) | Abstract parent for anatomical structures. It supplies the common anatomical part and reference features. | [API](../../sysml-api/extensions/anatomy_general/src/vocabulary/memo_extension_anatomy_vocabulary.md#anatomyentity) |
| <span id="anatomyselector"></span>[`AnatomySelector`](#anatomyselector) | The selection a MEMO 1.1 project generated its anatomy from. It has no effect from 1.2.0. | [API](../../sysml-api/extensions/anatomy/src/selector/memo_extension_anatomy_selector.md#anatomyselector) |

The [SysML reference](../../sysml-api/index.md) lists each definition’s direct and inherited features, including its parent types.
<!-- element-reference:end -->
