# Shared anatomy types

The package `@memoarchitect/extension-anatomy-general` declares the types every anatomy package is built on: organ, tissue, cell and cell parts, points, lines and planes, embryonic structures, and the vocabulary of anatomical relations. It is one of the packages of the [Anatomy extension](anatomy.md).

## What it holds

The types that belong to no single organ system: general kinds of structure (organ, organ part, nerve, tendon), tissues, cells and cell parts, anatomical points, lines and planes, and structures of the embryo. It also holds `AnatomyEntity`, the root every anatomical type specializes, with one feature for each kind of anatomical relation. It declares 3,594 structures.

You rarely import this package yourself, because every other anatomy package brings it in. Import it to define anatomical types of your own, or to name a cell or tissue.

## Install

```bash
npm install @memoarchitect/extension-anatomy-general
# or
sysand add memoarchitect/memo-extension-anatomy-general
```

The package [`@memoarchitect/extension-anatomy`](anatomy.md) brings in this one and all the others.

## Example

```sysml
package general_example {
    private import memo_extension_anatomy_general::*;

    part targetCell : EpithelialCell;

    // A type of your own.
    part def GraftTissue :> Mucosa;
}
```

Every name is the FMA name written in CamelCase, singular, with a left and a right version where the body has two. The FMA id is the short name, so either can be used as the type.

## Main structures

These are the ones most often used. Each one also has its parts, down to the smallest that FMA names.

| Type | FMA id | What it is |
| --- | --- | --- |
| `Organ` | `fma67498` | Any organ |
| `OrganSystem` | `fma7149` | Any organ system |
| `Cell` | `fma68646` | Any cell |
| `EpithelialCell` | `fma66768` | Epithelial cell |
| `Mucosa` | `fma85355` | Any mucosa |
| `Nerve` | `fma65132` | Any nerve |
| `Tendon` | `fma9721` | Any tendon |
| `Embryo` | `fma296970` | The embryo |

## Structures in other packages

| Looking for | Package |
| --- | --- |
| Bones, muscles and joints in general, such as `BoneOrgan` | [Musculoskeletal anatomy](anatomy-musculoskeletal.md) |
| Arteries, veins and lymph nodes in general, such as `Artery` | [Cardiovascular anatomy](anatomy-cardiovascular.md) |

## What it depends on

It depends on the MEMO ontology only.

The anatomy is derived from the Foundational Model of Anatomy (FMA) 5.1.0, University of Washington Structural Informatics Group, under CC BY 4.0. See the [attribution notice](https://github.com/memoarchitect/memo/blob/main/extensions/anatomy_general/NOTICE.md).
