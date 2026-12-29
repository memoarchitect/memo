# @memoarchitect/extension-anatomy-musculoskeletal

Human anatomy as SysML v2 types for [MEMO](https://memoarchitect.com/memo/) models, from the Foundational Model of Anatomy (FMA): the bones, joints, muscles, tendons and ligaments.

It is one of the packages [`@memoarchitect/extension-anatomy`](https://github.com/memoarchitect/memo/tree/main/extensions/anatomy) is made of. Install that one to have all of anatomy, or this one if it is all you need.

```bash
npm install @memoarchitect/extension-anatomy-musculoskeletal
sysand add memoarchitect/memo-extension-anatomy-musculoskeletal
```

Then import it in the model:

```sysml
private import memo_extension_anatomy_musculoskeletal::*;

part patientFemur : Femur;
```

It depends on the MEMO ontology and, because its structures name others, on `@memoarchitect/extension-anatomy-general`, `@memoarchitect/extension-anatomy-cardiovascular`, `@memoarchitect/extension-anatomy-nervous`, `@memoarchitect/extension-anatomy-organs`. They come with it.

[Documentation](https://memoarchitect.com/memo/) · [Source](https://github.com/memoarchitect/memo/tree/main/extensions/anatomy_musculoskeletal) · [Issues](https://github.com/memoarchitect/memo/issues)

## Attribution and license

The anatomy is derived from the **Foundational Model of Anatomy (FMA)**, release 5.1.0, by the Structural Informatics Group, University of Washington (<http://purl.org/sig/ont/fma.owl>, <https://github.com/uw-sig/FMA>), licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). It was changed: the OWL classes, hierarchy and restrictions were converted to SysML v2, a selection of the relations was kept, and MEMO added a few classes, whose ids do not begin with `fma`.

MEMO's own content is MIT.
