# Cardiovascular anatomy

The package `@memoarchitect/extension-anatomy-cardiovascular` declares the heart, arteries, veins, lymphatic vessels, lymph nodes, spleen and thymus. It is one of the packages of the [Anatomy extension](anatomy.md).

## What it holds

The heart with its chambers, valves, walls and conduction system, and the arteries, veins and capillaries of the whole body. FMA counts the lymphatic system as part of the cardiovascular system, so the lymphatic vessels, lymph nodes, spleen and thymus are here too. It declares 19,795 structures.

Use it for vascular access, ablation, valve and coronary devices, or anything that touches blood vessels.

## Install

```bash
npm install @memoarchitect/extension-anatomy-cardiovascular
# or
sysand add memoarchitect/memo-extension-anatomy-cardiovascular
```

The package [`@memoarchitect/extension-anatomy`](anatomy.md) brings in this one and all the others.

## Example

```sysml
package cardiovascular_example {
    private import memo_extension_anatomy_cardiovascular::*;

    part patientHeart : Heart;
    part accessVein : RightFemoralVein;

    // A part of a structure is reached through it.
    part treatedValve :> patientHeart.mitralValve;
}
```

Every name is the FMA name written in CamelCase, singular, with a left and a right version where the body has two. The FMA id is the short name, so either can be used as the type.

## Main structures

These are the ones most often used. Each one also has its parts, down to the smallest that FMA names.

| Type | FMA id | What it is |
| --- | --- | --- |
| `Heart` | `fma7088` | Heart |
| `LeftAtrium` | `fma7097` | Left atrium |
| `RightAtrium` | `fma7096` | Right atrium |
| `LeftVentricle` | `fma7101` | Left ventricle |
| `RightVentricle` | `fma7098` | Right ventricle |
| `MitralValve` | `fma7235` | Mitral valve |
| `AorticValve` | `fma7236` | Aortic valve |
| `CavotricuspidIsthmus` | `memo0001` | Cavotricuspid isthmus, added by MEMO |
| `CoronarySinus` | `fma4706` | Coronary sinus |
| `Aorta` | `fma3734` | Aorta |
| `InferiorVenaCava` | `fma10951` | Inferior vena cava |
| `LeftSuperiorPulmonaryVein` | `fma49916` | Left superior pulmonary vein |
| `RightFemoralVein` | `fma21188` | Right femoral vein |
| `LymphNode` | `fma5034` | Any lymph node |
| `Spleen` | `fma7196` | Spleen |
| `Thymus` | `fma9607` | Thymus |

## Structures in other packages

| Looking for | Package |
| --- | --- |
| Nerves near the heart, such as `PhrenicNerve` | [Nervous system anatomy](anatomy-nervous.md) |
| The lungs, and the blood vessels inside them | [Respiratory anatomy](anatomy-respiratory.md) |
| The esophagus, which lies behind the left atrium | [Digestive anatomy](anatomy-digestive.md) |

## What it depends on

It depends on [`extension-anatomy-base`](anatomy-base.md) and on these packages, because some of its structures name some of theirs. They are installed with it: [Shared anatomy types](anatomy-general.md).

The anatomy is derived from the Foundational Model of Anatomy (FMA) 5.1.0, University of Washington Structural Informatics Group, under CC BY 4.0. See the [attribution notice](https://github.com/memoarchitect/memo/blob/main/packages/extension-anatomy-cardiovascular/NOTICE.md).
