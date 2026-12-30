# @memoarchitect/extension-anatomy-body-regions

Body regions as SysML v2 types for [MEMO](https://memoarchitect.com/memo/) models, from the Foundational Model of Anatomy (FMA): the head, neck, trunk and limbs as regions, the ears, the body cavities and the compartments.

[Documentation](https://memoarchitect.com/memo/ontology/extensions/anatomy-body-regions/) · [Source](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-body-regions) · [Issues](https://github.com/memoarchitect/memo/issues)

## What it holds

The parts of the body as people point to them: head, face, neck, thorax, abdomen, pelvis, back, shoulder, arm, hand, thigh, knee and foot. It also holds the eye and the ear with its middle and inner parts, the body cavities, and the compartments between muscles. It declares 3,298 structures.

Use it when a device or an action applies to a place on the body and not to one organ: a cuff on the arm, a drape on the abdomen. A region is made of parts from several organ systems, so this package brings in all the others.

## Install

```bash
npm install @memoarchitect/extension-anatomy-body-regions
# or
sysand add memoarchitect/memo-extension-anatomy-body-regions
```

To have all of anatomy, install [`@memoarchitect/extension-anatomy`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy) instead. It brings in this package and the others.

## Example

```sysml
package body_regions_example {
    private import memo_extension_anatomy_body_regions::*;

    part cuffSite : Arm;
    part patientHand : Hand;
    part treatedFinger :> patientHand.indexFinger;
}
```

Every name is the FMA name written in CamelCase, singular, with a left and a right version where the body has two. The FMA id is the short name, so either can be used as the type.

## Main structures

These are the ones most often used. Each one also has its parts, down to the smallest that FMA names.

| Type | FMA id | What it is |
| --- | --- | --- |
| `Head` | `fma7154` | Head |
| `Face` | `fma24728` | Face |
| `Neck` | `fma7155` | Neck |
| `Thorax` | `fma9576` | Thorax |
| `Abdomen` | `fma9577` | Abdomen |
| `Pelvis` | `fma9578` | Pelvis |
| `Back` | `fma25056` | Back |
| `Shoulder` | `fma25202` | Shoulder |
| `Arm` | `fma24890` | Upper arm |
| `Forearm` | `fma9663` | Forearm |
| `Hand` | `fma9712` | Hand |
| `Thigh` | `fma24967` | Thigh |
| `Knee` | `fma24974` | Knee |
| `Foot` | `fma9664` | Foot |
| `Ear` | `fma52780` | Ear |
| `Eye` | `fma54448` | Eye with its eyelids |
| `AbdominalCavity` | `fma12266` | Abdominal cavity |
| `ThoracicCavity` | `fma7565` | Thoracic cavity |

## Structures in other packages

| Looking for | Package |
| --- | --- |
| The skin of a region, such as `SkinOfHand` | [`extension-anatomy-integumentary`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-integumentary) |
| The bones and muscles of a region | [`extension-anatomy-musculoskeletal`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-musculoskeletal) |
| The eyeball | [`extension-anatomy-nervous`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-nervous) |
| The mouth | [`extension-anatomy-digestive`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-digestive) |

## What it depends on

It depends on `extension-anatomy-base` and on these packages, because some of its structures name some of theirs. They are installed with it: [`extension-anatomy-general`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-general), [`extension-anatomy-cardiovascular`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-cardiovascular), [`extension-anatomy-nervous`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-nervous), [`extension-anatomy-musculoskeletal`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-musculoskeletal), [`extension-anatomy-integumentary`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-integumentary), [`extension-anatomy-endocrine`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-endocrine), [`extension-anatomy-digestive`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-digestive), [`extension-anatomy-respiratory`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-respiratory), [`extension-anatomy-urinary`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-urinary), [`extension-anatomy-reproductive`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-reproductive).

## Attribution and license

The anatomy is derived from the **Foundational Model of Anatomy (FMA)**, release 5.1.0, by the Structural Informatics Group, University of Washington (<http://purl.org/sig/ont/fma.owl>, <https://github.com/uw-sig/FMA>), licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). It was changed: the OWL classes, hierarchy and restrictions were converted to SysML v2, a selection of the relations was kept, and MEMO added a few classes, whose ids do not begin with `fma`.

MEMO's own content is MIT.
