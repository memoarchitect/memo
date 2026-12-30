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

## Choose a package

`@memoarchitect/extension-anatomy` declares no structure itself. It brings in the packages below, and `memo_extension_anatomy_fma` imports them all. To use less, depend on a single package and import that one.

| Package | Import | Holds |
| --- | --- | --- |
| [`extension-anatomy-base`](anatomy-base.md) | `memo_extension_anatomy_vocabulary::*` | `AnatomyEntity`, the root of every type, with the anatomical relations. It comes with the ontology |
| [`extension-anatomy-general`](anatomy-general.md) | `memo_extension_anatomy_general::*` | The types every anatomy package is built on: organ, tissue, cell and cell parts, points, lines and planes, and embryonic structures |
| [`extension-anatomy-cardiovascular`](anatomy-cardiovascular.md) | `memo_extension_anatomy_cardiovascular::*` | The heart, arteries, veins, lymphatic vessels, lymph nodes, spleen and thymus |
| [`extension-anatomy-nervous`](anatomy-nervous.md) | `memo_extension_anatomy_nervous::*` | The brain, spinal cord, nerves, ganglia and eyeballs |
| [`extension-anatomy-musculoskeletal`](anatomy-musculoskeletal.md) | `memo_extension_anatomy_musculoskeletal::*` | The bones, cartilages, joints, muscles, tendons and ligaments |
| [`extension-anatomy-integumentary`](anatomy-integumentary.md) | `memo_extension_anatomy_integumentary::*` | The skin, hair, nails, and the fat layer under the skin |
| [`extension-anatomy-endocrine`](anatomy-endocrine.md) | `memo_extension_anatomy_endocrine::*` | The thyroid, parathyroid, adrenal and pituitary glands |
| [`extension-anatomy-digestive`](anatomy-digestive.md) | `memo_extension_anatomy_digestive::*` | The mouth, teeth, tongue, salivary glands, pharynx, esophagus, stomach, intestines, liver, gallbladder, pancreas and peritoneum |
| [`extension-anatomy-respiratory`](anatomy-respiratory.md) | `memo_extension_anatomy_respiratory::*` | The nasal cavity, larynx, trachea, bronchi, lungs and pleura |
| [`extension-anatomy-urinary`](anatomy-urinary.md) | `memo_extension_anatomy_urinary::*` | The kidneys, ureters, urinary bladder and urethra |
| [`extension-anatomy-reproductive`](anatomy-reproductive.md) | `memo_extension_anatomy_reproductive::*` | The uterus, ovaries, vagina, breasts, prostate, testes and external genitals |
| [`extension-anatomy-body-regions`](anatomy-body-regions.md) | `memo_extension_anatomy_body_regions::*` | The head, neck, trunk and limbs as regions, the ears, the body cavities and the compartments |

On npm each name starts with `@memoarchitect/`, and on Sysand with `memoarchitect/memo-`. The page of each package lists its main structures, an example and what it depends on.

Use all of anatomy when you are not sure: MEMO Tools and MEMO Architect load only what a model reaches. Use one package when you work in another SysML tool, which loads whole libraries.

!!! note "How the structures are divided"
    The packages follow the organ systems of FMA. FMA has no organ system for the endocrine glands, so MEMO gives them a package. Where a structure belongs to two systems, it is where FMA files it: the pineal gland is part of the brain, the thymus and the spleen are with the lymphatic organs in the cardiovascular package.

    A part is with the structure that has it. About 250 structures are therefore in a package other than the one their name suggests. For example, the fascia of the prostate is with the fasciae of the pelvis.

!!! note "Relations between packages"
    A package cannot name a structure of one that is built on it. Where FMA states such a relation, the other structure states it, by the opposite relation. For example, FMA places the right adrenal gland in front of the right lobe of the liver, and here that lobe is behind the right adrenal gland.

## Understand the anatomy vocabulary

`AnatomyEntity` is abstract. Its part features represent anatomical composition; its reference features represent relationships such as adjacency, location and connection. The FMA classes keep their FMA specializations. Organ systems, body parts, organs, arteries, veins and nerves, and all their parts, also have the relationships FMA states for them. See its [feature table](../../sysml-api/extensions/anatomy_base/src/vocabulary/memo_extension_anatomy_vocabulary.md#anatomyentity) for the exact names.

The vocabulary derives from the Foundational Model of Anatomy 5.1.0, University of Washington Structural Informatics Group. It is licensed under CC BY 4.0. The conversion includes classes, their hierarchy and supported restrictions; it excludes inverse relations, anonymous class expressions, attribute and temporal entities, deprecated terms, synonyms and non-English names. MEMO adds a few classes FMA lacks, such as the cavotricuspid isthmus. They have `memo` identifiers in place of `fma` ones, are listed in `scripts/anatomy/data/additions.json`, and are used in the same way. See the repository's [attribution notice](https://github.com/memoarchitect/memo/blob/main/packages/extension-anatomy/NOTICE.md).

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
| <span id="anatomyentity"></span>[`AnatomyEntity`](#anatomyentity) | Abstract parent for anatomical structures. It supplies the common anatomical part and reference features. | [API](../../sysml-api/extensions/anatomy_base/src/vocabulary/memo_extension_anatomy_vocabulary.md#anatomyentity) |
| <span id="anatomyselector"></span>[`AnatomySelector`](#anatomyselector) | The selection a MEMO 1.1 project generated its anatomy from. It has no effect from 1.2.0. | [API](../../sysml-api/extensions/anatomy_base/src/selector/memo_extension_anatomy_selector.md#anatomyselector) |

The [SysML reference](../../sysml-api/index.md) lists each definition’s direct and inherited features, including its parent types.
<!-- element-reference:end -->
