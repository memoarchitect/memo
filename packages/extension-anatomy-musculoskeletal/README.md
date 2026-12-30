# @memoarchitect/extension-anatomy-musculoskeletal

Musculoskeletal anatomy as SysML v2 types for [MEMO](https://memoarchitect.com/memo/) models, from the Foundational Model of Anatomy (FMA): the bones, cartilages, joints, muscles, tendons and ligaments.

[Documentation](https://memoarchitect.com/memo/ontology/extensions/anatomy-musculoskeletal/) · [Source](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-musculoskeletal) · [Issues](https://github.com/memoarchitect/memo/issues)

## What it holds

Every bone with its surfaces, processes and foramina, the joints, cartilages, ligaments and tendons, and the skeletal muscles with their heads and attachments. It is the largest of the packages. Tooth sockets are here because they are part of the jaw bones. It declares 37,978 structures.

Use it for implants, fixation, joint replacement, spine and sports medicine.

## Install

```bash
npm install @memoarchitect/extension-anatomy-musculoskeletal
# or
sysand add memoarchitect/memo-extension-anatomy-musculoskeletal
```

To have all of anatomy, install [`@memoarchitect/extension-anatomy`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy) instead. It brings in this package and the others.

## Example

```sysml
package musculoskeletal_example {
    private import memo_extension_anatomy_musculoskeletal::*;

    part patientFemur : Femur;
    part replacedJoint : HipJoint;

    // A part of a structure is reached through it.
    part implantSite :> patientFemur.proximalEpiphysisOfFemur;
}
```

Every name is the FMA name written in CamelCase, singular, with a left and a right version where the body has two. The FMA id is the short name, so either can be used as the type.

## Main structures

These are the ones most often used. Each one also has its parts, down to the smallest that FMA names.

| Type | FMA id | What it is |
| --- | --- | --- |
| `Femur` | `fma9611` | Femur |
| `Tibia` | `fma24476` | Tibia |
| `Humerus` | `fma13303` | Humerus |
| `Patella` | `fma24485` | Patella |
| `Skull` | `fma46565` | Skull |
| `Mandible` | `fma52748` | Mandible |
| `VertebralColumn` | `fma13478` | Spine |
| `FifthLumbarVertebra` | `fma13076` | Fifth lumbar vertebra, L5 |
| `Sternum` | `fma7485` | Sternum |
| `HipJoint` | `fma35178` | Hip joint |
| `KneeJoint` | `fma35175` | Knee joint |
| `AnteriorCruciateLigament` | `fma44614` | Anterior cruciate ligament |
| `BicepsBrachii` | `fma37670` | Biceps |
| `Diaphragm` | `fma13295` | Diaphragm |
| `RectusAbdominis` | `fma9628` | Rectus abdominis |

## Structures in other packages

| Looking for | Package |
| --- | --- |
| The hand, foot, arm and leg as whole regions | [`extension-anatomy-body-regions`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-body-regions) |
| The heart muscle | [`extension-anatomy-cardiovascular`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-cardiovascular) |
| The teeth | [`extension-anatomy-digestive`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-digestive) |

## What it depends on

It depends on `extension-anatomy-base` and on these packages, because some of its structures name some of theirs. They are installed with it: [`extension-anatomy-general`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-general), [`extension-anatomy-cardiovascular`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-cardiovascular), [`extension-anatomy-nervous`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-nervous).

## Attribution and license

The anatomy is derived from the **Foundational Model of Anatomy (FMA)**, release 5.1.0, by the Structural Informatics Group, University of Washington (<http://purl.org/sig/ont/fma.owl>, <https://github.com/uw-sig/FMA>), licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). It was changed: the OWL classes, hierarchy and restrictions were converted to SysML v2, a selection of the relations was kept, and MEMO added a few classes, whose ids do not begin with `fma`.

MEMO's own content is MIT.
