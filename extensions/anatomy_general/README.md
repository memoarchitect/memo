# @memoarchitect/extension-anatomy-general

Shared anatomy types as SysML v2 types for [MEMO](https://memoarchitect.com/memo/) models, from the Foundational Model of Anatomy (FMA): the types every anatomy package is built on: organ, tissue, cell and cell parts, points, lines and planes, embryonic structures, and the vocabulary of anatomical relations.

[Documentation](https://memoarchitect.com/memo/ontology/extensions/anatomy-general/) · [Source](https://github.com/memoarchitect/memo/tree/main/extensions/anatomy_general) · [Issues](https://github.com/memoarchitect/memo/issues)

## What it holds

The types that belong to no single organ system: general kinds of structure (organ, organ part, nerve, tendon), tissues, cells and cell parts, anatomical points, lines and planes, and structures of the embryo. It also holds `AnatomyEntity`, the root every anatomical type specializes, with one feature for each kind of anatomical relation. It declares 3,594 structures.

You rarely import this package yourself, because every other anatomy package brings it in. Import it to define anatomical types of your own, or to name a cell or tissue.

## Install

```bash
npm install @memoarchitect/extension-anatomy-general
# or
sysand add memoarchitect/memo-extension-anatomy-general
```

To have all of anatomy, install [`@memoarchitect/extension-anatomy`](https://github.com/memoarchitect/memo/tree/main/extensions/anatomy) instead. It brings in this package and the others.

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
| Bones, muscles and joints in general, such as `BoneOrgan` | [`extension-anatomy-musculoskeletal`](https://github.com/memoarchitect/memo/tree/main/extensions/anatomy_musculoskeletal) |
| Arteries, veins and lymph nodes in general, such as `Artery` | [`extension-anatomy-cardiovascular`](https://github.com/memoarchitect/memo/tree/main/extensions/anatomy_cardiovascular) |

## What it depends on

It depends on the MEMO ontology only.

## Attribution and license

The anatomy is derived from the **Foundational Model of Anatomy (FMA)**, release 5.1.0, by the Structural Informatics Group, University of Washington (<http://purl.org/sig/ont/fma.owl>, <https://github.com/uw-sig/FMA>), licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). It was changed: the OWL classes, hierarchy and restrictions were converted to SysML v2, a selection of the relations was kept, and MEMO added a few classes, whose ids do not begin with `fma`.

MEMO's own content is MIT.
