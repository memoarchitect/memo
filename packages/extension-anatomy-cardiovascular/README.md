# @memoarchitect/extension-anatomy-cardiovascular

Cardiovascular anatomy as SysML v2 types for [MEMO](https://memoarchitect.com/memo/) models, from the Foundational Model of Anatomy (FMA): the heart, arteries, veins, lymphatic vessels, lymph nodes, spleen and thymus.

[Documentation](https://memoarchitect.com/memo/ontology/extensions/anatomy-cardiovascular/) · [Source](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-cardiovascular) · [Issues](https://github.com/memoarchitect/memo/issues)

## What it holds

The heart with its chambers, valves, walls and conduction system, and the arteries, veins and capillaries of the whole body. FMA counts the lymphatic system as part of the cardiovascular system, so the lymphatic vessels, lymph nodes, spleen and thymus are here too. It declares 19,795 structures.

Use it for vascular access, ablation, valve and coronary devices, or anything that touches blood vessels.

## Install

```bash
npm install @memoarchitect/extension-anatomy-cardiovascular
# or
sysand add memoarchitect/memo-extension-anatomy-cardiovascular
```

To have all of anatomy, install [`@memoarchitect/extension-anatomy`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy) instead. It brings in this package and the others.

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
| Nerves near the heart, such as `PhrenicNerve` | [`extension-anatomy-nervous`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-nervous) |
| The lungs, and the blood vessels inside them | [`extension-anatomy-respiratory`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-respiratory) |
| The esophagus, which lies behind the left atrium | [`extension-anatomy-digestive`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-digestive) |

## What it depends on

It depends on `extension-anatomy-base` and on these packages, because some of its structures name some of theirs. They are installed with it: [`extension-anatomy-general`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-general).

## Attribution and license

The anatomy is derived from the **Foundational Model of Anatomy (FMA)**, release 5.1.0, by the Structural Informatics Group, University of Washington (<http://purl.org/sig/ont/fma.owl>, <https://github.com/uw-sig/FMA>), licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). It was changed: the OWL classes, hierarchy and restrictions were converted to SysML v2, a selection of the relations was kept, and MEMO added a few classes, whose ids do not begin with `fma`.

MEMO's own content is MIT.
