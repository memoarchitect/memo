# @memoarchitect/extension-anatomy-endocrine

Endocrine anatomy as SysML v2 types for [MEMO](https://memoarchitect.com/memo/) models, from the Foundational Model of Anatomy (FMA): the thyroid, parathyroid, adrenal and pituitary glands.

[Documentation](https://memoarchitect.com/memo/ontology/extensions/anatomy-endocrine/) · [Source](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-endocrine) · [Issues](https://github.com/memoarchitect/memo/issues)

## What it holds

The thyroid gland, the parathyroid glands, the adrenal glands with their cortex and medulla, and the pituitary gland, with the parts and cells of each. It declares 221 structures.

Use it for thyroid, parathyroid, adrenal and pituitary procedures.

## Install

```bash
npm install @memoarchitect/extension-anatomy-endocrine
# or
sysand add memoarchitect/memo-extension-anatomy-endocrine
```

To have all of anatomy, install [`@memoarchitect/extension-anatomy`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy) instead. It brings in this package and the others.

## Example

```sysml
package endocrine_example {
    private import memo_extension_anatomy_endocrine::*;

    part patientThyroid : ThyroidGland;
    part removedLobe :> patientThyroid.leftLobeOfThyroidGland;
}
```

Every name is the FMA name written in CamelCase, singular, with a left and a right version where the body has two. The FMA id is the short name, so either can be used as the type.

## Main structures

These are the ones most often used. Each one also has its parts, down to the smallest that FMA names.

| Type | FMA id | What it is |
| --- | --- | --- |
| `ThyroidGland` | `fma9603` | Thyroid gland |
| `LeftLobeOfThyroidGland` | `fma13369` | Left lobe of the thyroid |
| `RightLobeOfThyroidGland` | `fma13368` | Right lobe of the thyroid |
| `ParathyroidGland` | `fma13890` | Parathyroid gland |
| `AdrenalGland` | `fma9604` | Adrenal gland |
| `LeftAdrenalGland` | `fma15630` | Left adrenal gland |
| `AdrenalCortex` | `fma15632` | Adrenal cortex |
| `AdrenalMedulla` | `fma15633` | Adrenal medulla |
| `PituitaryGland` | `fma13889` | Pituitary gland |
| `EndocrineSystem` | `fma9668` | Endocrine system |

## Structures in other packages

| Looking for | Package |
| --- | --- |
| The pancreas, including the islets that make insulin | [`extension-anatomy-digestive`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-digestive) |
| The ovaries and testes | [`extension-anatomy-reproductive`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-reproductive) |
| The pineal gland, which FMA files as part of the brain | [`extension-anatomy-nervous`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-nervous) |
| The thymus, which FMA files with the lymphatic organs | [`extension-anatomy-cardiovascular`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-cardiovascular) |

## What it depends on

It depends on `extension-anatomy-base` and on these packages, because some of its structures name some of theirs. They are installed with it: [`extension-anatomy-general`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-general), [`extension-anatomy-cardiovascular`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-cardiovascular), [`extension-anatomy-nervous`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-nervous), [`extension-anatomy-musculoskeletal`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-musculoskeletal).

## Attribution and license

The anatomy is derived from the **Foundational Model of Anatomy (FMA)**, release 5.1.0, by the Structural Informatics Group, University of Washington (<http://purl.org/sig/ont/fma.owl>, <https://github.com/uw-sig/FMA>), licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). It was changed: the OWL classes, hierarchy and restrictions were converted to SysML v2, a selection of the relations was kept, and MEMO added a few classes, whose ids do not begin with `fma`.

MEMO's own content is MIT.
