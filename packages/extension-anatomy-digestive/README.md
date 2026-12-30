# @memoarchitect/extension-anatomy-digestive

Digestive anatomy as SysML v2 types for [MEMO](https://memoarchitect.com/memo/) models, from the Foundational Model of Anatomy (FMA): the mouth, teeth, tongue, salivary glands, pharynx, esophagus, stomach, intestines, liver, gallbladder, pancreas and peritoneum.

[Documentation](https://memoarchitect.com/memo/ontology/extensions/anatomy-digestive/) · [Source](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-digestive) · [Issues](https://github.com/memoarchitect/memo/issues)

## What it holds

The digestive tract from the mouth to the anal canal, with the teeth, tongue and salivary glands, the liver, gallbladder, bile ducts and pancreas, and the peritoneum with its folds. It declares 6,604 structures.

Use it for bariatric, colorectal, liver and dental devices, endoscopy and laparoscopy.

## Install

```bash
npm install @memoarchitect/extension-anatomy-digestive
# or
sysand add memoarchitect/memo-extension-anatomy-digestive
```

To have all of anatomy, install [`@memoarchitect/extension-anatomy`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy) instead. It brings in this package and the others.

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
| The jaw bones and the tooth sockets | [`extension-anatomy-musculoskeletal`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-musculoskeletal) |
| The larynx | [`extension-anatomy-respiratory`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-respiratory) |
| The abdomen as a region, and its wall | [`extension-anatomy-body-regions`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-body-regions) |

## What it depends on

It depends on `extension-anatomy-base` and on these packages, because some of its structures name some of theirs. They are installed with it: [`extension-anatomy-general`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-general), [`extension-anatomy-cardiovascular`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-cardiovascular), [`extension-anatomy-nervous`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-nervous), [`extension-anatomy-musculoskeletal`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-musculoskeletal), [`extension-anatomy-integumentary`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-integumentary), [`extension-anatomy-endocrine`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-endocrine).

## Attribution and license

The anatomy is derived from the **Foundational Model of Anatomy (FMA)**, release 5.1.0, by the Structural Informatics Group, University of Washington (<http://purl.org/sig/ont/fma.owl>, <https://github.com/uw-sig/FMA>), licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). It was changed: the OWL classes, hierarchy and restrictions were converted to SysML v2, a selection of the relations was kept, and MEMO added a few classes, whose ids do not begin with `fma`.

MEMO's own content is MIT.
