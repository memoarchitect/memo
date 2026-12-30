# Musculoskeletal anatomy

The package `@memoarchitect/extension-anatomy-musculoskeletal` declares the bones, cartilages, joints, muscles, tendons and ligaments. It is one of the packages of the [Anatomy extension](anatomy.md).

## What it holds

Every bone with its surfaces, processes and foramina, the joints, cartilages, ligaments and tendons, and the skeletal muscles with their heads and attachments. It is the largest of the packages. Tooth sockets are here because they are part of the jaw bones. It declares 37,978 structures.

Use it for implants, fixation, joint replacement, spine and sports medicine.

## Install

```bash
npm install @memoarchitect/extension-anatomy-musculoskeletal
# or
sysand add memoarchitect/memo-extension-anatomy-musculoskeletal
```

The package [`@memoarchitect/extension-anatomy`](anatomy.md) brings in this one and all the others.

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
| The hand, foot, arm and leg as whole regions | [Body regions](anatomy-body-regions.md) |
| The heart muscle | [Cardiovascular anatomy](anatomy-cardiovascular.md) |
| The teeth | [Digestive anatomy](anatomy-digestive.md) |

## What it depends on

It depends on [`extension-anatomy-base`](anatomy-base.md) and on these packages, because some of its structures name some of theirs. They are installed with it: [Shared anatomy types](anatomy-general.md), [Cardiovascular anatomy](anatomy-cardiovascular.md), [Nervous system anatomy](anatomy-nervous.md).

The anatomy is derived from the Foundational Model of Anatomy (FMA) 5.1.0, University of Washington Structural Informatics Group, under CC BY 4.0. See the [attribution notice](https://github.com/memoarchitect/memo/blob/main/packages/extension-anatomy-musculoskeletal/NOTICE.md).
