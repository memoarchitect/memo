# Skin and integument

The package `@memoarchitect/extension-anatomy-integumentary` declares the skin, hair, nails, and the fat layer under the skin. It is one of the packages of the [Anatomy extension](anatomy.md).

## What it holds

The skin of every part of the body, with its layers, creases and dermatomes, the hair, nails and sweat glands, and the superficial fascia, which is the fat layer under the skin. It declares 3,206 structures.

Use it for incisions and ports, wearables, patches and electrodes, dressings and injections under the skin.

## Install

```bash
npm install @memoarchitect/extension-anatomy-integumentary
# or
sysand add memoarchitect/memo-extension-anatomy-integumentary
```

The package [`@memoarchitect/extension-anatomy`](anatomy.md) brings in this one and all the others.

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
| The deep fascia around muscles | [Musculoskeletal anatomy](anatomy-musculoskeletal.md) |
| The breast | [Reproductive anatomy](anatomy-reproductive.md) |

## What it depends on

It depends on [`extension-anatomy-base`](anatomy-base.md) and on these packages, because some of its structures name some of theirs. They are installed with it: [Shared anatomy types](anatomy-general.md), [Cardiovascular anatomy](anatomy-cardiovascular.md), [Nervous system anatomy](anatomy-nervous.md), [Musculoskeletal anatomy](anatomy-musculoskeletal.md).

The anatomy is derived from the Foundational Model of Anatomy (FMA) 5.1.0, University of Washington Structural Informatics Group, under CC BY 4.0. See the [attribution notice](https://github.com/memoarchitect/memo/blob/main/packages/extension-anatomy-integumentary/NOTICE.md).
