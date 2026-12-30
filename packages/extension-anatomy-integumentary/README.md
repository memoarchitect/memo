# @memoarchitect/extension-anatomy-integumentary

Skin and integument as SysML v2 types for [MEMO](https://memoarchitect.com/memo/) models, from the Foundational Model of Anatomy (FMA): the skin, hair, nails, and the fat layer under the skin.

[Documentation](https://memoarchitect.com/memo/ontology/extensions/anatomy-integumentary/) · [Source](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-integumentary) · [Issues](https://github.com/memoarchitect/memo/issues)

## What it holds

The skin of every part of the body, with its layers, creases and dermatomes, the hair, nails and sweat glands, and the superficial fascia, which is the fat layer under the skin. It declares 3,206 structures.

Use it for incisions and ports, wearables, patches and electrodes, dressings and injections under the skin.

## Install

```bash
npm install @memoarchitect/extension-anatomy-integumentary
# or
sysand add memoarchitect/memo-extension-anatomy-integumentary
```

To have all of anatomy, install [`@memoarchitect/extension-anatomy`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy) instead. It brings in this package and the others.

## Example

```sysml
package integumentary_example {
    private import memo_extension_anatomy_integumentary::*;

    part incisionSite : SkinOfAbdomen;
    part electrodeSite : Epidermis;
}
```

Every name is the FMA name written in CamelCase, singular, with a left and a right version where the body has two. The FMA id is the short name, so either can be used as the type.

## Main structures

These are the ones most often used. Each one also has its parts, down to the smallest that FMA names.

| Type | FMA id | What it is |
| --- | --- | --- |
| `Skin` | `fma7163` | Skin |
| `Epidermis` | `fma70596` | Epidermis |
| `Dermis` | `fma70323` | Dermis |
| `SuperficialFascia` | `fma9630` | Fat layer under the skin |
| `SkinOfAbdomen` | `fma22988` | Skin of the abdomen |
| `SkinOfHand` | `fma38295` | Skin of the hand |
| `Hair` | `fma53667` | Hair |
| `HairFollicle` | `fma70660` | Hair follicle |
| `Nail` | `fma54326` | Nail |
| `SweatGland` | `fma59152` | Sweat gland |

## Structures in other packages

| Looking for | Package |
| --- | --- |
| The deep fascia around muscles | [`extension-anatomy-musculoskeletal`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-musculoskeletal) |
| The breast | [`extension-anatomy-reproductive`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-reproductive) |

## What it depends on

It depends on `extension-anatomy-base` and on these packages, because some of its structures name some of theirs. They are installed with it: [`extension-anatomy-general`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-general), [`extension-anatomy-cardiovascular`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-cardiovascular), [`extension-anatomy-nervous`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-nervous), [`extension-anatomy-musculoskeletal`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-musculoskeletal).

## Attribution and license

The anatomy is derived from the **Foundational Model of Anatomy (FMA)**, release 5.1.0, by the Structural Informatics Group, University of Washington (<http://purl.org/sig/ont/fma.owl>, <https://github.com/uw-sig/FMA>), licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). It was changed: the OWL classes, hierarchy and restrictions were converted to SysML v2, a selection of the relations was kept, and MEMO added a few classes, whose ids do not begin with `fma`.

MEMO's own content is MIT.
