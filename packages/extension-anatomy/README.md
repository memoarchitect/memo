# @memoarchitect/extension-anatomy

All of human anatomy as SysML v2 types for [MEMO](https://memoarchitect.com/memo/) models: every class of the Foundational Model of Anatomy (FMA), 103,836 structures, under its name and its FMA id. Organ systems, body parts, organs, arteries, veins and nerves, and all of their parts, also carry the relations FMA states for them.

This package declares no structure itself. It brings in one package per organ system, so that a model can use all of anatomy with one import.

[Documentation](https://memoarchitect.com/memo/ontology/extensions/anatomy/) · [Source](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy) · [Issues](https://github.com/memoarchitect/memo/issues)

## Install

```bash
npm install @memoarchitect/extension-anatomy
# or
sysand add memoarchitect/memo-extension-anatomy
```

## Example

```sysml
package anatomy_example {
    private import memo_extension_anatomy_fma::*;

    part patientStomach : Stomach;
    part patientHeart : Heart;
}
```

## The packages it brings in

| Package | Holds | Structures |
| --- | --- | --- |
| [`extension-anatomy-general`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-general) | The types every anatomy package is built on: organ, tissue, cell and cell parts, points, lines and planes, embryonic structures, and the vocabulary of anatomical relations | 3,594 |
| [`extension-anatomy-cardiovascular`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-cardiovascular) | The heart, arteries, veins, lymphatic vessels, lymph nodes, spleen and thymus | 19,795 |
| [`extension-anatomy-nervous`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-nervous) | The brain, spinal cord, nerves, ganglia and eyeballs | 23,538 |
| [`extension-anatomy-musculoskeletal`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-musculoskeletal) | The bones, cartilages, joints, muscles, tendons and ligaments | 37,978 |
| [`extension-anatomy-integumentary`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-integumentary) | The skin, hair, nails, and the fat layer under the skin | 3,206 |
| [`extension-anatomy-endocrine`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-endocrine) | The thyroid, parathyroid, adrenal and pituitary glands | 221 |
| [`extension-anatomy-digestive`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-digestive) | The mouth, teeth, tongue, salivary glands, pharynx, esophagus, stomach, intestines, liver, gallbladder, pancreas and peritoneum | 6,604 |
| [`extension-anatomy-respiratory`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-respiratory) | The nasal cavity, larynx, trachea, bronchi, lungs and pleura | 2,352 |
| [`extension-anatomy-urinary`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-urinary) | The kidneys, ureters, urinary bladder and urethra | 1,055 |
| [`extension-anatomy-reproductive`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-reproductive) | The uterus, ovaries, vagina, breasts, prostate, testes and external genitals | 2,195 |
| [`extension-anatomy-body-regions`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-body-regions) | The head, neck, trunk and limbs as regions, the ears, the body cavities and the compartments | 3,298 |

Each can also be installed and imported on its own, for example `memo_extension_anatomy_cardiovascular`. Its README lists its main structures.

MEMO Tools and MEMO Architect load only the structures a model reaches, so using this package does not slow a model down. Another SysML tool loads the whole library. There, install only the package you need.

`memo_extension_anatomy` provides the vocabulary the structures specialize. It does not import them, so a model that only needs the vocabulary stays small.

## Attribution and license

The anatomy is derived from the **Foundational Model of Anatomy (FMA)**, release 5.1.0, by the Structural Informatics Group, University of Washington (<http://purl.org/sig/ont/fma.owl>, <https://github.com/uw-sig/FMA>), licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). It was changed: the OWL classes, hierarchy and restrictions were converted to SysML v2, a selection of the relations was kept, and MEMO added a few classes, whose ids do not begin with `fma`.

MEMO's own content is MIT.
