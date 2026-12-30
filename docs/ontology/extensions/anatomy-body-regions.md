# Body regions

The package `@memoarchitect/extension-anatomy-body-regions` declares the head, neck, trunk and limbs as regions, the ears, the body cavities and the compartments. It is one of the packages of the [Anatomy extension](anatomy.md).

## What it holds

The parts of the body as people point to them: head, face, neck, thorax, abdomen, pelvis, back, shoulder, arm, hand, thigh, knee and foot. It also holds the eye and the ear with its middle and inner parts, the body cavities, and the compartments between muscles. It declares 3,298 structures.

Use it when a device or an action applies to a place on the body and not to one organ: a cuff on the arm, a drape on the abdomen. A region is made of parts from several organ systems, so this package brings in all the others.

## Install

```bash
npm install @memoarchitect/extension-anatomy-body-regions
# or
sysand add memoarchitect/memo-extension-anatomy-body-regions
```

The package [`@memoarchitect/extension-anatomy`](anatomy.md) brings in this one and all the others.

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
| The skin of a region, such as `SkinOfHand` | [Skin and integument](anatomy-integumentary.md) |
| The bones and muscles of a region | [Musculoskeletal anatomy](anatomy-musculoskeletal.md) |
| The eyeball | [Nervous system anatomy](anatomy-nervous.md) |
| The mouth | [Digestive anatomy](anatomy-digestive.md) |

## What it depends on

It depends on [`extension-anatomy-base`](anatomy-base.md) and on these packages, because some of its structures name some of theirs. They are installed with it: [Shared anatomy types](anatomy-general.md), [Cardiovascular anatomy](anatomy-cardiovascular.md), [Nervous system anatomy](anatomy-nervous.md), [Musculoskeletal anatomy](anatomy-musculoskeletal.md), [Skin and integument](anatomy-integumentary.md), [Endocrine anatomy](anatomy-endocrine.md), [Digestive anatomy](anatomy-digestive.md), [Respiratory anatomy](anatomy-respiratory.md), [Urinary anatomy](anatomy-urinary.md), [Reproductive anatomy](anatomy-reproductive.md).

The anatomy is derived from the Foundational Model of Anatomy (FMA) 5.1.0, University of Washington Structural Informatics Group, under CC BY 4.0. See the [attribution notice](https://github.com/memoarchitect/memo/blob/main/packages/extension-anatomy-body-regions/NOTICE.md).
