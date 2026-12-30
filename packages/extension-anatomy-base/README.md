# @memoarchitect/extension-anatomy-base

The root of all MEMO anatomy as a SysML v2 type: AnatomyEntity, with one feature for each kind of anatomical relation, from the Foundational Model of Anatomy (FMA). For [MEMO](https://memoarchitect.com/memo/) models.

[Documentation](https://memoarchitect.com/memo/ontology/extensions/anatomy-base/) · [Source](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-base) · [Issues](https://github.com/memoarchitect/memo/issues)

## What it holds

One type, `AnatomyEntity`. Every anatomical type of the anatomy packages specializes it, and it has one feature for each kind of anatomical relation, such as `arterialSupplyFeatures`. A model or package that refers to anatomy in general needs only this package. The clinical package uses it for the target of a procedure.

It also holds `AnatomySelector` and its presets, which a MEMO 1.1 project generated its anatomy from. They have no effect from 1.2 and end with 2.0.

It declares no organ or tissue. Those are in the packages for each body system, such as [`extension-anatomy-digestive`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-digestive).

## Install

It comes with the MEMO ontology and with every anatomy package. To use it on its own:

```bash
npm install @memoarchitect/extension-anatomy-base
# or
sysand add memoarchitect/memo-extension-anatomy-base
```

## Example

```sysml
package base_example {
    private import memo_extension_anatomy_vocabulary::*;

    // An anatomical type of your own.
    part def GraftSite :> AnatomyEntity;
}
```

## What it depends on

It uses `core` only. The ontology brings `core` with it. Without the ontology, install `@memoarchitect/core` too.

## Attribution and license

The anatomy is derived from the **Foundational Model of Anatomy (FMA)**, release 5.1.0, by the Structural Informatics Group, University of Washington (<http://purl.org/sig/ont/fma.owl>, <https://github.com/uw-sig/FMA>), licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). It was changed: the OWL classes, hierarchy and restrictions were converted to SysML v2, a selection of the relations was kept, and MEMO added a few classes, whose ids do not begin with `fma`.

MEMO's own content is MIT.
