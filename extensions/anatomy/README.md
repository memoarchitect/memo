# @memoarchitect/extension-anatomy

Human anatomy as SysML v2 types for [MEMO](https://memoarchitect.com/memo/) models: every class of the Foundational Model of Anatomy (FMA), under its name and its FMA id. Organ systems, body parts, organs, arteries, veins and nerves, and all of their parts, also carry the relations FMA states for them.

Install it from npm or from Sysand, whichever your project uses. What it depends on comes with it.

```bash
npm install @memoarchitect/extension-anatomy
sysand add memoarchitect/memo-extension-anatomy
```

Then import it in the model:

```sysml
private import memo_extension_anatomy_fma::*;

part patientStomach : Stomach;
```

[Documentation](https://memoarchitect.com/memo/) · [Source](https://github.com/memoarchitect/memo/tree/main/extensions/anatomy) · [Issues](https://github.com/memoarchitect/memo/issues)

The library declares more than 100,000 classes. MEMO Tools and MEMO Architect load only those a model reaches. Another SysML tool loads the whole library when it is on its library path, which takes longer.

It holds the body regions, such as head, trunk, limbs, hand and ear, and brings in these packages, which can also be used on their own:

- `@memoarchitect/extension-anatomy-general`: types that the other anatomy packages share, such as organ, blood vessel, tissue and cell types
- `@memoarchitect/extension-anatomy-cardiovascular`: the heart, arteries, veins, spleen and lymphatic vessels
- `@memoarchitect/extension-anatomy-nervous`: the brain, spinal cord, nerves and eyes
- `@memoarchitect/extension-anatomy-organs`: the digestive, respiratory, urinary, reproductive and endocrine organs, and the skin
- `@memoarchitect/extension-anatomy-musculoskeletal`: the bones, joints, muscles, tendons and ligaments

`memo_extension_anatomy` provides the vocabulary the classes specialize. It does not import them, so a model that only needs the vocabulary stays small.

## Attribution and license

The anatomy is derived from the **Foundational Model of Anatomy (FMA)**, release 5.1.0, by the Structural Informatics Group, University of Washington (<http://purl.org/sig/ont/fma.owl>, <https://github.com/uw-sig/FMA>), licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). It was changed: the OWL classes, hierarchy and restrictions were converted to SysML v2, a selection of the relations was kept, and MEMO added a few classes, whose ids do not begin with `fma`.

MEMO's own content is MIT.
