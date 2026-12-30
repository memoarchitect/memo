# Digestive anatomy

The package `@memoarchitect/extension-anatomy-digestive` declares the mouth, teeth, tongue, salivary glands, pharynx, esophagus, stomach, intestines, liver, gallbladder, pancreas and peritoneum. It is one of the packages of the [Anatomy extension](anatomy.md).

## What it holds

The digestive tract from the mouth to the anal canal, with the teeth, tongue and salivary glands, the liver, gallbladder, bile ducts and pancreas, and the peritoneum with its folds. It declares 6,604 structures.

Use it for bariatric, colorectal, liver and dental devices, endoscopy and laparoscopy.

## Install

```bash
npm install @memoarchitect/extension-anatomy-digestive
# or
sysand add memoarchitect/memo-extension-anatomy-digestive
```

The package [`@memoarchitect/extension-anatomy`](anatomy.md) brings in this one and all the others.

## Example

```sysml
package digestive_example {
    private import memo_extension_anatomy_digestive::*;

    part patientStomach : Stomach;
    part resectedPart :> patientStomach.fundusOfStomach;
    part anastomosisSite : Jejunum;
}
```

Every name is the FMA name written in CamelCase, singular, with a left and a right version where the body has two. The FMA id is the short name, so either can be used as the type.

## Main structures

These are the ones most often used. Each one also has its parts, down to the smallest that FMA names.

| Type | FMA id | What it is |
| --- | --- | --- |
| `Mouth` | `fma49184` | Mouth |
| `Tooth` | `fma12516` | Any tooth |
| `Tongue` | `fma54640` | Tongue |
| `Pharynx` | `fma46688` | Pharynx |
| `Esophagus` | `fma7131` | Esophagus |
| `Stomach` | `fma7148` | Stomach |
| `FundusOfStomach` | `fma14559` | Fundus of the stomach |
| `Duodenum` | `fma7206` | Duodenum |
| `Jejunum` | `fma7207` | Jejunum |
| `Ileum` | `fma7208` | Ileum |
| `Colon` | `fma14543` | Colon |
| `Rectum` | `fma14544` | Rectum |
| `Liver` | `fma7197` | Liver |
| `Gallbladder` | `fma7202` | Gallbladder |
| `CommonBileDuct` | `fma14667` | Common bile duct |
| `Pancreas` | `fma7198` | Pancreas |
| `Peritoneum` | `fma9584` | Peritoneum |

## Structures in other packages

| Looking for | Package |
| --- | --- |
| The jaw bones and the tooth sockets | [Musculoskeletal anatomy](anatomy-musculoskeletal.md) |
| The larynx | [Respiratory anatomy](anatomy-respiratory.md) |
| The abdomen as a region, and its wall | [Body regions](anatomy-body-regions.md) |

## What it depends on

It depends on [`extension-anatomy-base`](anatomy-base.md) and on these packages, because some of its structures name some of theirs. They are installed with it: [Shared anatomy types](anatomy-general.md), [Cardiovascular anatomy](anatomy-cardiovascular.md), [Nervous system anatomy](anatomy-nervous.md), [Musculoskeletal anatomy](anatomy-musculoskeletal.md), [Skin and integument](anatomy-integumentary.md), [Endocrine anatomy](anatomy-endocrine.md).

The anatomy is derived from the Foundational Model of Anatomy (FMA) 5.1.0, University of Washington Structural Informatics Group, under CC BY 4.0. See the [attribution notice](https://github.com/memoarchitect/memo/blob/main/packages/extension-anatomy-digestive/NOTICE.md).
