# @memoarchitect/extension-anatomy-nervous

Nervous system anatomy as SysML v2 types for [MEMO](https://memoarchitect.com/memo/) models, from the Foundational Model of Anatomy (FMA): the brain, spinal cord, nerves, ganglia and eyeballs.

[Documentation](https://memoarchitect.com/memo/ontology/extensions/anatomy-nervous/) · [Source](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-nervous) · [Issues](https://github.com/memoarchitect/memo/issues)

## What it holds

The brain and its regions, tracts and nuclei, the spinal cord and meninges, the cranial and spinal nerves with their branches, the autonomic nerves and ganglia, and the eyeballs. It declares 23,538 structures.

Use it for neurostimulation, neurosurgery, ophthalmology, or to name a nerve that a procedure must protect.

## Install

```bash
npm install @memoarchitect/extension-anatomy-nervous
# or
sysand add memoarchitect/memo-extension-anatomy-nervous
```

To have all of anatomy, install [`@memoarchitect/extension-anatomy`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy) instead. It brings in this package and the others.

## Example

```sysml
package nervous_example {
    private import memo_extension_anatomy_nervous::*;

    part patientBrain : Brain;
    part protectedNerve : RightPhrenicNerve;
    part treatedEye : Eyeball;
}
```

Every name is the FMA name written in CamelCase, singular, with a left and a right version where the body has two. The FMA id is the short name, so either can be used as the type.

## Main structures

These are the ones most often used. Each one also has its parts, down to the smallest that FMA names.

| Type | FMA id | What it is |
| --- | --- | --- |
| `Brain` | `fma50801` | Brain |
| `Cerebellum` | `fma67944` | Cerebellum |
| `Thalamus` | `fma62007` | Thalamus |
| `Hippocampus` | `fma275020` | Hippocampus |
| `SpinalCord` | `fma7647` | Spinal cord |
| `DuraMater` | `fma9592` | Dura mater |
| `VagusNerve` | `fma5731` | Vagus nerve |
| `PhrenicNerve` | `fma6191` | Phrenic nerve |
| `SciaticNerve` | `fma19034` | Sciatic nerve |
| `OpticNerve` | `fma50863` | Optic nerve |
| `Eyeball` | `fma12513` | Eyeball |
| `Cornea` | `fma58238` | Cornea |
| `Lens` | `fma58241` | Lens |
| `Retina` | `fma58301` | Retina |
| `PinealBody` | `fma62033` | Pineal gland, part of the brain in FMA |

## Structures in other packages

| Looking for | Package |
| --- | --- |
| The eye as a region, with its eyelids | [`extension-anatomy-body-regions`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-body-regions) |
| The ear, including the middle and inner ear | [`extension-anatomy-body-regions`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-body-regions) |
| The arteries and veins of the brain | [`extension-anatomy-cardiovascular`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-cardiovascular) |
| The pituitary gland | [`extension-anatomy-endocrine`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-endocrine) |

## What it depends on

It depends on `extension-anatomy-base` and on these packages, because some of its structures name some of theirs. They are installed with it: [`extension-anatomy-general`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-general), [`extension-anatomy-cardiovascular`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-cardiovascular).

## Attribution and license

The anatomy is derived from the **Foundational Model of Anatomy (FMA)**, release 5.1.0, by the Structural Informatics Group, University of Washington (<http://purl.org/sig/ont/fma.owl>, <https://github.com/uw-sig/FMA>), licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). It was changed: the OWL classes, hierarchy and restrictions were converted to SysML v2, a selection of the relations was kept, and MEMO added a few classes, whose ids do not begin with `fma`.

MEMO's own content is MIT.
